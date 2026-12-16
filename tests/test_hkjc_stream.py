"""Starter coverage, closing-market arithmetic and pre-meeting/evidence boundaries."""
import copy
import hashlib
import io
import json
import math
import unittest
from pathlib import Path
from unittest.mock import mock_open, patch

from tools.hkjc.resolve import document, instant, main, resolve, series


FIRST = "2026-12-20T05:00:00Z"
NOW = "2026-12-20T10:00:00Z"


def fixture():
    card = dict(meeting="ST-20261220", first_off_utc=FIRST,
                source=dict(fetched_at="2026-12-19T12:00:00Z"),
                races=[dict(race=1, off_utc=FIRST, starters=["1", "2", "3"])])
    results = dict(meeting=card["meeting"], source=dict(fetched_at=NOW), races=[dict(
        race=1, status="final", runners=[dict(runner=s, status="ran", odds=o, won=s == "2")
                                       for s, o in zip(("1", "2", "3"), (2, 4, 4))])])
    entries = [dict(seq=i, type="forecast", proposer="reviewer", ts="2026-12-19T13:00:00Z",
                    body=dict(type="world.hkjc", p=p, resolves_by="2026-12-21T12:00:00Z",
                              args=dict(stream="hkjc-starters", meeting=card["meeting"], race=1,
                                        runner=s, kind="runner_wins:" + s, card_sha256="hash", off_utc=FIRST)))
               for i, (s, p) in enumerate(zip(("1", "2", "3"), (200, 500, 300)), 1)]
    return card, results, entries


def run(card, results, entries, now=NOW):
    return resolve(card, "hash", results, entries, now, "reviewer")


