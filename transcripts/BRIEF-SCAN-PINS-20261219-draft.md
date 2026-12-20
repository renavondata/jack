<!-- Counsel's text, 19 December 2026, mended on 20 December for its outside read (runner #2060). It binds nothing until his `decision grant` names its SHA-256 (A2.10). Read against `main` once his push of the gitlink text is on it: `judge/judge.py` sha256 `6ed14f994fbeda2d15bc7bfc078370b65384d5f4477be0fc6a2491e7b8b63b2b` and `tests/test_promotion_scan.py` sha256 `07f5bfd1f02e1a03fb665d498c504a661591d0ef43d840930d7586e2bf80b642`, the bytes of `GITLINK-20261218-push` at `4a704b5988a8ef540f19d455741ecbea7d29a6b8`. -->

# The scan's nine mutants as a pin

## 1. Why

`transcripts/BRIEF-PACE-20261216-draft.md` (P) §3: "The five mutants as pins in `pins/pins.py`, killed by `tests/test_promotion_scan.py`, are a reviewer's row: counsel puts them in the next text that has one, by 23 December." This is that text.

- `transcripts/BRIEF-GITLINK-20261218-draft.md` §2 adds four mutants, (6) to (9). Its outside read (`transcripts/REVIEW-GITLINK-20261218-20261218T2054-google.md`, F3) asks that this row carry all nine.
- Today the nine are checked only by `test_nine_mutants`, inside the test file whose cases kill them. A later edit of that file could weaken both at once, unseen. As a pin, `pins/run.py` applies each mutant to a disposable copy of the tree and must report it KILLED, and the pins job fails on a SURVIVED, STALE or TWIN FAILED (`pins/run.py`'s `exit_code`).
- P §3 named `lane-build.md` and `lane-read.md` for this row. They cannot build it: `lane-build.md`'s step 5 asks every path of **May change** to lie under `parties.builder`, and `pins/` lies under `parties.reviewer` alone (`judge/scope.json`). So this text brings its own two templates, and changes nothing else of P.

## 2. The row

| item | branch | May change |
|---|---|---|
| The pin `promotion_scan` in `pins/pins.py`, as below | `LANE-20261219-scan-pins` | `pins/pins.py` |

**The pin**, appended at the end of `pins/pins.py` as `PINS += [Pin("promotion_scan", …)]`, with `EXPECTED` (line 689) raised from 118 to 119, since `tests/test_pins.py` asserts that count (runner #2060, F1):
- **Its test** runs, through `pins/pins.py`'s `fixture_tests`, fourteen cases of `tests.test_promotion_scan.PromotionScan`. These are `root`, `moved_removed_readded`, `two_promotions`, `two_parents`, `merge_adds_line`, `tree`, `symbolic_link`, `carriage_return`, `nul`, `gitlink_blob`, `gitlink_submodule_config`, `gitlink_ignored`, `gitlink_tag` and `log_output_encoding`: every `test_` method but `test_nine_mutants` and `test_checkout_history`.
  - Not `test_nine_mutants`: under any of these mutants its own target count fails, so it would kill each one whatever the cases do (runner #2029, F3 (3)).
  - Not the history test: it is opt-in, and reads the checkout's history.
- **Its mutants** are the nine members of `MUTANTS` in `tests/test_promotion_scan.py` on `main`, in that order. Each is a `Mutant` whose name is the member's first element, whose path is `judge/judge.py`, and whose `find` and `replace` are its second and third, character for character. Each `find` occurs exactly once in `judge/judge.py` on `main` (counted by counsel at `4a704b59`).
  - They are written in `pins/pins.py` as string literals. `pins/pins.py` neither imports `tests.test_promotion_scan` nor reads `MUTANTS` from it, so a later edit of that file cannot change the pin's mutants (runner #2060, F3).
- Nothing else in `pins/pins.py` changes but `EXPECTED`, and no other file.

**Acceptance: the writer runs each check and reports it, and the reader runs them again.**
- `python3 -m unittest -v` of the fourteen cases: all pass. And `python3 -m unittest discover -s tests -t .`, which the `unit` job runs: it passes, `tests.test_pins` with the count at 119 among them.
- **By hand, each mutant fails a case.** Each of the nine is applied to a scratch copy of `judge/` and `tests/` only. With the control run first passing, each makes at least one of the fourteen fail by assertion, not by error, and the report names the failing tests from the `-v` output. So each pin mutant dies by a case, and not by a guard of the test file.
- `ulimit -v 4194304 && python3 pins/run.py`: every mutant KILLED, the nine of `promotion_scan` among them, and no SURVIVED, STALE, TWIN FAILED or PENDING.
- **Size.** `judge.judge.counted_lines` at the head, plus what the open `LANE-` proposals add, is within `judge/scope.json`'s `cap` and the rows' bound, as `lane-build.md` reads them. At the gitlink push's bytes `main` counts 10,286, which leaves 82 under the bound (10,368). Counsel's estimate (OPINION): the pin takes about fifteen.
- `git diff --name-only --no-renames origin/main...HEAD` lists `pins/pins.py`, and the read's review file once it is on the branch.

## 3. Who writes, who reads

- **The writer.** A reviewer writes it by `transcripts/sessions/scan-pins-build.md`, after his grant of this text is on `main`, and pushes the branch without proposing. The pins are a reviewer's work, not the code's author's: a reviewer's key may propose only under `pins/` and `spec/vectors/`, and a builder's key may not touch them (`CHARTER.md`, Amendment A2, item 9). The scan's code came from a builder.
- **The reader.** A reviewer of a family other than the writer's reads it cold, by `transcripts/sessions/scan-pins-read.md`. On PASS it adds one commit holding only `transcripts/REVIEW-LANE-20261219-scan-pins-code.md`, which begins `VERDICT: ACCEPT` (or `… WITH OBLIGATIONS`), then `Reviewed tree: <the writer's head, in full>`, then `Reader: reviewer; model <model>; <time>`. On FAIL it writes nothing, and the writer is filed again to mend.
- **The proposal.** Counsel files `scan-pins-build.md` once more. On the accepting read at the branch's head, it proposes the branch with `tools/jack proposal`, the review file riding with the pin.

## 4. The order

1. This text lands, with `transcripts/sessions/scan-pins-build.md` and `transcripts/sessions/scan-pins-read.md`.
2. A model of another family than counsel's reads it cold (`review-brief.md`, window `SCAN-PINS-20261219`). A FAIL comes back to counsel.
3. On an accepting read, his grant paste enters his grant of this text, and nothing more.
4. Counsel files `scan-pins-build.md` (writer `google/gemini-4-carbon`), then `scan-pins-read.md` (reader `openai/gpt-6.1-sol`), then `scan-pins-build.md` again to propose. The herald merges the proposal like any other.

Not in this text: the template wording of runners #1988, #2012 (F4) and #2029 (F3), and the cases of runner #2029's F1 and F2. Each goes in a later text.
