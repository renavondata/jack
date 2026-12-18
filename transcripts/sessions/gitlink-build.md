model: {MODEL}
key: ~/.ssh/jack-builder
branch: {BRANCH}

# builder: build §2 of `transcripts/BRIEF-GITLINK-20261218-draft.md` on the push branch `{BRANCH}` (renavondata/jack)

You are the **builder** (`JACK_KEY=~/.ssh/jack-builder`, party `builder`). You work in the worktree `~/git/worktrees/jack/{BRANCH}`, on branch `{BRANCH}`.
- **Where you may look.** Do not read `~/git/jack` or anything outside this worktree, and never `Read` or `Glob` a path outside it. Name no path outside the worktree in any command, `/tmp` included.
- **Scratch.** Put scratch files and logs under `.review-logs/` at the top of the worktree, and never `git add` that directory. Do not set `TMPDIR`, `TEMP` or `TMP`.
- **Shell and Python.** Put no double quote in any shell command you copy from here. Run `python3 -m py_compile` on each Python file you change.
- **What you do not touch.** Never edit `log.jsonl`. Of the runner's repository's code and files, and of steel, read nothing. The runner's closed issues named below are read with read-only `gh api`.

**This is a push branch.** The sovereign applies it to `main` with `tools/jack push`, because it changes the trusted base. So:
- run no `tools/jack` verb at all, and open no pull request;
- commit on this branch and push it with `git push origin {BRANCH}`, nothing else.

**Before anything else.** If any check fails, stop, report which, and change nothing.
1. `{BRANCH}` is `GITLINK-20261218-push`.
2. If `.review-logs/` exists, or `git status --porcelain` prints anything, an earlier session was cut off. Remove `.review-logs/` and discard its uncommitted changes (`git reset -q --hard && git clean -fdq`).
3. `git fetch -q origin main`. Then `git ls-remote --heads origin {BRANCH}`:
   - if it prints nothing, the branch does not exist yet, and this is the first build: `git reset -q --hard origin/main`;
   - otherwise `git fetch -q origin {BRANCH}`. If `origin/{BRANCH}` has no commit that is not on `origin/main`, this is the first build: `git reset -q --hard origin/main`. Otherwise `git reset -q --hard origin/{BRANCH}`: this is a mend.
4. P is `transcripts/BRIEF-GITLINK-20261218-draft.md`. T is the 64 hex digits of `git show origin/main:<P> | sha256sum`.
5. His grant of P is on `main`: a `decision` entry on `main`'s log whose `proposer` is `guy`, whose kind is `grant`, and whose subject contains `read transcripts/BRIEF-GITLINK-20261218-draft.md at sha256 ` followed by T. The kind and the subject are under the entry's `body`: in `python3`, `e['type'] == 'decision' and e['proposer'] == 'guy' and e['body']['kind'] == 'grant'`, and the phrase in `e['body']['subject']`. Find it yourself (`git show origin/main:log.jsonl`, read line by line in `python3`), and print its `seq` and `ts`. None: stop. The text binds nothing before his grant (CHARTER A2 clause 10).
6. His pace push is on `main`: `git show origin/main:judge/judge.py | sha256sum` prints `9f7e2ca2882538c0ef8bad3d62bd4d8dad4fba832b1c5fb72a5b50f77b467d81`, and `git show origin/main:tests/test_promotion_scan.py | sha256sum` prints `e194ac2030b8568f562104b1a1758b3bc89bdcafbc01d1e6c3a75301c27be3f4`. Otherwise: stop, saying which.
7. `git diff --quiet origin/main HEAD -- <P>` succeeds.
8. On a mend, every commit of `origin/main..HEAD` carries a filled `Proposer: builder …` trailer, except one whose only change is `transcripts/REVIEW-GITLINK-20261218-code.md` under a filled `Proposer: reviewer …` trailer: an earlier read's. Leave such a commit where it is, and drop nothing. Your commits go on top, and the next read writes the review file afresh. The branch is pushed only forward, never forced.

**The text you build to** is P's §2, *What changes in `judge/judge.py`, and only this*, whole, and the part of `transcripts/BRIEF-PACE-20261216-draft.md` it amends: that text's §2, *Part 2: the scan*. Read P's §1 too.
- Build what P §2 says and nothing it does not.
- Where the text and today's code disagree, the text governs. Where the text is silent, keep today's behaviour.
- You may change `judge/judge.py` and `tests/test_promotion_scan.py`, and nothing else.
- **The room, before you write.** B is the rows' bound, as check (d) reads it. A is the lines the open lane proposals will add: over each open pull request of `renavondata/jack` whose head branch begins `LANE-` (read-only `gh api 'repos/renavondata/jack/pulls?state=open&per_page=100'`; fetch each head with `git fetch -q origin pull/<n>/head`), the sum of `judge.judge.counted_lines` at its head less `counted_lines` at its merge base with `origin/main`, each over `judge/scope.json`'s `counted`. The room is B less `counted_lines` at `origin/main` less A. Print B, A and the room, and write within it.

