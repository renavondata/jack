# BRIEF-L1: the cap for the lane's pieces

Counsel's brief, 8 December 2026, for the read gate of one push of the sovereign's (`tools/jack push --opens L1`; RUNBOOK, `jack push`). It was written against `main` at `a774cade`. It opens nothing but that push. It changes no rule of the re-cut (`transcripts/RECUT-C2-20261206.md`, granted at seq 10670) or of any piece's text.

## What the push does

Three edits, and nothing else in the trusted base:
1. `judge/scope.json`: `cap` from 9100 to **10656**.
2. SPEC §10's block: the same.
3. SPEC §10's history of the cap gains one clause after "raised to 9100 at C2a-3's opening, for the tests and pins of the window's code;": "raised to 10656 by the push that opens L1, for the runner's hands moved into jack, pre-stated in transcripts/BRIEF-L1-draft.md from the hands' measured Python and counsel's estimates of the rest, and measured again at L1's exit;".

The branch is `counsel/push-cap-l1`: one commit by counsel on the `main` of the day he pushes, with a filled `Proposer:` trailer, making these three edits. His paste checks that `git diff origin/main` of it is exactly these three edits before it runs `tools/jack push counsel/push-cap-l1 --opens L1 --review none`. `--review none` records that the push's own diff was not read (RUNBOOK): its three edits are checked byte for byte instead, and the read is the gate's, of this brief.

## Why

- **The pieces do not fit.** `main` has 8,698 of 9,100 counted lines (`judge.judge.counted_lines` at `a774cade`). His grant at seq 7615 keeps 82. FIX-20261207-proposal-check adds 9 and the evidence tool (`transcripts/FIX-20261208-evidence-runner.md`) 110. At L1a's estimate of 160, 41 lines are left.
- **The re-cut foresaw it** (line 66): "L1c's 512 lines do not fit in 320, and L1b's 144, with its tests and pin, may not". When a piece will not fit, "a proposal deletes counted code or his push states a new cap … one question for him". His ruling's question said the same ("A yes may still need one push of yours, for the cap"; ruling line 16).
- **No counted code can go.** Of the 8,328 counted lines of `.py` files on `main`, 5,059 are tests and 1,968 pins. None of it is dead to counsel's knowledge.
- **One push, not one per piece.** A measured push per piece is four questions for him over the coming days, against his wish to be asked as little as may be. The scripts' Python is measured now; the rest is estimated (below).

## The budget

| piece | body, Python, measured | tests and pins, counsel's estimate | total |
|---|---|---|---|
| L1b, the re-proposer | 144 (`repropose.py`) | 175 | 319 |
| L1c, the courier | 512 (`counsel-act.py` 186, `counsel-sign.py` 326) | 410 (370, and about 40 for the amendment's mend) | 922 |
| L1d, the session runner | 0 (its scripts are shell) | 160 | 160 |
| L1e, the diary | 46 (`due.py`, inline in `diary.yml`) | 150 | 196 |
| **sum** | | | **1,597** |

Measured: the three scripts' 144, 186 and 326 lines, and `due.py`'s 46, at the runner's `e0fef14f` (`wc -l`; ruling line 33 gives the 656, re-cut line 65 the 46). Estimated: every test and pin, and L1c's mend of about 40 lines, which the amendment (`transcripts/RECUT-C2-AMEND-20261208.md`, not yet granted) gives L1c, in the courier and the herald. L1b's, L1d's and L1e's estimates are their texts' (`transcripts/L1B-20261208-repropose.md`, `L1D-20261208-run.md`, `L1E-20261208-diary.md`, drafts). L1c's text is not yet written, and its estimate is the least sure. L1a is not in the table: it fits in what is free.

**The cap** is 9,100 + 1,597 − 41 = **10,656**, not rounded: 702 lines of it are measured, the rest estimated. It keeps his 82 of seq 7615.

## What binds the figure

- **It is pre-stated, with no slack.** Each piece's text sets a bound above its estimate (L1a 250 against 160; L1b 340 against 319; L1d 200 against 160; L1e 230 against 196). The judge bounds only the total. So a piece that runs past its estimate takes room from the pieces after it, and then from the 82 of seq 7615. A total past the cap is a finding against this brief, and a new push only at his word.
- **It is measured again at L1's exit.** The exit's text gives the counted lines then. If fewer than the cap allows are used, the exit's push gives them back, at his word.
- **The judge refuses any proposal over the cap** (SPEC §10 item 10). So the figure bounds the pieces in code, whatever any text says.

## The read gate

`--opens L1` requires, on `main`, this brief and one `transcripts/REVIEW-L1-*.md` that begins `VERDICT: ACCEPT`, has a `Reviewed tree:` at which this brief's bytes are `main`'s, and is brought by a proposal under a key whose principal is not counsel (RUNBOOK, `jack push`). An edit of this brief after its read makes the read stale. There is no `transcripts/windows/L1.json`, so one review is enough. Counsel files `review-brief.md` with `{WINDOW}` `L1`, a reader of another family than counsel's.

**What the reader should test:** the arithmetic and every measured figure; that the push changes only the three edits; that nothing here loosens a rule of the re-cut or the ruling; and whether the estimates are fair to what the texts ask.

## What it costs

- **His acts:** a yes to the figure, to the adviser, and one paste for the push; the push's entry is the only entry of his. The push verb runs the whole check on his machine (the unit tests, the pins and the count; RUNBOOK, `jack push`). On steel, runner #1719's unit tests and pins took about 61 minutes on `main`'s tree on 8 December; the verb runs them together. His machine's time is unmeasured. It is a sovereign entry, so it drops the resolutions entered since the last merge (`judge/status.py`), as every entry of his does. The paste waits for a quiet lane, as his grant pastes do.
- **The cap grows by 17%.** The hands were outside jack, and uncounted. Moved in, they are counted, which is the point of moving them: the herald's and the courier's keys run code that the judge now bounds.
