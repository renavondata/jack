# FIX-20261207-proposal-check: the proposal verb runs no check of its own

Counsel's text, 7 December 2026, for the sovereign's read (CHARTER A2.10). The builder makes it under `transcripts/sessions/fix.md`, on branch `FIX-20261207-proposal-check`, and proposes it. It takes one line out of `tools/jack`, adds one test and changes two. It was written against `main` at `400e3edf`.

**Why.**
- **Every proposal is checked three times, with the same commands.**
  - `tools/jack proposal` runs `the_check` (`tools/jack` line 134) before it signs. That is the unit tests, the pins and the kernel count (`CHECK`, line 13).
  - GitHub's `tests` workflow then runs those three on the pull request's head, with the judge's self-check and a simulator sample (`.github/workflows/tests.yml`).
  - It runs them again on the head that carries the herald's `merge` entry. `tools/jack merge` waits for `judge` and `tests` on each of the two heads and refuses if either fails (`v_merge`, `admitted`, `passed`).
- **Only the first run holds the lane.** GitHub's jobs run on GitHub's machines (`runs-on: ubuntu-latest`). The verb's run is on steel, inside the session, and the session holds its runner until it ends.
- **What the first run has cost** (ADVISER.md entries 635, 636 and 652).
  - Stream 288's session signed its last forecast 22.6 minutes after it was filed, and its `proposal` entry 80.5 minutes after that.
  - Stream 285's job was cancelled at its 180-minute limit while the verb's suite still ran. In stream 286's the verb ran past a 30-minute call. Neither proposed.
  - A builder's session resolved forecast 8250 in time and could not publish it. Its proposal call ran out at 900 seconds, and by its retry `main` had moved. The forecast expired.

**What is given up.**
- **A tree that fails the check becomes a proposal.** Today the verb refuses it before any entry is signed. After this change the `proposal` entry is signed and the pull request opened. GitHub's `tests` then fail on its head, and the herald does not merge it. Nothing here lets a failing tree reach `main`: the merge verb, the two workflows and GitHub's protection of `main` (RUNBOOK, `jack merge`) are untouched.
- **The session is not told.** It has ended before GitHub reports. A builder's session under `fix.md` or `build.md` runs the unit tests and the pins itself before it proposes. A session under `stream-forecast.md`, `due-resolve.md` or `repropose.md` runs neither.
- **A failing proposal of the builder's or the reviewer's is made again each time `main` moves, and fails again while its cause lasts.** The herald skips a head whose checks are not green. When `main` gains entries it closes the pull request as stale and has it made again (`herald.yml` lines 78 to 87, on the runner at `e0fef14f`), and the re-proposer runs no test of its own (`repropose.py` line 133). Today the verb refuses a tree that fails its check, so for such a tree the round is new. It ends when the cause is mended or the pull request is closed by hand.

**When it is built.** As soon as his grant of this text is on `main`'s log. This fix is no layer of C2 and none of L1's pieces. `transcripts/RECUT-C2-20261206.md` orders C2's layers (its §3), and its line 62 leaves three of the lane's faults to a second text: stale proposals made again, counsel's never, and the replay's cost. The verb's check is not one of the three. So that no reading of the re-cut is needed, this text says it in terms: the fix does not wait for L1a or for L1's exit, whether or not his grant of the re-cut has entered.

**The runbook.** RUNBOOK.md says the proposal verb refuses unless the check passes, and names the push verb's check by pointing at the proposal's. The runbook is counsel's and `tools/jack` the builder's, so the text lands first (RUNBOOK, *Text before code*). The proposal that brings this text changes those two sentences. Until the fix merges the verb still runs the check, and the changed sentence says so.

**The change.**
1. **In `tools/jack`, `v_proposal` loses its second line,** `    the_check(ROOT)`. Nothing else in the file changes. `the_check` stays, and `v_push` calls it as today: `test_push_refusals` holds that refusal, unchanged.
2. **In `tests/test_jack.py`, `test_proposal_refusals` loses its last two lines:**

```
        self.commit("pins/FAIL", "")
        self.refused(self.jack("proposal", key=self.w.ann), "the check fails: pins/run.py")
```

3. **One test is added,** directly after `test_proposal_refusals`, with one blank line before it and one after. Each of its three stand-ins records that it ran, and fails. The proposal is made all the same, and no stand-in ran.

```
    def test_proposal_runs_no_check(self):  # FIX-20261207-proposal-check: GitHub's tests decide, and the merge verb waits for them
        self.env["CHECK_RECORDS"] = records = os.path.join(self.tmp.name, "records")
        os.mkdir(records)
        for path in ("tests/test_ok.py", "pins/run.py", "tools/count_kernel.py"):  # each records that it ran, and fails
            write(os.path.join(self.repo, path), "import os, sys, tempfile\ntempfile.mkstemp(dir=os.environ['CHECK_RECORDS'])\nsys.exit(1)\n")
        head = self.branch()
        self.admitted(self.jack("proposal", key=self.w.ann))
        e = self.entries()[-1]
        self.assertEqual((os.listdir(records), e["type"], e["body"]["commit"], self.remote("work")), ([], "proposal", head, self.git("rev-parse", "HEAD")))
```

4. **`test_check_names_the_first_failure_in_its_order` reaches the check through `jack push`,** the one verb that still runs it. Its assertions do not change. Two edits:
   - the line `        self.branch()` becomes `        self.branch(rel="SPEC.md", text="x\n")`, so that the branch has something to push;
   - the line `                r = self.jack("proposal", key=self.w.ann)` becomes these three:

```
                self.git("checkout", "-q", "main")
                r = self.jack("push", "work", "--review", "none")
                self.git("checkout", "-q", "work")
```

5. **Nothing else.** No other verb, function, test or assertion changes.

**Paths.**
- **May change:** `tools/jack` (point 1 only), `tests/test_jack.py` (points 2 to 4 only).
- **May not change:** any other file.

**Size.** `main` has 8,698 counted lines against a cap of 9,100. This change adds 9: ten in `tests/test_jack.py`, less one in `tools/jack`.

**Acceptance.** The code above is given line for line so that its readers have read it before it is built. The identifiers below are the test of the bytes.
- **(i) Before any change,** `git rev-parse origin/main:tools/jack` prints `80330592c055f8d93b199fb2d78edd91f49b7ea2`, and `git rev-parse origin/main:tests/test_jack.py` prints `0ea98cbb4e060d5d5c752e5a9505725c1223cdf1`. If either differs, stop and report: this text was written against other bytes.
- **(ii) At your head,** `git rev-parse HEAD:tools/jack` prints `e522e3583eedab1be9856494dea8dc5ea155b020`, and `git rev-parse HEAD:tests/test_jack.py` prints `c712d72fe2affdbf8a837d23a1b5fec96f87d595`. A change that does not give these two is not this change: do not propose it.
- **(iii) The unit tests** pass, with one test more than on `origin/main`: `test_proposal_runs_no_check`.
- **(iv) The pins** end with the same line as on `origin/main`.
- **(v) After the proposal is made, report** how long `tools/jack proposal` took, from its start to the pull request's number. This is a report, and it holds nothing back.

**Counsel's trial.** Counsel made this change on a copy of `main` at `400e3edf` and ran `python3 -m unittest tests.test_jack` there: 51 tests, all passing. With the line of point 1 put back, the new test fails. With the check run and its result ignored, it fails. With the push verb's call taken out, the test of point 4 and `test_push_refusals` fail. Counsel did not run the whole suite or the pins: the builder does, and GitHub does twice.