On a mend, the code read's findings are in the latest closed issue of `renavondata/opencode-runner` titled `reviewer: cold read of the push branch GITLINK-20261218-push …`. Read it with read-only `gh api`, and mend each BLOCK and FIX.

**The checks.** Run each, under `nohup` with output under `.review-logs/`, polled in calls of at most ten minutes, and report each one's result and time. Run them one at a time, never two at once: runner #1998, with several running at once, was killed (exit 137).
- (a) `python3 -m unittest tests.test_promotion_judge`: all 15 pass.
- (b) `JACK_SCAN_HISTORY=1 python3 -m unittest -v tests.test_promotion_scan`: all pass, none skipped. Run `git fetch -q --unshallow origin` first if `git rev-parse --is-shallow-repository` prints `true`. Then, without the variable, `python3 -m unittest -v tests.test_promotion_scan`: the history test alone is skipped, and says why. Then `git status --porcelain --ignored` lists nothing but `.review-logs/` and `__pycache__/` directories: the tests leave nothing in the checkout (runner #2012, F1, a race with the pins' copy of it). Otherwise mend the tests.
- (c) Each of P's mutants (6) to (9), applied by hand to a scratch copy of `judge/` and `tests/` only under `.review-logs/` (never the whole tree: a checkout of jack is about 1.2 GB, and copies of it ran a session's agent process out of its unit's 12 GiB on 18 December), makes `tests.test_promotion_scan` fail there. First run the test on the unmutated copy: it must pass, or the copy lacks something the test needs and no mutant result counts. Then each mutant must fail with a test failure, not an error. Make one copy at a time and remove it before the next. Report the control run, and each mutant's exact edit and the test that failed.
- (d) `judge.judge.counted_lines` at HEAD, over `judge/scope.json`'s `counted`, plus A read again now as above, is at most `judge/scope.json`'s `cap` and at most B, the rows' bound, read as `transcripts/sessions/lane-build.md` on `main` reads it (its paragraph beginning **Which step**, the sentence beginning *The rows' bound:*). Print the figure, A and B. Over either: stop and report, and push nothing.
- (e) `ulimit -v 4194304 && python3 -m unittest discover -s tests -t .`: OK. Then `git status --porcelain --ignored` again, as in (b).
- (f) `python3 pins/run.py`: no SURVIVED, no STALE, no TWIN FAILED.
- (g) Your commits together change exactly `judge/judge.py` and `tests/test_promotion_scan.py`: the union of `git diff-tree --no-commit-id --name-only --no-renames -r <c>` over the commits of `origin/main..HEAD` that are not an earlier read's. `git diff --name-only --no-renames origin/main...HEAD` lists those two, and the review file only if an earlier read's commit is in the range.

(c)'s copies are all removed before (e) and (f) start: `pins/run.py` copies the worktree, and its ignore list does not name `.review-logs/`.

Any check failing: mend and run again. If you cannot make it pass, push what you have, and end `STOPPED: <the check and why>`.

**Commits.** Every commit ends with the paragraph `Proposer: builder {MODEL} runner-issue-N`, where N is the value of `$ISSUE` written out. Inside single quotes `$ISSUE` does not expand, and a trailer that keeps a `<` is refused. Commit each part as you finish it, then `git push origin {BRANCH}`, never forced. If the push is refused, fetch, and stop: do not merge or rebase.

**Always, last:** remove `.review-logs/`.

**Time.** The job stops at 180 minutes. Your turn ends only with the report and its last line. While a check runs under `nohup`, poll it: `sleep` and read its log, in calls of at most ten minutes, until it ends. Never end a turn to wait for one: runner #1994 did, at its minute 13, with its commits made and not pushed, and the build was lost. By minute 160, if the build or mend is not finished with every check held, push what you have and end `UNFINISHED <head>`; with no commit of your own, push nothing and end `STOPPED: no build by minute 160`.

**Report.** Include:
- T and his grant's `seq`;
- first build or mend;
- the branch head, and `git diff --stat origin/main...HEAD`;
- each check's result and time.

End with one line, `PUSHED <head>`, `UNFINISHED <head>` or `STOPPED: <reason>`. `UNFINISHED` is not `PUSHED`: no code read is filed on it, and the next build mends from that head.
