# FIX-20261207-proposal-check: the proposal verb runs no check of its own

Counsel's text, 7 December 2026, for the sovereign's read (CHARTER A2.10). The builder makes it under `transcripts/sessions/fix.md`, on branch `FIX-20261207-proposal-check`, and proposes it. It takes one line out of `tools/jack`, adds one test and changes two. It was written against `main` at `400e3edf`. Its citations of `herald.yml`, `repropose.yml`, `repropose.py` and `counsel-sign.py` are of the private runner, `renavondata/opencode-runner`, at `e0fef14f`, not of jack.

**Why.**
- **Every proposal's tree is run three times before it merges.**
  - `tools/jack proposal` runs `the_check` (`tools/jack` line 134) before it signs. That is the unit tests, the pins and the kernel count (`CHECK`, line 13).
  - GitHub's `tests` workflow then runs those three for the pull request, with the judge's self-check and a simulator sample (`.github/workflows/tests.yml`). It runs on a `pull_request` event with no `ref` given to `actions/checkout`, so it tests the merge GitHub makes of the pull request's head into `main`, not the head itself. While the head contains `main`, as the proposal verb requires when it signs, that merge's tree is the head's. The `judge` workflow judges the head itself (`.github/workflows/judge.yml` line 26).
  - It runs them again for the head that carries the herald's `merge` entry. `tools/jack merge` waits for `judge` and `tests` as GitHub reports them for each of the two heads and refuses if either fails (`v_merge`, `admitted`, `passed`).
  - After the merge `tests` runs once more, on `main`.
- **Only the first run holds a session's runner.** GitHub's jobs run on GitHub's machines (`runs-on: ubuntu-latest`). The verb's run is on steel, inside the session. The herald's job waits out the third run under a runner label of its own (`.github/workflows/herald.yml` line 19), and this fix does not change that.
- **What the first run has cost** (ADVISER.md entries 635, 636 and 652).
  - Stream 288's session signed its last forecast 22.6 minutes after it was filed, and its `proposal` entry 80.5 minutes after that.
  - Stream 285's job was cancelled at its 180-minute limit while the verb's suite still ran. In stream 286's the verb ran past a 30-minute call. Neither proposed.
  - A builder's session resolved forecast 8250 in time and could not publish it. Its proposal call ran out at 900 seconds, and by its retry `main` had moved. The forecast expired.

**What is given up.**
- **A tree that fails the check becomes a proposal.** Today the verb refuses it before any entry is signed. After this change the `proposal` entry is signed and the pull request opened. GitHub's `tests` then fail for it, and the herald does not merge it. Nothing here lets a failing tree reach `main`: the merge verb, the two workflows and GitHub's protection of `main` (RUNBOOK, `jack merge`) are untouched.
- **The tests no longer run on the session's own machine.** GitHub runs them on `ubuntu-latest` under Python 3.12 (`tests.yml`), which need not be the machine or the Python a session uses. A test that fails only on steel is no longer caught for the nine templates below, or for counsel's proposals, which the courier signs on steel. `fix.md`, `fix-reviewer.md` and `build.md` keep that check, since they run the tests on the finished tree. `pins.md` keeps it only in part: it runs the unit tests before the session writes its pins (`transcripts/sessions/pins.md` line 11), and only the pins after.
- **The session is not told.** It has ended before GitHub reports.
  - `fix.md`, `fix-reviewer.md` and `build.md` have the session run the unit tests and the pins itself on its finished tree before it proposes. `pins.md` has it run them before it writes, and reports its pins' results.
  - Nine other session templates call the verb and do not name the unit tests. The streams', the resolvers' and the re-proposer's are among them.
  - Counsel's proposals are signed by the courier, which runs no test of its own (`.github/scripts/counsel-sign.py` line 266).
- **A failing proposal of the builder's or the reviewer's is made again each time `main` moves, and no hand reports it.**
  - The herald skips a head whose checks are not green. When `main`'s log gains entries it closes the pull request as stale and has it made again (`.github/workflows/herald.yml` lines 41 to 45 and 78 to 87).
  - Today a tree that fails the check is not proposed. One that fails when it is made again stops there, and an issue is filed, carrying the refusal, for a model session to make it again (`.github/scripts/repropose.py` lines 133 to 137, `.github/workflows/repropose.yml` lines 51 to 55).
  - After this change both are proposed, and the re-proposer reports success. The round ends when the cause is mended or the pull request is closed by hand.
  - A failing proposal of counsel's is not made again (`.github/workflows/herald.yml` line 46).

