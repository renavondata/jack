<!-- Counsel's brief, 16 December 2026, for the read gate of one push of his (`tools/jack push … --opens CAP2-20261216`; RUNBOOK, `jack push`). It is under §2(a) of transcripts/RECUT-C2-reversible-20261215.md (sha256 09061f92…), and it follows transcripts/BRIEF-CAP-20261215-draft.md (sha256 4e470a54…), whose "What binds the figure" sends a shortfall to him. It was written against jack's `main` at `4dec80d3`. -->

# BRIEF-CAP2-20261216: the cap for the §4 rows that ran over

## Why

The rows built under BRIEF-CAP-20261215 ran 51% over their estimates (ADVISER.md 867): the opencode pin 95, the herald order 129 and then 270 after its read's mend, hkjc 455, against 450 estimated for all three. Under 9,700 the herald order cannot land beside hkjc (the pair counts 9,783), and steel's units and the fifth row have no room. By that brief's line 59 the shortfall went to him (ADVISER.md 868, 878). This brief raises the cap for those rows and nothing else. It grants no row, and it changes no rule of either text.

## What the push does

The push makes three edits and nothing else:
1. `judge/scope.json`: `cap` goes from 9700 to **10200**.
2. SPEC §10's block: the same.
3. SPEC §10's history of the cap gains one clause after "pre-stated in transcripts/BRIEF-CAP-20261215-draft.md;". The clause reads: " raised to 10200 by the push that opens CAP2-20261216, for the §4 rows that ran over their estimates; pre-stated in transcripts/BRIEF-CAP2-20261216-draft.md;".

`judge/status.py` lines 481 and 522, and `tests/test_status_third.py`, keep 9100, as before.

## How it comes about

The steps, in order:
1. This brief reaches `main`.
2. A reader of the other family accepts it, in a `REVIEW-CAP2-20261216-*.md` brought to `main` by a proposal that is not counsel's.
3. He grants the brief by its hash.
4. Counsel cuts `counsel/push-cap2-20261216`: one commit on `main` with a filled `Proposer:` trailer, making only the three edits.
5. His paste checks that commit against the three edits byte for byte, enters his grant, and runs `tools/jack push counsel/push-cap2-20261216 --opens CAP2-20261216 --review none` at once after it, as for BRIEF-CAP-20261215: right after an entry of his, no merge can land.

## The sum

Measured figures are `judge.counted_lines` of each head merged onto `main` at `4dec80d3` (ADVISER.md 877, 878). Estimates carry half again, since today's rows ran 51% over.

| what | counted lines | source |
|---|---|---|
| `main` with hkjc (#2149) | 9,513 | measured, `cbcb934a` |
| the opencode pin | 95 | measured, `1d6ca2bf` (read passed) |
| the herald order | 270 | measured, `79882261` (read pending) |
| the herald order's read's mends | 75 | estimate: its first read found five BLOCKs |
| steel's units and timers | 105 | estimate: 70, and half again |
| the fifth row's dispatch | 60 | estimate: 40, and half again |
| seq 7615's lines, kept | 82 | his grant at seq 7615 |
| **cap** | **10,200** | the sum |

L1c-2's piece (about 750, BRIEF-CAP-20261215's fifth row) is not in this sum. It is a text of its own under §2 and carries its lines in its own push.

## What binds the figure

- **The judge refuses any proposal over the cap** (SPEC §10 item 10).
- **The 82 stay his.** Each §4 proposal's reader checks that the counted lines at its head are at most **10,118** (10,200 less 82), in place of BRIEF-CAP-20261215's 9,618. A row that would go over goes to him first, as before.
- **`lane-build.md` and `lane-read.md`** read their bound as the cap less 82, so they need no further change when a cap brief raises it; this brief's proposal brings that change.
- **Counsel counts the rows together** before filing a row's proposal, by `git merge-tree` onto the then `main`, since each reader sees one head (ADVISER.md 869). A set of rows over 10,118 goes to him first.
