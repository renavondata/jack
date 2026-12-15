<!-- Counsel's brief, 15 December 2026, for the read gate of one push of his (`tools/jack push … --opens CAP-20261215`; RUNBOOK, `jack push`). It is under §2(a) of transcripts/RECUT-C2-reversible-20261215.md (sha256 09061f92…, at 5fce3de8). It was written against jack's `main` at `bd5adee4`. -->

# BRIEF-CAP-20261215: the cap for L1a's pins and §4's items

## What the push does

The push makes three edits, and nothing else:
1. `judge/scope.json`: `cap` goes from 9100 to **9653**.
2. SPEC §10's block: the same.
3. SPEC §10's history of the cap gains one clause, after "raised to 9100 at C2a-3's opening, for the tests and pins of the window's code;". The clause is: "raised to 9653 by the push that opens CAP-20261215, for L1a's pins and the items of transcripts/RECUT-C2-reversible-20261215.md §4, restoring the 82 lines of seq 7615; pre-stated in transcripts/BRIEF-CAP-20261215-draft.md;".

`judge/status.py` lines 481 and 522, and `tests/test_status_third.py`, keep 9100. They are about C2a-3's window, and `pins/replay.py` pins `status.py`'s bytes.

## How it comes about

The steps are, in order:
1. This brief reaches `main`.
2. A reader of the other family accepts it, in a `REVIEW-CAP-20261215-*.md` brought to `main` by a proposal that is not counsel's.
3. He grants the brief by its hash.
4. Counsel cuts `counsel/push-cap-20261215`: one commit on `main` with a filled `Proposer:` trailer, making only the three edits. It must contain `origin/main` when he pushes.
5. His paste checks that its diff against `main` is exactly the three edits, waits for a quiet lane, and runs `tools/jack push counsel/push-cap-20261215 --opens CAP-20261215 --review none`.

`--review none` records that the push's own diff was not read: the three edits are checked byte for byte instead, and the read is the gate's read of this brief.

The push comes first, ahead of the text for the pace's mends, at his word of 15 December (ADVISER.md 802).

## The sum

| what | counted lines | source |
|---|---|---|
| `main` after L1a's body | 9,026 | measured (`judge.counted_lines`, `bd5adee4`) |
| L1a's pins | 45 | estimate: two pins, whose twins are already written |
| seq 7615's lines, restored | 82 | his grant at seq 7615 |
| §4: the herald's order | 40 | estimate: tests only (`herald.sh` is shell) |
| §4: opencode pinned, with the check of steel | 120 | estimate: the check 60, its tests 60 |
| §4: steel's units and timers | 70 | estimate: the check extended 30, tests 40 |
| §4: the hkjc stream's resolver | 270 | estimate: scoring against the closing odds 150, tests 120 |
| **cap** | **9,653** | his "§4's items and the 82" (ADVISER.md 798, 802) |

## What binds the figure

- **The judge refuses any proposal over the cap** (SPEC §10 item 10).
- **The estimates may be low.** L1a's tests came in 74% over their estimate, and no §4 row includes pins. An item that runs over takes lines from the rows after it. It may not use the 82 restored to seq 7615: each §4 proposal's reader checks that the counted lines at its head are at most 9,571 (9,653 less 82), and a row that would go over goes to him first. The last item finds any shortfall, and that is one question for him (re-cut line 66).
- **What a later push can carry.** The pace mend is itself a push of his under §2. It can carry any shortfall found by then, its own tests, and L1b to L1e's lines on fresher estimates. Their lines are not in this figure.

## For the reader

Test the arithmetic and every measured figure, check that the push makes only the three edits, and judge whether the estimates are fair to §4's rows.
