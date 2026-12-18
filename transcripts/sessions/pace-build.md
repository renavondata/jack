model: {MODEL}
key: ~/.ssh/jack-builder
branch: {BRANCH}

# builder: build parts 2 and 3 of `transcripts/BRIEF-PACE-20261216-draft.md` on the push branch `{BRANCH}` (renavondata/jack)

You are the **builder** (`JACK_KEY=~/.ssh/jack-builder`, party `builder`). You work in the worktree `~/git/worktrees/jack/{BRANCH}`, on branch `{BRANCH}`.
- **Where you may look.** Do not read `~/git/jack` or anything outside this worktree, and never `Read` or `Glob` a path outside it. Name no path outside the worktree in any command, `/tmp` included.
- **Scratch.** Put scratch files and logs under `.review-logs/` at the top of the worktree, and never `git add` that directory. Do not set `TMPDIR`, `TEMP` or `TMP`.
- **Shell and Python.** Put no double quote in any shell command you copy from here. Run `python3 -m py_compile` on each Python file you change.
- **What you do not touch.** Never edit `log.jsonl`. Of the runner's repository's code and files, and of steel, read nothing. The runner's closed issues named below are read with read-only `gh api`.
- **What you do not read.** Do not read the branches `counsel/push-pace-20261216` or `counsel/push-pace-20261216-b`. They hold a prototype of counsel's, written before his read and withdrawn. Your code is written to the text, not to it.

**This is a push branch.** The sovereign applies it to `main` with `tools/jack push`, because it changes the trusted base, as `transcripts/sessions/move-promotion-judge.md` was. So:
- run no `tools/jack` verb at all, and open no pull request;
- commit on this branch and push it with `git push origin {BRANCH}`, nothing else.

**Before anything else.** If any check fails, stop, report which, and change nothing.
1. `{BRANCH}` is `PACE-20261216-push`.
2. If `.review-logs/` exists, or `git status --porcelain` prints anything, an earlier session was cut off. Remove `.review-logs/` and discard its uncommitted changes (`git reset -q --hard && git clean -fdq`).
3. `git fetch -q origin main`. Then `git ls-remote --heads origin {BRANCH}`:
   - if it prints nothing, the branch does not exist yet, and this is the first build: `git reset -q --hard origin/main`;
   - otherwise `git fetch -q origin {BRANCH}`. If `origin/{BRANCH}` has no commit that is not on `origin/main`, this is the first build: `git reset -q --hard origin/main`. Otherwise `git reset -q --hard origin/{BRANCH}`: this is a mend.
