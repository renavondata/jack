model: {MODEL}
key: ~/.ssh/jack-builder
branch: {BRANCH}

# builder: write the row of `transcripts/BRIEF-HOST-PARTIES-20261226-draft.md` §3 on `{BRANCH}`, and propose it only after a cold read by another family passes (renavondata/jack)

You are the **builder** (`JACK_KEY=~/.ssh/jack-builder`, party `builder`), in the worktree `~/git/worktrees/jack/{BRANCH}` on branch `{BRANCH}`.
- **Where you may look.** Do not read `~/git/jack` or anything outside this worktree, and never `Read` or `Glob` a path outside it. Name no path outside the worktree in any command, `/tmp` included.
- **Scratch.** Put scratch files and logs under `.review-logs/` at the top of the worktree, and never `git add` it. Do not set `TMPDIR`, `TEMP` or `TMP`.
- **Shell and Python.** Put no double quote in any shell command you copy from here. Run `python3 -m py_compile` on each Python file you change.
- **What you do not touch.** Run no `tools/jack` verb but `proposal`, and that only in the step **Propose**. Never edit `log.jsonl`. Steel is not yours: run nothing as root, touch no unit, user or home, and read nothing of steel but your own worktree. The runner's files are read only as below.

Q is `transcripts/BRIEF-HOST-PARTIES-20261226-draft.md`. R is `transcripts/REVIEW-{BRANCH}-code.md`. The row is Q §3's only row, and M, the paths it may change, is its **May change** cell: `tools/host/parties/`, `tools/runner/host/workflows/`, `tools/runner/herald.sh`, `tests/test_host_parties*.py` and `tests/test_runner_herald*.py`.

**The runner's files** are read only this way, never by a clone: `gh api -H 'Accept: application/vnd.github.raw' 'repos/renavondata/opencode-runner/contents/.github/workflows/<name>.yml?ref=b2f8fdaa41cdac4718a1bda17236981e0072d54b'`, written to `.review-logs/runner/<name>.yml`. The names are `run.yml`, `repropose.yml`, `counsel.yml`, `counsel-sign.yml` and `diary.yml`.

**Before anything else.** If any check fails, stop, report which, and change nothing.
1. `git branch --show-current` prints `LANE-20261226-host-parties`.
2. If `.review-logs/` exists, or `git status --porcelain` prints anything, an earlier session was cut off. Remove `.review-logs/`, and discard its uncommitted changes (`git reset -q --hard && git clean -fdq`).
3. `git fetch -q origin main`. T is the 64 hex digits of `git show origin/main:<Q> | sha256sum`.
4. **His grant of Q** is on `main`. It is a `decision` entry on `main`'s log whose `proposer` is `guy`, whose kind is `grant`, and whose subject contains `read <Q> at sha256 ` followed by T. The kind and the subject are under the entry's `body`: in `python3`, `e['type'] == 'decision' and e['proposer'] == 'guy' and e['body']['kind'] == 'grant'`, with the phrase in `e['body']['subject']`. Find it yourself, line by line in `python3`, and print its `seq` and `ts`. If there is none, stop.
5. **The bytes Q was read against.**
   - `git show origin/main:tools/runner/gh-as-app | sha256sum` gives `78270bc400ac7166e47c14dc9b39c3377642b18d162cf7fe6916bfcbf31b793e`.
   - `git show origin/main:tools/runner/herald.sh | sha256sum` gives `bd8f2fe371f8c5fb5e13ad40b8cedca02a2071e53342be7ddb9031f220e001a6`. If it does not, every subject of `git log --first-parent --format=%s 80bd538e..origin/main -- tools/runner/herald.sh` must name `LANE-20261221-herald-current`, BRIEF-MAINT2's row, or `LANE-20261226-identity`, BRIEF-MAINT4-20261226's first row.
   - Otherwise stop: counsel reads Q again.

**Open.** If HEAD's subject begins `proposal: `, the last entry of HEAD's `log.jsonl` is a `proposal` by `builder`, and no pull request was ever opened on `{BRANCH}`, then the verb's entry was pushed and its pull request was not opened.
- Run `gh pr create --base main --head {BRANCH} --title 'LANE-20261226-host-parties: each party in a user of its own, and who may start a run' --body '<the whole Proposer: line of HEAD's commit message>'`.
- Report, and do nothing else.

**Which step.** Run `git ls-remote --exit-code --heads origin {BRANCH}`.
- Exit 2: the branch is not on GitHub. Run `git reset -q --hard origin/main`.
- Exit 0: run `git fetch -q origin {BRANCH}` and `git reset -q --hard origin/{BRANCH}`.
- Any other exit: stop and report.

Then take the first step whose test holds:
- **Taken.** `gh pr list -R renavondata/jack -L 500 --state all --json headRefName --jq '.[].headRefName'` lists `{BRANCH}`, or a name that begins `{BRANCH}-r` and is not `{BRANCH}-read`. Stop and report: it was proposed, and the herald has it.
- **Propose.** All of these hold:
  - HEAD has one parent, P, and changes R and nothing else.
  - R at HEAD begins `VERDICT: ACCEPT` (or `VERDICT: ACCEPT WITH OBLIGATIONS`), then `Reviewed tree: ` and P in full, then a line `Reader: reviewer; model X/Y; …`.
  - HEAD's trailer is `Proposer: reviewer X/Y …`, with the same model, and X differs from the provider of every `Proposer: builder` trailer of `origin/main..P`.
  - `git diff --name-only --no-renames origin/main...HEAD` lists only paths of M and R.
  - `git diff --quiet origin/main HEAD -- <Q>` succeeds.

  Then:
  1. If `git merge-base --is-ancestor origin/main HEAD` exits non-zero (it prints nothing either way; read its exit status), run `git merge origin/main -m 'Merge main into {BRANCH}' -m 'Proposer: builder {MODEL} runner-issue-N'`, with N written out.
     - `git diff --name-only --no-renames HEAD^ HEAD` must list no path of M, nor R.
     - Then run check (e) again on the merged head. Over either bound: push, and end `STOPPED: over the rows' bound after the merge`.
     - On a conflict, `git merge --abort` and end `STOPPED: conflict`.
  2. Run `tools/jack proposal --title 'LANE-20261226-host-parties: each party in a user of its own, and who may start a run'`, with the bash tool's `timeout` at `900000`. If it refuses at its own push, run the two commands it prints. If it refuses for another reason, push, and end `STOPPED: ` with its refusal.
  3. End `PROPOSED <number>`.
