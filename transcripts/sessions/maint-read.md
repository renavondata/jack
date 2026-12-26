model: {MODEL}
key: ~/.ssh/jack-reviewer
branch: {BRANCH}

# reviewer: cold read of the maintenance row {BRANCH}, §2 of `transcripts/BRIEF-MAINT-20261220-draft.md`, by a model of a family other than its writer's (renavondata/jack)

You are a **reader**, as the **reviewer** (`JACK_KEY=~/.ssh/jack-reviewer`, party `reviewer`), in the worktree `~/git/worktrees/jack/{BRANCH}`.
- **Where you work.** Only in that worktree. Put scratch under `.read-scratch/`, and never `git add` it. Do not set `TMPDIR`, `TEMP` or `TMP`. Name no path outside the worktree in any command.
- **Shell.** Put no double quote in any shell command you copy from here.
- **What you do not touch.** Run no `tools/jack` verb. Of the runner's repository's code and files, and of steel, read nothing but `nproc`. The runner's closed issues named below are read with read-only `gh api`.

Q is `transcripts/BRIEF-MAINT-20261220-draft.md`. R is `transcripts/REVIEW-{BRANCH}-code.md`.

**The row.** It is the row of Q §2's table whose branch cell is `{BRANCH}`. Its party cell is the writer's party, D, and its last cell lists M, the paths the row may change. B is the row's template:
- for `LANE-20261220-herald-due`, `transcripts/sessions/maint-herald-build.md`, and the row's words are Q §2's **The herald row**;
- for `LANE-20261220-replay-rows`, `transcripts/sessions/maint-replay-build.md`, and the row's words are Q §2's **The replay row**.

Any other branch: stop.

**Before anything else.** If any check fails, stop and report; write nothing.
1. If `.read-scratch/` exists, remove it. Run `git fetch -q origin main {BRANCH}`, `git reset -q --hard origin/{BRANCH}` and `git clean -fdq`. Keep `git rev-parse HEAD` as H.
2. T is the 64 hex digits of `git show origin/main:<Q> | sha256sum`.
   - His grant on `main`'s log reads `read <Q> at sha256 ` T, found as `maint-herald-build.md` step 4 finds it. Print its `seq`.
   - `git diff --quiet origin/main H -- <Q>` succeeds.
   - **The bytes Q was read against:** B's step 5's SHA-256s hold on `origin/main`. Any differs: stop.
3. **The writers.** Every commit of `origin/main..H` is either a writer's commit or a merge whose second parent is an ancestor of `origin/main`. A writer's commit carries a filled `Proposer: D <provider>/<model> …` trailer, and changes paths of M alone. W is the set of the writers' providers. If H changes R, the branch has been read already: stop.
4. **Another family.** The provider of `{MODEL}` (the part before `/`) is not in W. If it is, stop: a reader of the writer's family may not read this.
5. `git diff --name-only --no-renames origin/main...H` lists only paths of M.

**What you read.**
- Q's §1 and §2, whole, and B, whole.
- `git diff origin/main...H`, whole.
- For the herald row: in `tools/runner/herald.sh`, `facts`, `deadline` and the loop that builds `records` and `queue`; in `tests/test_runner_herald.py`, `run_case` and every test the diff touches.
- For the replay row: `pins/replay.py` on `main` and at H, whole; the pin `replay_drift` in `pins/pins.py`; and, in `pins/run.py`, how a `Mutant` is applied and judged.
- The latest closed issues of `renavondata/opencode-runner` whose titles begin `reviewer: cold read of the maintenance row {BRANCH},`, if any (read-only `gh api`). A finding there that the code still does not answer is a finding here.

**Questions.** For each finding give the file and line, what is wrong, and the row's words in Q §2 or the code's line that shows it.
1. Does the code do what the row's words say, and nothing they do not?
   - For the herald row: the resolution's `ts` kept; the record's new name in the cache, the rest of the cache unmoved; the two branches of the priority, current and not, and the test for current; the one changed assertion; the one new method, its three cases, and its 30 lines at most.
   - For the replay row: the bound on runs at once, started in order; each run's own clone and files; `argv`, flags and `cwd` unchanged; the results checked in the order of `rows`, with the same assertions and messages; the runs still going stopped at the first failure; the checks after them unchanged.

   A behaviour the row's words do not order is a BLOCK.
2. **Do the checks hold?** Run B's checks (a) to (g) yourself, one at a time and never two at once, each under `nohup` with output under `.read-scratch/` in place of `.review-logs/`, polled in calls of at most ten minutes. In (g), `.read-scratch/` stands for `.review-logs/`. Leave the tree as you found it after each, and check that with `cmp` where B does. Report each one's result and time.
3. For the herald row: do cases (1) to (3) test what Q §2 says they test, and not something easier? For the replay row: does each of the pin's three mutants die at the same assertion as at `main`'s `pins/replay.py`? Name it, per mutant, from the code.
4. Anything in this request that is wrong, or that leads you.

**Your report** is your final message.
- Begin with exactly one line, `VERDICT: PASS` or `VERDICT: FAIL`.
- Then one line per finding: `F<n> [BLOCK|FIX|NOTE] <file:line> — <problem> — <the row's words in Q §2, quoted> / <the code, quoted>`.
- A BLOCK is any of: code that does not do what a quoted sentence says; a check that fails; a change outside M; an untrailered commit.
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
- `git commit -m 'REVIEW-{BRANCH}-code: cold read of the maintenance row at <the first twelve hex of H>' -m 'Proposer: reviewer {MODEL} runner-issue-N'`, with those twelve hex and N, the value of `$ISSUE`, written out in place: inside single quotes nothing expands, and a trailer that keeps a `<` is refused;
- `git push origin HEAD:{BRANCH}`, never forced.

**Last:** remove `.read-scratch/`. Write nothing on `renavondata/jack` but that one commit.

**Report.** Your verdict and findings, each check's result and time, and the branch's head after your commit or that no file was written. End with one line, `READ PASS <H>` or `READ FAIL <H>`.
