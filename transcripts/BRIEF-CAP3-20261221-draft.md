<!-- Counsel's brief, 21 December 2026, for the read gate of one push of his (`tools/jack push … --opens CAP3-20261221`; RUNBOOK, `jack push`). It is under §2(a) of transcripts/RECUT-C2-reversible-20261215.md, and it follows transcripts/BRIEF-CAP2-20261216-draft.md. It was written against jack's `main` at `1e1e059d`, and its count is restated at `4be3b059`, where it is unchanged. -->

# BRIEF-CAP3-20261221: the cap for the rest of C2's code

## Why

`main` counts 10,347 lines at `4be3b059` (`judge.counted_lines` over `judge/scope.json`'s `counted`), against a cap of 10,450 and BRIEF-CAP2's rows' bound of 10,368. That leaves 21 lines. Waiting on room are:
- the five pieces of L1 (L1b to L1e);
- the lane rows that BRIEF-CAP and BRIEF-CAP2 sized and that were never built;
- the read-branch row;
- the next maintenance text.

CAP and CAP2 each cost him a grant and a push. This brief sizes everything C2's re-cuts still order, so that one more of each is the last.

It grants no piece or row. Each still needs its own text's grant (A2.10), and it changes no rule of any other text but the rows' bound.

## What the push does

The push makes three edits and nothing else:
1. `judge/scope.json`: `cap` goes from 10450 to **13900**.
2. SPEC §10's block: the same.
3. SPEC §10's history of the cap gains one clause, after "pre-stated in transcripts/BRIEF-CAP2-20261216-draft.md;". The clause reads: " raised to 13900 by the push that opens CAP3-20261221, for the rest of C2's code; pre-stated in transcripts/BRIEF-CAP3-20261221-draft.md;".

`judge/status.py` and `tests/test_status_third.py` keep 9100, as before.

## How it comes about

These are the steps of BRIEF-CAP2, in order:
1. This brief reaches `main`.
2. A reader of the other family accepts it, in a `REVIEW-CAP3-20261221-*.md` brought to `main` by a proposal that is not counsel's.
3. He grants the brief by its hash.
4. Counsel cuts `counsel/push-cap3-20261221`: one commit on `main` with a filled `Proposer:` trailer, making only the three edits.
5. His paste checks that commit against the three edits byte for byte. It enters his grant, and runs `tools/jack push counsel/push-cap3-20261221 --opens CAP3-20261221 --review none` straight after it, as for BRIEF-CAP2.

## The sum

**How the figures are got:**
- A piece's bound is its text's own: copied files are counted exactly from the runner, and new code is counsel's estimate scaled by 1.82, as BRIEF-CAP2 scales.
- A row never built keeps BRIEF-CAP2's figure.
- The margin is about two of BRIEF-CAP2's measured read mends (135 and 141). Nine items are to be read, and one mend is likely in several of them.

| what | counted lines | source |
|---|---|---|
| `main` at `4be3b059` | 10,347 | measured |
| L1b, the re-proposer | 470 | its text's bound (`counsel/l1b-repropose-20261221`); 144 copied |
| L1c-1, the courier's acts | 510 | its text's bound; 186 copied |
| L1c-2, the courier's signing, with the re-sign | 1,100 | its text's bound; 326 copied, 420 new × 1.82 |
| L1d, the session runner | 300 | its text's bound; shell not counted |
| L1e, the diary, with its hold | 340 | its text's bound; 46 copied |
| BRIEF-CAP's fifth row, the herald's dispatch (`LANE-20261215-counsel-resign`) | 75 | BRIEF-CAP2's estimate, 40 × 1.82; never built |
| steel's units and timers (`LANE-20261215-host-units`) | 130 | BRIEF-CAP2's estimate, 70 × 1.82; never built |
| the read-branch row (`BRIEF-READ-BRANCH-20261217` §5) | 240 | its text's estimate, 130 × 1.82 |
| the next maintenance text (`BRIEF-MAINT2-20261221`) | 17 | its bound, all in `tests/`; it fits today's 21, and if it lands first this line goes into `main`'s count |
| seq 7615's lines, kept | 82 | his grant at seq 7615 |
| margin | 289 | about two read mends |
| **cap** | **13,900** | |

## The re-sign is kept

L1c-2 carries the amendment's re-sign (its line 15), and BRIEF-CAP's fifth row carries the herald's dispatch of it. This text keeps both, and asks him nothing about them.
- **Together** they are about 435 of the lines above: L1c-2's 1,100 against about 740 for a plain move, plus the fifth row's 75.
- **What they save** is counsel's close and re-file of each stale proposal of counsel's: a courier act and a sign, and up to an hour's hold of the queue each time.
- **What they cost him:** nothing more than a plain move. L1c-2's grant and install are owed either way, and the fifth row, being lane code that the herald fetches from `main`, needs no install.
- **Why they are kept:** cutting them would take a text of his replacing the amendment's line 15 and BRIEF-CAP's fifth row, and his grant of it. That is one owner act more than keeping them, and it saves only lines.

## What binds the figure

- **The judge refuses any proposal over the cap** (SPEC §10 item 10).
- **The 82 stay his. The rows' bound is 13,818** (13,900 less 82), in place of BRIEF-CAP2's 10,368, but never more than `judge/scope.json`'s `cap` less 82. Until the push lands, 10,368 still binds.
  - `lane-build.md` and `lane-read.md` read it as BRIEF-CAP2 says: the `BRIEF-CAP*` with the highest grant `seq`, and the figure in its sentence beginning "The rows' bound is".
  - Each piece's reader checks its own head against its own bound as well.
- **A piece or row that runs past its line above** goes to him first if the rows together would pass 13,818. Counsel counts them together by `git merge-tree` onto the then `main` before filing any proposal, as BRIEF-CAP2 says.
- **What it does not do.** It raises room for C2's code only. Anything else that wants room needs another `BRIEF-CAP*`.