class HKJC(unittest.TestCase):
    def test_closing_market_oracle_and_outcomes(self):
        report = run(*fixture())
        self.assertEqual([o["outcome"] for o in report["outcomes"]], [0, 1, 0])
        row = report["scores"][0]
        self.assertEqual((row["market_p"], row["forecast_p"]), (.25, .5))
        self.assertAlmostEqual(row["market_loss"], math.log(4))
        self.assertAlmostEqual(row["forecast_loss"], math.log(2))

    def test_late_missing_duplicate_wrong_identity_and_self_refused(self):
        for mutation in ("late", "missing", "duplicate", "card", "kind", "cutoff", "self", "mass", "mixed"):
            card, results, entries = fixture()
            if mutation == "late": entries[0]["ts"] = FIRST
            if mutation == "missing": entries.pop()
            if mutation == "duplicate": entries.append(copy.deepcopy(entries[0]))
            if mutation == "card": entries[0]["body"]["args"]["card_sha256"] = "other"
            if mutation == "kind": entries[0]["body"]["args"]["kind"] = "favourite_wins"
            if mutation == "cutoff": entries[0]["body"]["args"]["off_utc"] = NOW
            if mutation == "self":
                for e in entries: e["proposer"] = "builder"
            if mutation == "mass": entries[0]["body"]["p"] = 100
            if mutation == "mixed": entries[0]["proposer"] = "counsel"
            with self.subTest(mutation=mutation), self.assertRaises(ValueError):
                run(card, results, entries)

    def test_pending_void_dead_heat_and_withdrawal(self):
        card, results, entries = fixture()
        results["races"] = []
        self.assertEqual(run(card, results, entries)["pending"], [1])
        for status in ("void", "dead heat", "withdrawal"):
            card, results, entries = fixture()
            r = results["races"][0]
            if status == "void":
                r["status"] = "void"
                r["runners"][1]["won"] = False
            if status == "dead heat": r["runners"][0]["won"] = True
            if status == "withdrawal": r["runners"][0].update(status="withdrawn", odds=None)
            report = run(card, results, entries)
            if status == "withdrawal":
                self.assertEqual(report["scores"][0]["market_p"], .5)
                self.assertEqual(report["scores"][0]["forecast_p"], .625)
            else:
                self.assertEqual(report["scores"], [])
                self.assertEqual(report["excluded"][0]["reason"], status)

    def test_incomplete_live_bad_odds_and_wrong_meeting_refused(self):
        for mutation in ("field", "live", "nan", "zero", "missing", "meeting", "winner"):
            card, results, entries = fixture()
            r = results["races"][0]
            if mutation == "field": r["runners"].pop()
            if mutation == "live": results["source"]["fetched_at"] = FIRST
            if mutation == "nan": r["runners"][0]["odds"] = float("nan")
            if mutation == "zero": r["runners"][0]["odds"] = 0
            if mutation == "missing": r["runners"][0]["odds"] = None
            if mutation == "meeting": results["meeting"] = "HV-20261220"
            if mutation == "winner": r["runners"][1]["won"] = False
            with self.subTest(mutation=mutation), self.assertRaises(ValueError):
                run(card, results, entries)

    def test_overdue_meeting_still_resolves_and_scores(self):
        card, results, entries = fixture()
        expected = run(card, results, entries)
        for e in entries:
            e["body"]["resolves_by"] = FIRST
        self.assertEqual(run(card, results, entries), expected)
        self.assertEqual(run(card, results, entries, "2027-01-01T00:00:00Z"), expected)

    def test_forecaster_and_card_groups_are_independent(self):
        card, results, entries = fixture()
        other = copy.deepcopy(entries)
        for e, p in zip(other, (100, 200, 700)):
            e.update(seq=e["seq"] + 10, proposer="counsel")
            e["body"]["p"] = p
        stale = copy.deepcopy(entries)
        for e in stale:
            e["body"]["args"]["card_sha256"] = "old-card"
        for extras in (other[:1], other, other + stale):
            with self.subTest(count=len(extras)):
                self.assertEqual(run(card, results, entries + extras), run(card, results, entries))
        report = resolve(card, "hash", results, entries + other, NOW, "counsel")
        self.assertEqual([o["forecast"] for o in report["outcomes"]], [11, 12, 13])
        self.assertEqual(report["scores"][0]["forecast_p"], .2)

    def test_unrelated_args_and_strict_race_and_withdrawal_types(self):
        card, results, entries = fixture()
        unrelated = [dict(type="forecast", body=dict(type="world.hkjc", args=a)) for a in (None, [], "text")]
        self.assertEqual(run(card, results, entries + unrelated), run(card, results, entries))
        for where in ("card", "results", "forecast", "withdrawal odds", "withdrawal winner"):
            card, results, entries = fixture()
            if where == "card": card["races"][0]["race"] = True
            if where == "results": results["races"][0]["race"] = True
            if where == "forecast": entries[0]["body"]["args"]["race"] = True
            if where.startswith("withdrawal"):
                results["races"][0]["runners"][0].update(status="withdrawn", odds=2 if where.endswith("odds") else None,
                                                       won=where.endswith("winner"))
            with self.subTest(where=where), self.assertRaises(ValueError): run(card, results, entries)

    def test_canonical_instants_required_at_every_comparison(self):
        for bad in ("2026-12-20T5:0:0Z", "2026-2-05T12:00:00Z", "２０２６-12-20T05:00:00Z",
                    "2026-02-30T05:00:00Z", "2026-12-20T05:00:60Z", NOW + "\n", None):
            with self.subTest(bad=bad), self.assertRaises(ValueError): instant(bad)
        for where in ("first", "race", "card source", "results source", "forecast", "as of", "series"):
            card, results, entries = fixture()
            bad = "2026-12-20T5:00:00Z"
            if where == "first": card["first_off_utc"] = card["races"][0]["off_utc"] = bad
            if where == "race": card["races"][0]["off_utc"] = bad
            if where == "card source": card["source"]["fetched_at"] = "2026-12-19T1:00:00Z"
            if where == "results source": results["source"]["fetched_at"] = "2026-12-20T06:0:00Z"
            if where == "forecast": entries[0]["ts"] = "2026-12-19T1:00:00Z"
            report = run(*fixture())
            report["scores"][0]["off_utc"] = bad
            with self.subTest(where=where), self.assertRaises(ValueError):
                if where == "series": series([report])
                else: run(card, results, entries, bad if where == "as of" else NOW)

    def test_existing_resolutions_not_emitted_twice(self):
        card, results, entries = fixture()
        entries.append(dict(type="resolution", body=dict(forecast=1)))
        self.assertEqual([o["forecast"] for o in run(card, results, entries)["outcomes"]], [2, 3])

    def test_later_race_still_requires_pre_meeting_forecast(self):
        card, results, entries = fixture()
        race = copy.deepcopy(card["races"][0])
        race.update(race=2, off_utc="2026-12-20T06:00:00Z")
        card["races"].append(race)
        later = copy.deepcopy(entries)
        for e in later:
            e["seq"] += 3
            e["body"]["args"]["race"] = 2
        self.assertEqual(run(card, results, entries + later)["pending"], [2])
        later[0]["ts"] = "2026-12-20T05:10:00Z"
        with self.assertRaises(ValueError): run(card, results, entries + later)

    def test_prequential_bet_and_duplicate_race_refusal(self):
        first = run(*fixture())
        second = copy.deepcopy(first)
        second["scores"][0].update(race=2, off_utc="2026-12-20T05:30:00Z")
        x = math.log(2) / math.log(999)
        expected = 1 + x * x / (2 + x * x)
        score = series([second, first])
        self.assertAlmostEqual(score["E"], expected)
        self.assertEqual(score["races"], 2)
        with self.assertRaises(ValueError): series([first, first])
        self.assertEqual(series([])["E"], 1)

    def test_per_mille_clipping_and_negative_evidence(self):
        card, results, entries = fixture()
        results["races"][0]["runners"][1]["odds"] = 1e9
        row = run(card, results, entries)["scores"][0]
        self.assertAlmostEqual(row["market_loss"], math.log(1000))
        good = run(*fixture())
        bad = copy.deepcopy(good)
        bad["scores"][0].update(race=2, off_utc="2026-12-20T06:00:00Z",
                                 market_loss=math.log(2), forecast_loss=math.log(4))
        x = math.log(2) / math.log(999)
        self.assertAlmostEqual(series([good, bad])["E"], 1 - x*x/(2 + x*x))

    def test_series_peak_crossing_and_mean_losses_oracle(self):
        bound = math.log(999)
        rows = [dict(meeting="ST-20261220", race=i, off_utc=FIRST, forecaster="reviewer",
                     market_loss=bound if i <= 10 else 0, forecast_loss=0 if i <= 10 else bound)
                for i in range(1, 12)]
        score = series([dict(scores=rows[::-1])])
        self.assertEqual((score["races"], score["first_E_20"]), (11, 8))
        self.assertAlmostEqual(score["max_E"], 1024 / 11)
        self.assertAlmostEqual(score["E"], 512 / 33)
        self.assertGreater(score["max_E"], score["E"])
        self.assertAlmostEqual(score["mean_market_loss"], 10 * bound / 11)
        self.assertAlmostEqual(score["mean_forecast_loss"], bound / 11)
        empty = series([])
        self.assertEqual((empty["max_E"], empty["first_E_20"], empty["mean_market_loss"], empty["mean_forecast_loss"]),
                         (1, None, None, None))
        self.assertIsNone(series([run(*fixture())])["first_E_20"])

    def test_cli_resolve_score_provenance_and_refusals(self):
        card, results, entries = fixture()
        raw = b"saved official pages"
        for doc, name in ((card, "card.html"), (results, "results.html")):
            doc["source"].update(path="transcripts/evidence/" + name,
                                 url="https://racing.hkjc.com/" + name, sha256=hashlib.sha256(raw).hexdigest())
        data = {"card.json": json.dumps(card).encode(), "results.json": json.dumps(results).encode()}
        digest = hashlib.sha256(data["card.json"]).hexdigest()
        for e in entries: e["body"]["args"]["card_sha256"] = digest
        ledger = "".join(json.dumps(e) + "\n" for e in entries)
        args = ["resolve", "card.json", "results.json", "--log", "ledger.jsonl", "--forecaster", "reviewer",
                "--party", "counsel", "--as-of", NOW]
        def invoke(argv):
            out, err = io.StringIO(), io.StringIO()
            with patch.object(Path, "read_bytes", lambda p: data.get(p.name, raw)), \
                 patch("builtins.open", mock_open(read_data=ledger)), patch("sys.stdout", out), patch("sys.stderr", err):
                try:
                    main(argv)
                except SystemExit as exc:
                    return exc.code, out.getvalue(), err.getvalue()
            return 0, out.getvalue(), err.getvalue()
        code, text, err = invoke(args)
        self.assertEqual((code, err), (0, ""))
        report = json.loads(text)
        self.assertEqual(report["results_sha256"], hashlib.sha256(data["results.json"]).hexdigest())
        self.assertEqual((report["source"], report["as_of"], report["card_sha256"]), (results["source"], NOW, digest))
        self.assertEqual([o["outcome"] for o in report["outcomes"]], [0, 1, 0])
        self.assertEqual(report["scores"][0]["forecast_p"], .5)
        with patch.object(Path, "read_text", return_value=text):
            code, scored, err = invoke(["score", "report.json"])
            self.assertEqual((code, err, json.loads(scored)), (0, "", series([report])))
            code, out, err = invoke(["score", "report.json", "report.json"])
            self.assertEqual((code, out), (1, ""))
            self.assertIn("duplicate scored race", err)
        for flag, value, reason in (("--party", "reviewer", "self judgement"), ("--as-of", "bad", "invalid UTC instant")):
            bad = args.copy()
            bad[bad.index(flag) + 1] = value
            code, out, err = invoke(bad)
            self.assertEqual((code, out), (1, ""))
            self.assertIn(reason, err)
        results["source"]["sha256"] = "wrong"
        data["results.json"] = json.dumps(results).encode()
        code, out, err = invoke(args)
        self.assertEqual((code, out), (1, ""))
        self.assertIn("source hash mismatch", err)

    def test_world_hkjc_scheduled_by_existing_starter_template(self):
        root = Path(__file__).resolve().parents[1]
        world = json.loads((root / "transcripts/world-types.json").read_text())
        template = world["world.hkjc"]["scheduled_by"]
        self.assertEqual(template, "transcripts/sessions/stream-hkjc.md")
        self.assertTrue((root / template).is_file())

    def test_source_hash_and_path_boundary(self):
        source = dict(path="transcripts/evidence/card.html", url="https://racing.hkjc.com/card",
                      fetched_at=FIRST, sha256=hashlib.sha256(b"raw").hexdigest())
        doc = dict(source=source)
        root = Path.cwd()
        def read(path):
            return json.dumps(doc).encode() if path.name == "card.json" else b"raw"
        with patch.object(Path, "read_bytes", read):
            self.assertEqual(document(root / "card.json", root)[0], doc)
            for field, bad in (("sha256", "bad"), ("path", "../escape"), ("url", "https://example.com/card")):
                changed = copy.deepcopy(doc)
                changed["source"][field] = bad
                with patch.object(Path, "read_bytes", return_value=json.dumps(changed).encode()):
                    with self.assertRaises(ValueError): document(root / "card.json", root)


if __name__ == "__main__":
    unittest.main()