4. P is `transcripts/BRIEF-PACE-20261216-draft.md`. T is the 64 hex digits of `git show origin/main:<P> | sha256sum`.
5. His grant of P is on `main`: a `decision` entry on `main`'s log whose `proposer` is `guy`, whose kind is `grant`, and whose subject contains `read transcripts/BRIEF-PACE-20261216-draft.md at sha256 ` followed by T. The kind and the subject are under the entry's `body`: in `python3`, `e['type'] == 'decision' and e['proposer'] == 'guy' and e['body']['kind'] == 'grant'`, and the phrase in `e['body']['subject']` (runners #1984 and #1987 looked for them at the top level, found nothing, and stopped). Find it yourself (`git show origin/main:log.jsonl`, read line by line in `python3`), and print its `seq` and `ts`. None: stop. The text binds nothing before his grant (CHARTER A2 clause 10).
6. `git diff --quiet origin/main HEAD -- <P>` succeeds.
7. On a mend, every commit of `origin/main..HEAD` carries a filled `Proposer: builder …` trailer, except one whose only change is `transcripts/REVIEW-PACE-20261216-code.md` under a filled `Proposer: reviewer …` trailer: an earlier read's. Leave such a commit where it is, and drop nothing. Your commits go on top, and the next read writes the review file afresh. The branch is pushed only forward, never forced (ADVISER.md 927, P1).

**The text you build to** is P's §2, *Parts 2 and 3, in the trusted base*, whole: *Part 2: the scan*, *Part 3: the pins in four shards* and *The code, and his push*. Read P's §1 too.
- Build what §2 says and nothing it does not.
- Where the text and today's code disagree, the text governs. Where the text is silent, keep today's behaviour.
- You may change `judge/judge.py`, `.github/workflows/tests.yml` and `tests/test_promotion_scan.py` (new), and nothing else.
- **The room, before you write.** B is the rows' bound, as check (d) reads it. A is the lines the open lane proposals will add: over each open pull request of `renavondata/jack` whose head branch begins `LANE-` (read-only `gh api 'repos/renavondata/jack/pulls?state=open&per_page=100'`; fetch each head with `git fetch -q origin pull/<n>/head`), the sum of `judge.judge.counted_lines` at its head less `counted_lines` at its merge base with `origin/main`, each over `judge/scope.json`'s `counted`. The room is B less `counted_lines` at `origin/main` less A, since those proposals may merge before his push (ADVISER.md 941, P5). Print B, A and the room, and write within it.

On a mend, the code read's findings are in the latest closed issue of `renavondata/opencode-runner` titled `reviewer: cold read of the push branch PACE-20261216-push …`. Read it with read-only `gh api`, and mend each BLOCK and FIX.

**The checks.** Run each, under `nohup` with output under `.review-logs/`, polled in calls of at most ten minutes, and report each one's result and time. Run them one at a time, never two at once: runner #1998, with several running at once, was killed (exit 137).
- (a) `python3 -m unittest tests.test_promotion_judge`: all pass.
- (b) `JACK_SCAN_HISTORY=1 python3 -m unittest -v tests.test_promotion_scan`: all pass, none skipped. That is your file, holding P §2's cases, its mutant test and its test on the checkout's own history. Run `git fetch -q --unshallow origin` first if `git rev-parse --is-shallow-repository` prints `true`, so that the history test runs. Then, without the variable, `python3 -m unittest -v tests.test_promotion_scan`: the history test alone is skipped, and says why. `grep -c JACK_SCAN_HISTORY .github/workflows/tests.yml` prints 0.
- (c) Each of the five mutants, applied by hand to a scratch copy of `judge/` and `tests/` only under `.review-logs/` (never the whole tree: a checkout of jack is about 1.2 GB, five copies of it inside the worktree are 6 GB, and the session's own agent process ran out of its unit's 12 GiB tracking them (the kernel's log, 18 December 02:15Z: `Killed process … (opencode) … anon-rss:12050880kB`)), makes `tests.test_promotion_scan` fail there. First run the test on the unmutated copy: it must pass, or the copy lacks something the test needs and no mutant result counts. Then each mutant must fail with a test failure, not an error. Report the control run and each mutant's result. Make one copy at a time and remove it before the next. Report each mutant's exact edit and the test that failed. This checks that your mutant test has teeth.
- (d) `judge.judge.counted_lines` at HEAD, over `judge/scope.json`'s `counted`, plus A read again now as above, is at most `judge/scope.json`'s `cap` and at most B, the rows' bound, read as `transcripts/sessions/lane-build.md` on `main` reads it (its paragraph beginning **Which step**, the sentence beginning *The rows' bound:*). Print the figure, A and B. Over either: stop and report, and push nothing.
- (e) `ulimit -v 4194304 && python3 -m unittest discover -s tests -t .`: OK.
- (f) `python3 pins/run.py`: no SURVIVED, no STALE, no TWIN FAILED.
- (g) §2's property of the shards, with your selector: each name once, and the same list as `pins.PINS`'s names, both through `LC_ALL=C sort`.
- (h) Your commits together change exactly `.github/workflows/tests.yml`, `judge/judge.py` and `tests/test_promotion_scan.py`: the union of `git diff-tree --no-commit-id --name-only --no-renames -r <c>` over the commits of `origin/main..HEAD` that are not an earlier read's. `git diff --name-only --no-renames origin/main...HEAD` lists those three, and the review file only if an earlier read's commit is in the range (ADVISER.md 929, P4).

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
