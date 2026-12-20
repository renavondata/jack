model: {MODEL}
key: ~/.ssh/jack-reviewer
branch: {BRANCH}

# reviewer: write the replay row of `transcripts/BRIEF-MAINT-20261220-draft.md` §2 on `{BRANCH}`, and propose it only after a cold read by another family passes (renavondata/jack)

You are the **reviewer** (`JACK_KEY=~/.ssh/jack-reviewer`, party `reviewer`), in the worktree `~/git/worktrees/jack/{BRANCH}` on branch `{BRANCH}`.
- **Where you may look.** Do not read `~/git/jack` or anything outside this worktree, and never `Read` or `Glob` a path outside it. Name no path outside the worktree in any command, `/tmp` included.
- **Scratch.** Put scratch files and logs under `.review-logs/` at the top of the worktree, and never `git add` it. Do not set `TMPDIR`, `TEMP` or `TMP`.
- **Shell and Python.** Put no double quote in any shell command you copy from here. Run `python3 -m py_compile` on each Python file you change.
- **What you do not touch.** Run no `tools/jack` verb but `proposal`, and that only in the step **Propose**. Never edit `log.jsonl`. Of the runner's repository's code and files, and of steel, read nothing but `nproc`. The runner's closed issues named below are read with read-only `gh api`.

Q is `transcripts/BRIEF-MAINT-20261220-draft.md`. R is `transcripts/REVIEW-{BRANCH}-code.md`. The row is Q §2's **replay row**, and M, the paths it may change, is `pins/replay.py`.

**Before anything else.** If any check fails, stop, report which, and change nothing.
1. `git branch --show-current` prints `LANE-20261220-replay-rows`.
2. If `.review-logs/` exists, or `git status --porcelain` prints anything, an earlier session was cut off. Remove `.review-logs/` and discard its uncommitted changes (`git reset -q --hard && git clean -fdq`).
3. `git fetch -q origin main`. T is the 64 hex digits of `git show origin/main:<Q> | sha256sum`.
4. **His grant of Q** is on `main`, found as `transcripts/sessions/maint-herald-build.md` step 4 finds it. Print its `seq` and `ts`. None: stop.
5. **The bytes Q was read against.** `git show origin/main:pins/replay.py | sha256sum` gives `10487346e67a4e2c72bf9a89d3c702b4405553e308d8fba561589d194fa99d2a`. It differs: stop, since `main` has changed the file since Q was written, and counsel reads it again.

**Which step.** As `maint-herald-build.md`'s **Which step**, word for word, with these changes:
- In **Propose**, X differs from the provider of every `Proposer: reviewer` trailer of `origin/main..P`, P being the writer's head.
- M is `pins/replay.py` alone.
- The title is `LANE-20261220-replay-rows: replay_drift runs its five rows at once`.
- The merge's trailer is `Proposer: reviewer {MODEL} runner-issue-N`.
- In **Mend**, the writer's trailer is `Proposer: reviewer …`.

**Build or mend.** Write Q §2's replay row, and nothing else. Commit before check (e): (e) to (g) read HEAD and a clean tree. Run each check below, one at a time and never two at once, under `nohup` with output under `.review-logs/`, polled in calls of at most ten minutes. Report each one's result and time.
- (a) `python3 -m py_compile pins/replay.py`. Then `ulimit -v 4194304 && python3 -m unittest discover -s tests -t .`, which the `unit` job runs: it passes.
- (b) **The time before.** `cp pins/replay.py .review-logs/replay-row.py`, then `git show origin/main:pins/replay.py > pins/replay.py`. Print `nproc`. Then `ulimit -v 4194304 && time python3 pins/run.py --only replay_drift`: its three mutants KILLED, and its twin passing. Then `cp .review-logs/replay-row.py pins/replay.py`, and `cmp` the two must print nothing.
- (c) **The time after.** The same run at the row's bytes: the three KILLED, and the twin passing. Print both times and `nproc`. The time after must be less than the time before. If it is not, push what you have and end `STOPPED: no time saved`: the row goes back to counsel.
- (d) No `Mutant` of any pin in `pins.PINS` has `pins/replay.py` as its path. Check this in `python3`, over each pin's mutants.
- (e) `judge.judge.counted_lines` at HEAD, plus A, within the `cap` and the rows' bound, as `maint-herald-build.md`'s check (e) gives it. Print the figure, A and the bound.
- (f) `git diff --name-only --no-renames origin/main...HEAD` lists only `pins/replay.py`.
- (g) `git status --porcelain --ignored` lists nothing but `.review-logs/` and `__pycache__/` directories.

Any check failing: mend and run again. If you cannot make it pass, push what you have, and end `STOPPED: <the check and why>`.

**Commits.** Every commit ends with the paragraph `Proposer: reviewer {MODEL} runner-issue-N`, where N is the value of `$ISSUE` written out. Inside single quotes `$ISSUE` does not expand, and a trailer that keeps a `<` is refused. Then `git push origin HEAD:{BRANCH}`, never forced. **Do not propose** after a build or a mend: a reader of another family reads what you pushed (`maint-read.md`).

**Always, last:** remove `.review-logs/`.

**Time.** The job stops at 180 minutes. While a check runs, poll it in calls of at most ten minutes, and never end a turn to wait for one. By minute 160, if the build or mend is not finished with every check held, push what you have and end `UNFINISHED <head>`.

**Report.** T and his grant's `seq`; the step you took; the branch head and `git diff --stat origin/main...HEAD`; each check's result and time; the proposal's number, or why there is none. End with one line: `PROPOSED <number>`, `PUSHED <head>`, `UNFINISHED <head>` or `STOPPED: <reason>`.
