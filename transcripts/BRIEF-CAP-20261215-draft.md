<!-- Counsel's brief, 15 December 2026, for the read gate of one push of his (`tools/jack push … --opens CAP-20261215`; RUNBOOK, `jack push`). It is under §2(a) of transcripts/RECUT-C2-reversible-20261215.md (sha256 09061f92…, at 5fce3de8). It was written against jack's `main` at `bd5adee4`. -->

# BRIEF-CAP-20261215: the cap for L1a's pins and §4's items, and two rows of §4

## What the push does

The push makes three edits and nothing else:
1. `judge/scope.json`: `cap` goes from 9100 to **9700**.
2. SPEC §10's block: the same.
3. SPEC §10's history of the cap gains one clause after "raised to 9100 at C2a-3's opening, for the tests and pins of the window's code;". The clause reads: "raised to 9700 by the push that opens CAP-20261215, for L1a's pins and the items of transcripts/RECUT-C2-reversible-20261215.md §4, restoring the 82 lines of seq 7615; pre-stated in transcripts/BRIEF-CAP-20261215-draft.md;".

`judge/status.py` lines 481 and 522, and `tests/test_status_third.py`, keep 9100. They are about C2a-3's window, and `pins/replay.py` pins `status.py`'s bytes.

## Two rows of the short text's §4, at his word of 15 December (ADVISER.md 807)

His grant of this brief also grants these two rows, as rows of `RECUT-C2-reversible-20261215.md` §4 with that text's rules. That text binds nothing until his grant of it, and until then the re-cut's order stands ("Nothing else of C2 is built before its exit", `RECUT-C2-20261206.md` line 18; L1 first, the amendment's §3). So neither row is built, nor this brief granted, before his grant of the short text is on `main`. `lane-build.md` and `lane-read.md` take a row from either text's table, and check his grant of the text the row is in and, for a row of this brief, his grant of the short text too.

| item | branch | May change |
|---|---|---|
| **In place of §4's first row.** The herald takes first the proposals, open or being made again, holding a resolution whose forecast falls due within 60 minutes of its run, soonest due first; then the rest, oldest first. Taking first means merging first. The herald merges no later proposal until the first in this order is green or red: not while its checks are queued or running, nor while its head, gone stale, is being made again. It waits at most 60 minutes for each head, from its filing or, once stale, from its going stale. When those 60 minutes pass, the herald goes on in order as though that head were not there, until the head is green or red or a new head is made; the proposal keeps its age, and a new head has 60 minutes of its own. A proposal's age runs from its first filing: the earliest pull request, open or closed, whose head's signed `proposal` entry has the same signer and the same title up to its first colon. So a re-proposal keeps its place; a title already merged counts from its new filing. A party may also hold a place by filing early under a title and later filing other work under it; that moves the order only, by at most 60 minutes a head, and the judge and the tests still decide what merges. 60 minutes is the time a merge's checks take, about 45, with a margin. After L1a is in. | `LANE-20261215-herald-order` | `tools/runner/herald.sh`, `tests/test_runner_herald*.py` |
| **A fifth row.** For a stale proposal of counsel's, the herald leaves the pull request open, in its place, and dispatches the courier's re-sign of its branch (`counsel-sign.yml`, input `branch`), at most once after each sign counsel files; a dispatch that fails is printed and does not end the herald's run. It is live only once the courier's new trigger is installed, and after L1a is in. | `LANE-20261215-counsel-resign` | `tools/runner/herald.sh`, `tests/test_runner_herald*.py` |

**For the fifth row, the courier's side is the signing job's piece, L1c-2,** counsel's text `transcripts/L1C2-20261215-sign.md` (drafted, not yet his to grant; ADVISER.md 812, 813, 815): the courier's `counsel-sign` moved into jack's tree, read by the other family, and installed by his act on the runner, under the ruleset. Its lines, about 750 counted, are **not in this brief's sum**: they come in the pace push. Until that piece is installed, the fifth row's dispatch does nothing, and the cap push and L1a's install do not make counsel's re-sign available. As that piece gives it, `counsel-sign` gains the dispatch and re-signs only as the amendment's §2 item 1 gives it (`RECUT-C2-AMEND-20261208.md` line 15). It re-signs only a `counsel/<name>` branch whose open pull request is stale, and on which nothing but `log.jsonl` has changed since the proposal counsel's key last signed: a proposal it finds in the branch's own `log.jsonl`, as the kernel checks it, never in the dispatch's input or the pull request. It merges `main` in, keeping `main`'s `log.jsonl`, and signs the request's lines again, on the same branch: his act adds this one exception to the courier's rule that a second act is a new branch, for the dispatch alone.

The herald only triggers, and the signer decides. The herald reads the party from the pull request's body, which is not signed, so that line chooses nothing.

This row takes over, from the amendment's L1c, its line 15's change to the herald and its once-only bound, and line 17's pin for the dispatch, as this row's tests. That is a loosening, said plainly: line 17 asks a pin of its own, a reviewer's mutant and twin; here the builder's tests stand in its place, read by the other family as all lane code is (the short text's §3). It replaces line 16's turn: the pull request keeps its place in the queue instead. The courier's side stays as line 15 gives it.

## How it comes about

The steps, in order:
1. This brief reaches `main`.
2. A reader of the other family accepts it, in a `REVIEW-CAP-20261215-*.md` brought to `main` by a proposal that is not counsel's.
3. He grants the brief by its hash, once his grant of the short text is on `main`.
4. Counsel cuts `counsel/push-cap-20261215`: one commit on `main` with a filled `Proposer:` trailer, making only the three edits. It must contain `origin/main` when he pushes.
5. His paste checks that its diff against `main` is exactly the three edits, waits for a quiet lane, and runs `tools/jack push counsel/push-cap-20261215 --opens CAP-20261215 --review none`.

`--review none` records that the push's own diff was not read: the three edits are checked byte for byte instead, and the read is the gate's read of this brief.

The push comes first, ahead of the text for the pace's mends, at his word of 15 December (ADVISER.md 802).

## The sum

| what | counted lines | source |
|---|---|---|
| `main` after L1a's body | 9,026 | measured (`judge.counted_lines`, `bd5adee4`) |
| L1a's pins | 32 | measured: #2093's head counts 9,058 (runner #1898) |
| seq 7615's lines, restored | 82 | his grant at seq 7615 |
| the herald's order | 60 | estimate: tests only (`herald.sh` is shell) |
| counsel's re-sign | 40 | estimate: tests only |
| opencode pinned, with the check of steel | 120 | estimate: the check 60, its tests 60 |
| steel's units and timers | 70 | estimate: the check extended 30, tests 40 |
| the hkjc stream's resolver | 270 | estimate: scoring against the closing odds 150, tests 120 |
| **cap** | **9,700** | his "§4's items and the 82" (ADVISER.md 798, 802), with the fifth row |

## What binds the figure

- **The judge refuses any proposal over the cap** (SPEC §10 item 10).
- **The estimates may be low.** L1a's tests came in 74% over their estimate, and no §4 row includes pins.
- **The 82 restored to seq 7615 are not for overruns.** An item that runs over takes lines from the rows after it. Each §4 proposal's reader checks that the counted lines at its head are at most 9,618 (9,700 less 82). A row that would go over goes to him first (re-cut line 66).
- **The pace mend is itself a push of his under §2.** It can carry any shortfall found by then, its own tests, and L1b to L1e's lines on fresher estimates.

## For the reader

Test the arithmetic and every measured figure, check that the push makes only the three edits, and judge whether the two rows and the estimates are fair.
