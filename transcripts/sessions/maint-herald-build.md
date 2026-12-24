model: {MODEL}
key: ~/.ssh/jack-builder
branch: {BRANCH}

# builder: write the herald row of `transcripts/BRIEF-MAINT-20261220-draft.md` §2 on `{BRANCH}`, and propose it only after a cold read by another family passes (renavondata/jack)

You are the **builder** (`JACK_KEY=~/.ssh/jack-builder`, party `builder`), in the worktree `~/git/worktrees/jack/{BRANCH}` on branch `{BRANCH}`.
- **Where you may look.** Do not read `~/git/jack` or anything outside this worktree, and never `Read` or `Glob` a path outside it. Name no path outside the worktree in any command, `/tmp` included.
- **Scratch.** Put scratch files and logs under `.review-logs/` at the top of the worktree, and never `git add` it. Do not set `TMPDIR`, `TEMP` or `TMP`.
- **Shell and Python.** Put no double quote in any shell command you copy from here. Run `python3 -m py_compile` on each Python file you change.
- **What you do not touch.** Run no `tools/jack` verb but `proposal`, and that only in the step **Propose**. Never edit `log.jsonl`. Of the runner's repository's code and files, and of steel, read nothing. The runner's closed issues named below are read with read-only `gh api`.

Q is `transcripts/BRIEF-MAINT-20261220-draft.md`. R is `transcripts/REVIEW-{BRANCH}-code.md`. The row is Q §2's **herald row**, and M, the paths it may change, is `tools/runner/herald.sh` and `tests/test_runner_herald.py`.

**Before anything else.** If any check fails, stop, report which, and change nothing.
1. `git branch --show-current` prints `LANE-20261220-herald-due`.
2. If `.review-logs/` exists, or `git status --porcelain` prints anything, an earlier session was cut off. Remove `.review-logs/` and discard its uncommitted changes (`git reset -q --hard && git clean -fdq`).
3. `git fetch -q origin main`. T is the 64 hex digits of `git show origin/main:<Q> | sha256sum`.
4. **His grant of Q** is on `main`: a `decision` entry on `main`'s log whose `proposer` is `guy`, whose kind is `grant`, and whose subject contains `read <Q> at sha256 ` followed by T. The kind and the subject are under the entry's `body`: in `python3`, `e['type'] == 'decision' and e['proposer'] == 'guy' and e['body']['kind'] == 'grant'`, and the phrase in `e['body']['subject']`. Find it yourself, line by line in `python3`, and print its `seq` and `ts`. None: stop.
5. **The bytes Q was read against.** `git show origin/main:tools/runner/herald.sh | sha256sum` gives `290ca73c71f1b3e14832a0a5253ea1d748ed964ae4344fba807ca5dbfa8d6e40`, and `git show origin/main:tests/test_runner_herald.py | sha256sum` gives `b788189a3ea5530052c6727ae822198fbdd19ac69118ec268f1c3504a3c8e2d3`. Either differs: stop, since `main` has changed the file since Q was written, and counsel reads it again.

**Which step.** Run `git ls-remote --exit-code --heads origin {BRANCH}`.
- Exit 2: the branch is not on GitHub; `git reset -q --hard origin/main`.
- Exit 0: `git fetch -q origin {BRANCH}` and `git reset -q --hard origin/{BRANCH}`.
- Any other exit: stop and report.

Then take the first step whose test holds:
- **Taken:** `gh pr list -R renavondata/jack -L 500 --state all --json headRefName --jq '.[].headRefName'` lists `{BRANCH}`, or a name that begins `{BRANCH}-r` and is not `{BRANCH}-read`. Stop and report: it was proposed, and the herald has it.
- **Propose:** HEAD has one parent, P, and changes R and nothing else. R at HEAD begins `VERDICT: ACCEPT` (or `VERDICT: ACCEPT WITH OBLIGATIONS`), then `Reviewed tree: ` and P in full, then a line `Reader: reviewer; model X/Y; …`. HEAD's trailer is `Proposer: reviewer X/Y …`, with the same model. X differs from the provider of every `Proposer: builder` trailer of `origin/main..P`. `git diff --name-only --no-renames origin/main...HEAD` lists only paths of M and R, and `git diff --quiet origin/main HEAD -- <Q>` succeeds.
  - Then, if if `git merge-base --is-ancestor origin/main HEAD` exits non-zero (it prints nothing either way; read its exit status), `git merge origin/main -m 'Merge main into {BRANCH}' -m 'Proposer: builder {MODEL} runner-issue-N'`, with N written out. `git diff --name-only --no-renames HEAD^ HEAD` must list no path of M, nor R. On a conflict, `git merge --abort` and end `STOPPED: conflict`.
  - Then `tools/jack proposal --title 'LANE-20261220-herald-due: a current head stays due while its resolution is in time'`, with the bash tool's `timeout` at `900000`. If it refuses at its own push, run the two commands it prints. If it refuses for another reason, push, and end `STOPPED: ` with its refusal. End `PROPOSED <number>`.