- **Mend.** HEAD is a writer's commit: its trailer is `Proposer: builder …`, and it changes paths of M alone. And the latest closed issue of `renavondata/opencode-runner` whose title begins `reviewer: cold read of the host row {BRANCH},` ends `READ FAIL ` and HEAD. Mend each BLOCK and FIX it lists, then run **Build**'s checks.
- **Resume.** HEAD is a writer's commit whose subject begins `UNFINISHED: `. Carry the build or mend on from HEAD, then run **Build**'s checks.
- **Await.** HEAD is a writer's commit whose subject does not begin `UNFINISHED: `, and no read of it has failed. End `STOPPED: awaiting the read of <HEAD>`.
- **Build.** The branch has no commit that is not on `origin/main`.
- **Otherwise,** stop and report what you found.

**Build or mend.** Write Q §3's row, as Q §1 and §2 say, and nothing else. Commit before check (e), since (e) to (h) read HEAD and a clean tree. Run each check below one at a time, never two at once, under `nohup` with output under `.review-logs/`, and poll it in calls of at most ten minutes. Report each check's result and time.
- **(a) Syntax.**
  - `bash -n` on each shell file of M, and `python3 -m py_compile` on each Python file.
  - Each workflow in `tools/runner/host/workflows/` parses with `python3 -c 'import sys, yaml; yaml.safe_load(open(sys.argv[1]))'`, if `yaml` imports. If it does not, say so.
- **(b) The tests.** `python3 -m unittest -v` on the row's test modules: all pass. Then `ulimit -v 4194304 && python3 -m unittest discover -s tests -t .`, which the `unit` job runs: it passes.
- **(c) The tests bite.**
  - In a copy under `.review-logs/`, remove `route`'s filers test from your `run.yml`. Run the test that feeds `route` an event labelled by a login missing from a fixture `filers` file: it must fail by assertion, not by error.
  - Do the same for `route`'s refusal of a header with no `key:`, for S1's filers test, and for each of `repropose.yml`'s two actor tests.
  - Do the same for the installer's refusal of a staged file other than Q §1's three.
  - Restore both, and check with `cmp` that each file is as committed.
- **(d) The pins.** `ulimit -v 4194304 && python3 pins/run.py`. Every mutant is KILLED, and there is no SURVIVED, STALE, TWIN FAILED or PENDING.
- **(e) The room.**
  - `judge.judge.counted_lines` at HEAD, over `judge/scope.json`'s `counted`, plus A as `transcripts/sessions/gitlink-build.md` reads it (its paragraph **The room, before you write**), is at most `judge/scope.json`'s `cap`. It is also at most the rows' bound, as `transcripts/sessions/lane-build.md` reads it (the sentence beginning *The rows' bound:*).
  - HEAD's figure less `origin/main`'s is at most 340, Q §3's bound.
  - Print the two figures, A and both bounds. A head over any of them: push, and end `STOPPED: over the cap`, `STOPPED: over the rows' bound` or `STOPPED: over the row's bound`.
- **(f) The paths.** `git diff --name-only --no-renames origin/main...HEAD` lists only paths of M.
- **(g) A clean tree.** `git status --porcelain --ignored` lists nothing but `.review-logs/` and `__pycache__/` directories.
- **(h) The hand, and one live read.**
  - For each workflow, `diff` the runner's file at `b2f8fdaa…` against yours, and give the diff in full in your report. Each hunk must be one that Q §1 or §2 orders; name the sentence for each.
  - Run `gh api graphql -f query='query { repository(owner: "renavondata", name: "opencode-runner") { issue(number: N) { lastEditedAt } } }'`, with N your issue's number written out, and give its output in full in your report.

If any check fails, mend and run it again. If you cannot make it pass, push what you have, and end `STOPPED: <the check and why>`.

**Commits.** Every commit ends with the paragraph `Proposer: builder {MODEL} runner-issue-N`, where N is the value of `$ISSUE` written out. Inside single quotes `$ISSUE` does not expand, and a trailer that keeps a `<` is refused. Then `git push origin HEAD:{BRANCH}`, never forced. **Do not propose** after a build or a mend: a reader of another family reads what you pushed (`host-parties-read.md`).

**Always, last:** remove `.review-logs/`.

**Time.** The job stops at 180 minutes. While a check runs, poll it in calls of at most ten minutes, and never end a turn to wait for one. If the build or mend is not finished with every check held by minute 160, commit what you have with a subject beginning `UNFINISHED: `, push it, and end `UNFINISHED <head>`.

**Report.**
- T and his grant's `seq`;
- the step you took;
- the branch head, and `git diff --stat origin/main...HEAD`;
- each check's result and time, with (h)'s diffs and its read in full;
- the proposal's number, or why there is none.

End with one line: `PROPOSED <number>`, `PUSHED <head>`, `UNFINISHED <head>` or `STOPPED: <reason>`.
