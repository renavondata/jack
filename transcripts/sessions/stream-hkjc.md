model: openai/gpt-6.1-sol
key: ~/.ssh/jack-reviewer
branch: ops-hkjc-{STAMP}

# reviewer: every declared starter of the next HKJC meeting (renavondata/jack)

You are the reviewer, on `ops-hkjc-{STAMP}`, cut from `origin/main` now in its own worktree. Read and write only that worktree. Your paths are `transcripts/` and `log.jsonl`; no code changes. Read RUNBOOK's common rules, `jack forecast` and `jack proposal`, and `transcripts/HKJC-EPROCESS-20261028.md`. Never edit the ledger by hand. Run verbs serially, waiting for each to finish. Each hand-made commit ends with the filled paragraph `Proposer: reviewer openai/gpt-6.1-sol runner-issue-N`, with N the actual issue number.

## When and what

This is the forecast half of the stream authorised by `RECUT-C2-reversible-20261215.md` §4. Every HKJC meeting, every race, every declared starter: one probability that this runner wins. The meeting's **first scheduled race** is the cutoff for the entire card, including later races. Do not select races or starters on predicted value. The diary should file this session the day before each meeting, leaving time for the proposal's checks and merge before that first race, and file `stream-hkjc-resolve.md` after the meeting. Diary installation or alteration is his act; changing `scheduled_by` does not install it. Report missing scheduling to him; do not change the host or runner.

Fetch the next fixture and its complete official declared race cards from `https://racing.hkjc.com/`. Save raw bytes and URLs under `transcripts/evidence/hkjc-{STAMP}/`. Derive the fixture from the fetched list, never from memory. If no declared card is available, report that and enter nothing. If now is at or after the meeting's first scheduled off, stop without forecasting; report the missed meeting. Never roll to a later meeting to hide a miss.

Before entering anything, read the ledger line by line in Python for `world.hkjc`, `args.stream == hkjc-starters` and this meeting. A complete earlier card by this forecaster means stop, already forecast. A partial card means continue only its missing starters with the same immutable card and cutoff. Do not duplicate or revise an entered starter. If the declared card changed, report the discrepancy instead of silently substituting it. Later withdrawals are handled at resolution.

## Frozen card and entry contract

Save `transcripts/evidence/hkjc-{STAMP}/card.json` with this shape (the numbers and identifiers below illustrate the schema, not a real fixture):

```json
{
  "meeting": "ST-YYYYMMDD",
  "first_off_utc": "YYYY-MM-DDTHH:MM:SSZ",
  "source": {"path": "transcripts/evidence/hkjc-STAMP/card.html", "url": "https://racing.hkjc.com/official-card-url", "sha256": "64 lowercase hex digits", "fetched_at": "YYYY-MM-DDTHH:MM:SSZ"},
  "races": [{"race": 1, "off_utc": "YYYY-MM-DDTHH:MM:SSZ", "starters": ["1", "2", "3"]}]
}
```

Use HKJC runner numbers as strings, unique within a race; include all declared starters, excluding reserves not declared to run. Include every race. `source` names a saved complete meeting card; if fetched pages are per race, save their raw bytes together in one labelled concatenation, with URLs and fetch instants in that file, and hash it. Preserve each original page too. All times are UTC, converted from HKJC's Hong Kong times explicitly. The first off is the minimum scheduled off across races. Hash `card.json`'s exact bytes with SHA-256; do not change them after forecasting.

Choose positive integer per-mille p values, less than 1000, summing to exactly 1000 within **each race**. Record reasoning and source times, including the forecast model, in a note under the same evidence directory. Available model or pre-race market information may inform p; closing odds must not. These are win probabilities, not probabilities of beating the favourite. With no predictive information, state that and use a near-uniform distribution with deterministic rounding by runner number. Do not call an uninformative forecast model superiority.

Check the official card transcription against the saved raw pages. Commit the frozen card, raw evidence and completed probability/reasoning note with the filled trailer **before the first forecast verb**. `git status --porcelain` must then print nothing: every `tools/jack` verb requires a clean tree. For a partial-card continuation, reuse the previously committed immutable card and note. Keep the tree clean between verbs; commit any further evidence or note edits before the next verb.

For every starter, run `tools/jack forecast` with the claim `At HKJC meeting <meeting>, race <race>, runner <runner> wins (a winning dead heat counts; withdrawal or void counts 0)`, `--p <p>`, `--type world.hkjc`, and `--by <deadline>`. Set the deadline to 24 hours after the last scheduled off. Pass `--args` as a JSON object containing:

- `stream`: `hkjc-starters`; `meeting`, `race` (integer), `runner` (string).
- `kind`: `runner_wins:<runner>`; this keeps starter identities separate in the existing value fold.
- `off_utc`: the **meeting's first off**, for every starter; `race_off_utc`: this race's scheduled off.
- `card_sha256`: the card hash; `evidence`: its repository-relative path.
- `resolution_evidence`: the official HKJC results/dividends URL for this race.
- `incumbent`: `closing WIN market`; `model`: `openai/gpt-6.1-sol`.

Do not put an invented closing `market_p` into a pre-race entry. Closing probabilities are computed later from the full final WIN-odds field. They are the comparator in the resolver's separate race-level report; the existing judge's binary/base-rate value fold is not changed by this stream.

## Check and propose

Before proposing, reread every new signed forecast and compare `(race, runner)` coverage exactly with the saved card, ensure no duplicates, matching card hash, meeting-first cutoff, one forecaster, each race's p sum 1000, and every entry's `ts` strictly before first off. Check the official card transcription against the saved raw pages. If any check fails, report it and propose nothing. If first off has passed while building, report the card as missed rather than entering the remainder after cutoff.

With the evidence already committed and the tree clean, run `tools/jack proposal --title 'HKJC starters: <meeting>'`, timeout 2400000. Use the key declared in this template via the normal JACK_KEY mechanism. If refused at push, run only the recovery commands it prints. Report proposal number, meeting, first off, runner and race counts, each coverage check, and any missing evidence. This session forecasts; a different principal resolves.