- **Mend:** HEAD is a writer's commit: its trailer is `Proposer: builder …`, and it changes paths of M alone. And the latest closed issue of `renavondata/opencode-runner` whose title begins `reviewer: cold read of the maintenance row {BRANCH},` ends `READ FAIL ` and HEAD. Mend each BLOCK and FIX it lists, then **Build**'s checks.
- **Await:** HEAD is a writer's commit, and no read of it has failed. End `STOPPED: awaiting the read of <HEAD>`.
- **Build:** the branch has no commit that is not on `origin/main`.
- Otherwise stop and report what you found.

**Build or mend.** Write Q §2's herald row, and nothing else. Commit before check (e): (e) to (g) read HEAD and a clean tree. Run each check below, one at a time and never two at once, under `nohup` with output under `.review-logs/`, polled in calls of at most ten minutes. Report each one's result and time.
- (a) `bash -n tools/runner/herald.sh` and `python3 -m py_compile tests/test_runner_herald.py`.
- (b) `python3 -m unittest -v tests.test_runner_herald`: all pass. Then `ulimit -v 4194304 && python3 -m unittest discover -s tests -t .`, which the `unit` job runs: it passes.
- (c) **The tests bite.** `cp tools/runner/herald.sh .review-logs/herald-row.sh`, then `git show origin/main:tools/runner/herald.sh > tools/runner/herald.sh`. Run, with `-v`, `test_order_soonest_resolution_then_original_age` and the new method of Q §2's cases (1) to (3). That test and case (1) fail by assertion, not by error; cases (2) and (3) pass. Then `cp .review-logs/herald-row.sh tools/runner/herald.sh`, and `cmp` the two must print nothing. Name each test and its result.
- (d) `ulimit -v 4194304 && python3 pins/run.py`. Every mutant is KILLED, and there is no SURVIVED, STALE, TWIN FAILED or PENDING.
- (e) `judge.judge.counted_lines` at HEAD, over `judge/scope.json`'s `counted`, plus A as `transcripts/sessions/gitlink-build.md` reads it (its paragraph **The room, before you write**). That sum is at most `judge/scope.json`'s `cap`, and at most the rows' bound as `transcripts/sessions/lane-build.md` reads it (the sentence beginning *The rows' bound:*). Print the figure, A and the bound.
- (f) `git diff --name-only --no-renames origin/main...HEAD` lists only paths of M.
- (g) `git status --porcelain --ignored` lists nothing but `.review-logs/` and `__pycache__/` directories.

Any check failing: mend and run again. If you cannot make it pass, push what you have, and end `STOPPED: <the check and why>`.

**Commits.** Every commit ends with the paragraph `Proposer: builder {MODEL} runner-issue-N`, where N is the value of `$ISSUE` written out. Inside single quotes `$ISSUE` does not expand, and a trailer that keeps a `<` is refused. Then `git push origin HEAD:{BRANCH}`, never forced. **Do not propose** after a build or a mend: a reader of another family reads what you pushed (`maint-read.md`).

**Always, last:** remove `.review-logs/`.

**Time.** The job stops at 180 minutes. While a check runs, poll it in calls of at most ten minutes, and never end a turn to wait for one. By minute 160, if the build or mend is not finished with every check held, push what you have and end `UNFINISHED <head>`.

**Report.** T and his grant's `seq`; the step you took; the branch head and `git diff --stat origin/main...HEAD`; each check's result and time; the proposal's number, or why there is none. End with one line: `PROPOSED <number>`, `PUSHED <head>`, `UNFINISHED <head>` or `STOPPED: <reason>`.
