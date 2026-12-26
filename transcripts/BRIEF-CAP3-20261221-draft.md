<!-- Counsel's brief, 21 December 2026, cut again on 26 December after its outside read (runner #2209: FAIL, F1 and F2 BLOCK, F3 and F4 FIX). It is for the read gate of one push of his (`tools/jack push … --opens CAP3-20261221`; RUNBOOK, `jack push`). It is under §2(a) of transcripts/RECUT-C2-reversible-20261215.md, and it follows transcripts/BRIEF-CAP2-20261216-draft.md. It was written against jack's `main` at `80bd538e`. -->

# BRIEF-CAP3-20261221: the cap for four L1 pieces and the drafted rows

## Why

`main` counts 10,347 lines at `80bd538e` (`judge.counted_lines` over `judge/scope.json`'s `counted`), against a cap of 10,450 and BRIEF-CAP2's rows' bound of 10,368. That leaves 21 lines. Waiting on room are:
- four pieces of L1: L1b, L1c-1, L1d and L1e;
- the lane rows that BRIEF-CAP and BRIEF-CAP2 sized, which were never built;
- the host row of HOST-PARTIES-20261226;
- the one-pass row of BRIEF-MAINT3-20261226;
- the next maintenance text.

**L1c-2 is not here.** BRIEF-CAP2 line 43 (seq 11575) makes it "a text of its own under §2", and BRIEF-PACE line 224 (seq 11643) has its lines come in "the push of L1c-2's own text, which raises the cap for them in that push". This brief changes neither.

**This is not the last cap of C2.** Other things still want room, each under a text of its own:
- L1c-2;
- the exit's text (re-cut lines 46 and 49);
- L3 (line 55);
- the second text's items (line 57);
- the evaluator of the window that closes C2 (line 40).

It grants no piece or row. Each still needs its own text's grant (A2.10). It changes no rule of any other text, except the rows' bound and the three templates below.

## What the push does

The push makes three edits and nothing else:
1. `judge/scope.json`: `cap` goes from 10450 to **13010**.
2. SPEC §10's block: the same.
3. SPEC §10's history of the cap gains one clause, after "pre-stated in transcripts/BRIEF-CAP2-20261216-draft.md;". The clause reads: " raised to 13010 by the push that opens CAP3-20261221, for four L1 pieces and the rows its brief names; pre-stated in transcripts/BRIEF-CAP3-20261221-draft.md;".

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
- **A piece's or row's figure is its draft's bound.** No draft below is on `main` or granted. Each is named by branch and head.
- **The four L1 pieces** are to be cut again after the host work (reversible re-cut lines 29 and 40). A piece that then runs past its line goes to him first.
- **Copied files** are counted exactly from the runner. **New code** is counsel's estimate, scaled by 1.82, as BRIEF-CAP2 scales.
- **A row never built** keeps BRIEF-CAP2's figure.
- **The margin** is about two of BRIEF-CAP2's measured read mends (135 and 141), across some twelve proposals. A mend past it stops at the rows' bound and goes to him.

| what | counted lines | source |
|---|---|---|
| `main` at `80bd538e` | 10,347 | measured |
| L1b, the re-proposer | 470 | its draft's bound (`counsel/l1b-repropose-20261221` at `16b9ebac`); 144 copied |
| L1c-1, the courier's acts | 510 | its draft's bound (`counsel/l1c1-acts-20261221` at `3b4f9029`); 186 copied |
| L1d, the session runner | 300 | its draft's bound (`counsel/l1d-run-20261221` at `0ad09313`); shell not counted |
| L1e, the diary, with its hold | 340 | its draft's bound (`counsel/l1e-diary-20261221` at `fa99aa3e`); 46 copied |
| BRIEF-CAP's fifth row, the herald's dispatch (`LANE-20261215-counsel-resign`) | 75 | BRIEF-CAP2's estimate, 40 × 1.82; never built; it dispatches L1c-2's re-sign |
| steel's units and timers (`LANE-20261215-host-units`) | 130 | BRIEF-CAP2's estimate, 70 × 1.82; never built |
| the host row (`LANE-20261226-host-parties`) | 280 | its draft's bound (`transcripts/BRIEF-HOST-PARTIES-20261226-draft.md` on `counsel/host-parties-20261226` at `8a592876`) |
| the one-pass row (`LANE-20261226-one-pass`) | 170 | its draft's bound (`transcripts/BRIEF-MAINT3-20261226-draft.md` on `counsel/maint3-20261226`) |
| the next maintenance text (`BRIEF-MAINT2-20261221`) | 17 | its bound, all in `tests/`; it fits today's 21, and if it lands first this line goes into `main`'s count |
| seq 7615's lines, kept | 82 | his grant at seq 7615 |
| margin | 289 | about two read mends |
| **cap** | **13,010** | |

**Not in the sum: the read-branch row** (`BRIEF-READ-BRANCH-20261217` §5). Its text failed its outside read (runner #2028: F1 to F3 BLOCK). It has no accepting review and no grant on `main`, and it waits for a design of its own.

## What binds the figure

- **The judge refuses any proposal over the cap** (SPEC §10 item 10).
- **The 82 stay his. The rows' bound is 12,928** (13,010 less 82), in place of BRIEF-CAP2's 10,368, but never more than `judge/scope.json`'s `cap` less 82. Until the push lands, 10,368 still binds.
- **Every session that builds or reads a piece, or a row not yet built, checks its own head against the rows' bound,** as `lane-build.md` defines it: the `BRIEF-CAP*` with the highest grant `seq`, and the figure in its sentence beginning "The rows' bound is".
  - Each head holds `main`, so the check counts everything already landed.
  - These do it today:
    - `lane-build.md` and `lane-read.md`, for BRIEF-CAP's fifth row and the host-units row;
    - `maint2-herald-build.md`, by its check (e), and `maint2-read.md`, which runs that check (its question 2), for MAINT2's row.
  - **This brief's proposal brings it to the pieces' three templates:**
    - `fix-piece.md`'s check (d), at line 40 and at the merged head at line 42;
    - `fix-piece-pins.md`'s check (c), at line 19, which then stops before `tools/jack proposal`;
    - `fix-piece-read.md`'s fourth question.
  - A head over the bound stops, and goes to him first.
- **What it does not do.** It raises room only for what its sum names. Anything else that wants room needs another `BRIEF-CAP*`.
