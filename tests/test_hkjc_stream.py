"""Starter coverage, closing-market arithmetic and pre-meeting/evidence boundaries."""
import copy
import hashlib
import json
import math
import unittest
from pathlib import Path
from unittest.mock import patch

from tools.hkjc.resolve import document, resolve, series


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
    return resolve(card, "hash", results, entries, now)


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
        for mutation in ("field", "live", "nan", "zero", "missing", "meeting", "winner", "deadline"):
            card, results, entries = fixture()
            r = results["races"][0]
            if mutation == "field": r["runners"].pop()
            if mutation == "live": results["source"]["fetched_at"] = FIRST
            if mutation == "nan": r["runners"][0]["odds"] = float("nan")
            if mutation == "zero": r["runners"][0]["odds"] = 0
            if mutation == "missing": r["runners"][0]["odds"] = None
            if mutation == "meeting": results["meeting"] = "HV-20261220"
            if mutation == "winner": r["runners"][1]["won"] = False
            if mutation == "deadline": entries[0]["body"]["resolves_by"] = FIRST
            with self.subTest(mutation=mutation), self.assertRaises(ValueError):
                run(card, results, entries)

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
