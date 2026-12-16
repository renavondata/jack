#!/usr/bin/env python3
"""HKJC starter outcomes and the race-level closing-market comparison. No ledger writes."""
import argparse
import hashlib
import json
import math
import re
from datetime import datetime
from pathlib import Path


def instant(value):
    require(isinstance(value, str) and re.fullmatch(r"[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z", value), "invalid UTC instant")
    return datetime.strptime(value, "%Y-%m-%dT%H:%M:%SZ")


def require(condition, reason):
    if not condition:
        raise ValueError(reason)


def indexed(rows, field):
    keys = [r[field] for r in rows]
    if field == "race":
        require(all(type(k) is int and k > 0 for k in keys), "invalid race number")
    require(len(keys) == len(set(keys)), "duplicate " + field)
    return dict(zip(keys, rows))


def document(path, root):
    """Verify the saved raw source of a manually transcribed card/results document."""
    data = Path(path).read_bytes()
    doc = json.loads(data)
    source = doc["source"]
    relative = Path(source["path"])
    require(not relative.is_absolute() and ".." not in relative.parts, "source path must be relative")
    target = (root / relative).resolve()
    require(target.is_relative_to(root.resolve()), "source escapes repository")
    require(source["url"].startswith("https://racing.hkjc.com/"), "source is not HKJC")
    instant(source["fetched_at"])
    require(hashlib.sha256(target.read_bytes()).hexdigest() == source["sha256"], "source hash mismatch")
    return doc, hashlib.sha256(data).hexdigest()


def resolve(card, card_hash, results, entries, as_of, forecaster, party="builder"):
    """Resolve a single forecaster's complete card; leave pending races undecided."""
    instant(as_of)
    first = card["first_off_utc"]
    instant(first)
    instant(card["source"]["fetched_at"])
    instant(results["source"]["fetched_at"])
    require(forecaster != party, "self judgement")
    races = indexed(card["races"], "race")
    require(bool(races), "empty meeting")
    for n, race in races.items():
        instant(race["off_utc"])
        starters = race["starters"]
        require(starters and all(isinstance(s, str) and s for s in starters) and len(starters) == len(set(starters)), "invalid starters")
    require(bool(races) and first == min(r["off_utc"] for r in races.values()), "first off mismatch")
    require(card["source"]["fetched_at"] < first, "card fetched after cutoff")
    require(results["meeting"] == card["meeting"], "wrong results meeting")
    final = indexed(results["races"], "race")
    require(set(final) <= set(races), "unknown results race")
    forecasts = {}
    for e in entries:
        b = e["body"]
        a = b.get("args", {})
        if e["type"] != "forecast" or b.get("type") != "world.hkjc" or not isinstance(a, dict) or a.get("stream") != "hkjc-starters":
            continue
        if (e["proposer"], a.get("meeting"), a.get("card_sha256")) != (forecaster, card["meeting"], card_hash):
            continue
        require(type(a["race"]) is int and a["race"] > 0, "invalid forecast race")
        require(isinstance(a["runner"], str) and a["runner"], "invalid forecast runner")
        key = a["race"], a["runner"]
        require(key not in forecasts, "duplicate starter forecast")
        require(a["card_sha256"] == card_hash and a["off_utc"] == first, "forecast card/cutoff mismatch")
        require(a["kind"] == "runner_wins:" + a["runner"], "runner kind mismatch")
        instant(e["ts"])
        require(card["source"]["fetched_at"] <= e["ts"] < first, "forecast outside pre-meeting window")
        require(type(b["p"]) is int and 0 < b["p"] < 1000, "invalid per-mille probability")
        forecasts[key] = e
    expected = {(n, s) for n, r in races.items() for s in r["starters"]}
    require(set(forecasts) == expected, "forecasts do not cover declared starters exactly")
    done = {e["body"]["forecast"] for e in entries if e["type"] == "resolution"}
    outcomes, scores, pending, excluded = [], [], [], []
    for n, race in sorted(races.items()):
        starters = race["starters"]
        fs = {s: forecasts[n, s] for s in starters}
        require(sum(e["body"]["p"] for e in fs.values()) == 1000, "race probabilities must sum to 1000")
        result = final.get(n)
        if result is None or result["status"] == "pending":
            pending.append(n)
            continue
        require(result["status"] in ("final", "void"), "unknown race status")
        require(race["off_utc"] < results["source"]["fetched_at"] <= as_of, "results not fetched after off / by as-of")
        runners = indexed(result["runners"], "runner")
        require(set(runners) == set(starters), "results must account for every declared starter")
        require(all(r["status"] in ("ran", "withdrawn") and type(r["won"]) is bool for r in runners.values()), "invalid runner status/outcome")
        active = {s: r for s, r in runners.items() if r["status"] == "ran"}
        winners = [s for s, r in runners.items() if r["won"]]
        require(all(not r["won"] and r.get("odds") is None for r in runners.values() if r["status"] == "withdrawn"), "invalid withdrawal")
        require(not winners if result["status"] == "void" else bool(winners), "invalid winners")
        for s, e in fs.items():
            if e["seq"] not in done:
                outcomes.append(dict(forecast=e["seq"], runner=s, race=n, outcome=int(s in winners)))
        if result["status"] == "void" or len(winners) != 1:
            excluded.append(dict(race=n, reason="void" if result["status"] == "void" else "dead heat"))
            continue
        odds = {s: r["odds"] for s, r in active.items()}
        require(all(type(o) in (int, float) and math.isfinite(o) and o > 0 for o in odds.values()), "missing/invalid closing WIN odds")
        total_market = sum(1 / o for o in odds.values())
        total_forecast = sum(fs[s]["body"]["p"] for s in active)
        winner = winners[0]
        market = (1 / odds[winner]) / total_market
        forecast = fs[winner]["body"]["p"] / total_forecast
        loss = lambda p: -math.log(min(.999, max(.001, p)))
        scores.append(dict(meeting=card["meeting"], race=n, off_utc=race["off_utc"],
                           forecaster=fs[winner]["proposer"], winner=winner, market_p=market,
                           forecast_p=forecast, market_loss=loss(market), forecast_loss=loss(forecast)))
    return dict(meeting=card["meeting"], card_sha256=card_hash, outcomes=outcomes,
                scores=scores, pending=pending, excluded=excluded)


