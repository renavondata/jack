<!-- Counsel's brief, 16 December 2026, for the read gate of one push of his (`tools/jack push … --opens CAP2-20261216`; RUNBOOK, `jack push`). It is under §2(a) of transcripts/RECUT-C2-reversible-20261215.md (sha256 09061f92…), and it follows transcripts/BRIEF-CAP-20261215-draft.md (sha256 4e470a54…), whose "What binds the figure" sends a shortfall to him. It was written against jack's `main` at `4dec80d3`. -->

# BRIEF-CAP2-20261216: the cap for the §4 rows that ran over

## Why

The rows built under BRIEF-CAP-20261215 ran 82% over their estimates: the opencode pin 95, the herald order 270 after its read's mend (129 before it), and hkjc 455, 820 lines against 450 estimated for the three (ADVISER.md 867, 877). Under 9,700 the herald order cannot land beside hkjc (the pair counts 9,783), and steel's units and the fifth row have no room. By that brief's line 59 the shortfall went to him (ADVISER.md 868, 878). This brief raises the cap for those rows and nothing else. It grants no row, and it changes no rule of either text but the rows' bound (below).

## What the push does

The push makes three edits and nothing else:
1. `judge/scope.json`: `cap` goes from 9700 to **10450**.
2. SPEC §10's block: the same.
3. SPEC §10's history of the cap gains one clause after "pre-stated in transcripts/BRIEF-CAP-20261215-draft.md;". The clause reads: " raised to 10450 by the push that opens CAP2-20261216, for the §4 rows that ran over their estimates; pre-stated in transcripts/BRIEF-CAP2-20261216-draft.md;".

`judge/status.py` lines 481 and 522, and `tests/test_status_third.py`, keep 9100, as before.

## How it comes about

The steps, in order:
1. This brief reaches `main`.
2. A reader of the other family accepts it, in a `REVIEW-CAP2-20261216-*.md` brought to `main` by a proposal that is not counsel's.
3. He grants the brief by its hash.
4. Counsel cuts `counsel/push-cap2-20261216`: one commit on `main` with a filled `Proposer:` trailer, making only the three edits.
5. His paste checks that commit against the three edits byte for byte, enters his grant, and runs `tools/jack push counsel/push-cap2-20261216 --opens CAP2-20261216 --review none` at once after it, as for BRIEF-CAP-20261215: right after an entry of his, no merge can land.

## The sum

Measured figures are `judge.counted_lines` of each head merged onto `main` at `4dec80d3` (ADVISER.md 877, 878). Estimates are scaled by 1.82, since today's rows ran 82% over. A read's mend is set at today's measured mends (hkjc +135, the herald order +141), and the margin is about one more such mend, so that a third cap text is less likely (ADVISER.md 881, 882). Steel's units and the fifth row carry no mend of their own, and a failed read of either could still need one. A row that runs past the rows' bound still goes to him.

| what | counted lines | source |
|---|---|---|
| `main` with hkjc (#2149) | 9,513 | measured, `cbcb934a` |
| the opencode pin | 95 | measured, `1d6ca2bf` (read passed) |
| the herald order | 270 | measured, `79882261` (read pending) |
| the herald order's second read's mends | 140 | today's two mends measured 135 and 141 |
| steel's units and timers | 130 | estimate: 70 × 1.82 |
| the fifth row's dispatch | 75 | estimate: 40 × 1.82 |
| seq 7615's lines, kept | 82 | his grant at seq 7615 |
| margin | 145 | about one more mend |
| **cap** | **10,450** | |

L1c-2's piece (about 750, BRIEF-CAP-20261215's fifth row) is not in this sum. It is a text of its own under §2, and its lines come in the pace push, as its text says.

## What binds the figure

- **The judge refuses any proposal over the cap** (SPEC §10 item 10).
- **The 82 stay his. The rows' bound is 10,368** (10,450 less 82), in place of BRIEF-CAP-20261215's 9,618, but never more than `judge/scope.json`'s `cap` less 82: until the push lands, 9,618 still binds. Each §4 proposal's reader checks the counted lines at its head against it. A row that would go over goes to him first, as before. A later push that raises the cap for anything else does not move this figure: only a `BRIEF-CAP*` that states a rows' bound does.
- **`lane-build.md` and `lane-read.md`** read the rows' bound mechanically: of the `transcripts/BRIEF-CAP*-draft.md` on `main` whose hash a grant of his names, the one with the highest grant `seq`; the figure in its sentence beginning "The rows' bound is" (in BRIEF-CAP-20261215, which has none, 9,618); and never more than the cap less 82. This brief's proposal brings that change.
- **Counsel counts the rows together** before filing a row's proposal, by `git merge-tree` onto the then `main`, since each reader sees one head (ADVISER.md 869). A set of rows over 10,368 goes to him first.
