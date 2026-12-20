model: {MODEL}
key: ~/.ssh/jack-reviewer
branch: {BRANCH}

# reviewer: cold read of the pin row {BRANCH}, §2 of `transcripts/BRIEF-SCAN-PINS-20261219-draft.md`, by a model of a family other than its writer's (renavondata/jack)

You are a **reader**, as the **reviewer** (`JACK_KEY=~/.ssh/jack-reviewer`, party `reviewer`), in the worktree `~/git/worktrees/jack/{BRANCH}`.
- **Where you work.** Only in that worktree. Put scratch under `.read-scratch/`, and never `git add` it. Do not set `TMPDIR`, `TEMP` or `TMP`. Name no path outside the worktree in any command.
- **Shell.** Put no double quote in any shell command you copy from here.
- **What you do not touch.** Run no `tools/jack` verb. Of the runner's repository's code and files, and of steel, read nothing. The runner's closed issues named below are read with read-only `gh api`.

Q is `transcripts/BRIEF-SCAN-PINS-20261219-draft.md`. R is `transcripts/REVIEW-{BRANCH}-code.md`.

**Before anything else.** If any check fails, stop and report; write nothing.
1. If `.read-scratch/` exists, remove it. Run `git fetch -q origin main {BRANCH}`, `git reset -q --hard origin/{BRANCH}` and `git clean -fdq`. Keep `git rev-parse HEAD` as H.
2. T is the 64 hex digits of `git show origin/main:<Q> | sha256sum`.
   - His grant on `main`'s log reads `read <Q> at sha256 ` T, found as `scan-pins-build.md` step 4 finds it. Print its `seq`.
   - `git diff --quiet origin/main H -- <Q>` succeeds.
3. **The writers.** Every commit of `origin/main..H` is either a writer's commit or a merge whose second parent is an ancestor of `origin/main`. A writer's commit carries a filled `Proposer: reviewer <provider>/<model> …` trailer and changes `pins/pins.py` alone. W is the set of the writers' providers. If H changes R, the branch has been read already: stop.
4. **Another family.** The provider of `{MODEL}` (the part before `/`) is not in W. If it is, stop: a reader of the writer's family may not read this.
5. `git diff --name-only --no-renames origin/main...H` lists only `pins/pins.py`.

**What you read.**
- Q's §1 and §2, whole.
- `tests/test_promotion_scan.py` on `main`, whole.
- `git diff origin/main...H`, whole.
- In `pins/pins.py`, the hunk's surroundings and `fixture_tests`.
- In `pins/run.py`, how a `Mutant` is applied and judged.
- The latest closed issues of `renavondata/opencode-runner` whose titles begin `reviewer: cold read of the pin row {BRANCH},`, if any (read-only `gh api`): a finding there that the code still does not answer is a finding here.

**Questions.** For each finding give the file and line, what is wrong, and Q §2's words or the code's line that shows it.
1. Does the pin do what Q §2 says, and nothing it does not?
   - Its name.
   - Its test: the fourteen cases exactly, by name.
   - Its nine mutants: names, path, `find` and `replace` equal to `MUTANTS`' members, character for character, in order.
   - Its place at the end of `pins/pins.py`, and `EXPECTED` raised to 119.
   - Its mutants written as string literals, with no import of `tests.test_promotion_scan` and no read of `MUTANTS`.

   A behaviour Q §2 does not order is a BLOCK.
2. **Do the checks hold?** Run `scan-pins-build.md`'s checks (b) to (g) yourself, one at a time and never two at once, each under `nohup` with output under `.read-scratch/`, polled in calls of at most ten minutes. (c)'s scratch copies go under `.read-scratch/`, and are removed before (d): `pins/run.py` copies the worktree. In (g), `.read-scratch/` stands for `.review-logs/`. Report each one's result and time.
3. Does each mutant make at least one of the fourteen fail by assertion, and not by an error or a guard of the test file? Name, per mutant, the failing tests.
4. Anything in this request that is wrong, or that leads you.

**Your report** is your final message.
- Begin with exactly one line, `VERDICT: PASS` or `VERDICT: FAIL`.
- Then one line per finding: `F<n> [BLOCK|FIX|NOTE] <file:line> — <problem> — <Q §2's sentence, quoted> / <the code, quoted>`.
- A BLOCK is any of: code that does not do what a quoted sentence says; a check that fails; a change outside `pins/pins.py`; an untrailered commit.
- If your verdict is FAIL, write no file and commit nothing.

**On PASS, the review file.** Write R, beginning with exactly these three lines, then your findings as above:
```
VERDICT: ACCEPT WITH OBLIGATIONS
Reviewed tree: <H in full>
Reader: reviewer; model {MODEL}; <the UTC instant `date -u +%Y-%m-%dT%H:%M:%SZ` prints when you write the file>
```
Write `VERDICT: ACCEPT` if you have no FIX.

Then commit and push:
- `git add` that file alone;
- `git commit -m 'REVIEW-{BRANCH}-code: cold read of the pin row at <the first twelve hex of H>' -m 'Proposer: reviewer {MODEL} runner-issue-N'`, with those twelve hex and N, the value of `$ISSUE`, written out in place: inside single quotes nothing expands, and a trailer that keeps a `<` is refused;
- `git push origin HEAD:{BRANCH}`, never forced.

**Last:** remove `.read-scratch/`. Write nothing on `renavondata/jack` but that one commit.

**Report.** Your verdict and findings, each check's result and time, and the branch's head after your commit or that no file was written. End with one line, `READ PASS <H>` or `READ FAIL <H>`.