def series(reports):
    """One chronological item per single-winner race, not one bet per starter."""
    rows = [r for report in reports for r in report["scores"]]
    require(len({(r["meeting"], r["race"]) for r in rows}) == len(rows), "duplicate scored race")
    require(len({r["forecaster"] for r in rows}) <= 1, "mixed forecasters")
    s1, s2, n, wealth, maximum, crossing = 0.0, 2.0, 2, 1.0, 1.0, None
    for i, row in enumerate(sorted(rows, key=lambda r: (instant(r["off_utc"]), r["meeting"], r["race"])), 1):
        x = (row["market_loss"] - row["forecast_loss"]) / math.log(999)
        require(math.isfinite(x) and abs(x) <= 1 + 1e-12, "invalid bounded loss difference")
        lam = min(max(0.0, s1 / s2), 1 - 1 / (n + 2))
        wealth *= 1 + lam * x
        maximum = max(maximum, wealth)
        if wealth >= 20 and crossing is None:
            crossing = i
        s1, s2, n = s1 + x, s2 + x * x, n + 1
    return dict(races=len(rows), E=wealth, max_E=maximum, first_E_20=crossing,
                mean_market_loss=sum(r["market_loss"] for r in rows) / len(rows) if rows else None,
                mean_forecast_loss=sum(r["forecast_loss"] for r in rows) / len(rows) if rows else None)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    one = commands.add_parser("resolve")
    one.add_argument("card")
    one.add_argument("results")
    one.add_argument("--log", default="log.jsonl")
    one.add_argument("--as-of", required=True)
    one.add_argument("--forecaster", required=True)
    one.add_argument("--party", default="builder")
    many = commands.add_parser("score")
    many.add_argument("reports", nargs="+")
    args = parser.parse_args(argv)
    try:
        if args.command == "score":
            output = series([json.loads(Path(p).read_text()) for p in args.reports])
        else:
            root = Path(__file__).resolve().parents[2]
            card, digest = document(args.card, root)
            results, result_hash = document(args.results, root)
            with open(args.log) as ledger:
                entries = [json.loads(line) for line in ledger]
            output = resolve(card, digest, results, entries, args.as_of, args.forecaster, args.party)
            output.update(results_sha256=result_hash, source=results["source"], as_of=args.as_of)
        print(json.dumps(output, indent=2, allow_nan=False))
    except (ValueError, KeyError, TypeError, OSError, ZeroDivisionError) as exc:
        parser.exit(1, f"HKJC: {exc}\n")


if __name__ == "__main__":
    main()