**When it is built.** As soon as his grant of this text is on `main`'s log. It does not wait for L1a or for L1's exit, whether or not his grant of the re-cut (`transcripts/RECUT-C2-20261206.md`) has entered. This text says so in terms, so that it rests on no reading of the re-cut. The readings have differed. The re-cut's line 18 has nothing else of C2 built before L1's exit, and its line 62 leaves "the replay's cost", with two other faults of the lane, to a second text. The adviser first read line 62 as holding this fix back, and then did not (ADVISER.md entries 651 and 653). Counsel reads this fix as no layer of C2 and as none of those faults. His grant of this text settles it for this fix alone.

**The texts that speak of the check.**
- **RUNBOOK.md** says the proposal verb refuses unless the check passes, and names the push verb's check and the `spec_conflict` verb's want of one by pointing at the proposal's. The runbook is counsel's and `tools/jack` the builder's, so the text lands first (RUNBOOK, *Text before code*). The proposal that brings this text changes those three sentences, and each is true both before the fix merges and after.
- **Session templates and the courier's text** say that the verb runs the suite, or allow its call a long time for it. `transcripts/sessions/fix.md` lines 33 and 49 and `transcripts/runner/counsel-courier.md` line 27 are examples. After the fix those sentences are untrue, and the times are longer than the call needs. This proposal does not correct them, and does not list them all.

**The change.**
1. **In `tools/jack`, `v_proposal` loses the line** `    the_check(ROOT)` (line 134). Nothing else in the file changes. `the_check` stays, and `v_push` calls it as today: `test_push_refusals` holds that refusal, unchanged.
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

4. **`test_check_names_the_first_failure_in_its_order` reaches the check through `jack push`,** the one verb that still runs it. Its assertions do not change. Two edits, both inside that test:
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

**Size.** Counted as the judge counts them (item 10: `judge.judge.counted_lines` over `judge/scope.json`'s `counted` prefixes), `main` has 8,698 counted lines against a cap of 9,100, so 402 are free. His grant at seq 7615 holds at most 82 of them for the merge fix and three pins. This change adds 9: ten in `tests/test_jack.py`, less one in `tools/jack`. That leaves 311 for everything else, L1's pieces among it.

**Acceptance.** The code above is given line for line so that its readers have read it before it is built. The identifiers below are the test of the bytes.
- **(i) Before any change,** `git rev-parse origin/main:tools/jack` prints `80330592c055f8d93b199fb2d78edd91f49b7ea2`, and `git rev-parse origin/main:tests/test_jack.py` prints `0ea98cbb4e060d5d5c752e5a9505725c1223cdf1`. If either differs, stop and report: this text was written against other bytes.
- **(ii) At your head,** `git rev-parse HEAD:tools/jack` prints `e522e3583eedab1be9856494dea8dc5ea155b020`, and `git rev-parse HEAD:tests/test_jack.py` prints `c712d72fe2affdbf8a837d23a1b5fec96f87d595`. A change that does not give these two is not this change: do not propose it.
- **(iii) The unit tests** pass, with one test more than on `origin/main`: `test_proposal_runs_no_check`.
- **(iv) The pins** end with the same line as on `origin/main`.
- **(v) After the proposal is made, report** how long `tools/jack proposal` took, from its start to the pull request's number. This is a report, and it holds nothing back.

**Counsel's trial.** Counsel made this change on a copy of `main` at `400e3edf`, under Python 3.13, and ran the unit tests there: 319, all passing, 51 of them in `tests/test_jack.py`. With the line of point 1 put back, the new test fails. With the check run and its result ignored, it fails. With the push verb's call taken out, the test of point 4 and `test_push_refusals` fail. Counsel ran the pins on both trees in two clones of its own, each shallow. No pin's result differed between them: each run ended `KILLED 172, SURVIVED 0, STALE 0, TWIN FAILED 1, PENDING 0`, and the one failing twin, `replay_drift`, failed on both. Acceptance (iv) is the builder's to show on steel.
