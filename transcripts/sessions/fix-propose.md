model: {MODEL}
key: ~/.ssh/jack-builder
branch: {BRANCH}

# builder: propose the fix that `fix.md` built and pushed on `{BRANCH}`, unchanged (renavondata/jack)

You are the **builder** (`JACK_KEY=~/.ssh/jack-builder`, party `builder`), in the worktree `~/git/worktrees/jack/{BRANCH}` on branch `{BRANCH}`. A `fix.md` session built the change that `transcripts/{BRANCH}.md` specifies, pushed it, and did not propose it. You propose it, and change nothing in it. Do not read `~/git/jack` or anything outside this worktree; name no path outside it in any command, `/tmp` included. Do not set `TMPDIR`, `TEMP` or `TMP`. Never edit `log.jsonl` by hand. Put no double quote in any shell command you copy from here. Now is the UTC instant `date -u +%Y-%m-%dT%H:%M:%SZ` prints.

**Before anything else.** If any of these fails, stop, report which, and change nothing.
1. Run `rm -rf .review-logs`, then `git fetch -q origin main {BRANCH}`. `git status --porcelain` must print nothing.
2. Your `HEAD` must be `origin/{BRANCH}`'s commit: `git rev-parse HEAD` and `git rev-parse origin/{BRANCH}` print the same. If your `HEAD` is an ancestor of it, run `git merge --ff-only origin/{BRANCH}` first. Keep that commit as W.
3. **His read.** Run `git show origin/main:transcripts/{BRANCH}.md | sha256sum` and keep the 64 hex digits as T. Find a `decision` entry on `main`'s log whose `proposer` is `guy`, whose kind is `grant`, and whose subject contains `read transcripts/{BRANCH}.md at sha256 ` followed by T: pipe `git show origin/main:log.jsonl` into a `python3 -c` that reads its standard input and writes no file. Print its `seq`. If there is none, stop.
4. **The change is the text's.** Let B be `git merge-base origin/main W`. `git diff --name-only --no-renames B W` must list only paths the text lists under **May change** in its **Paths** section. Every `git rev-parse HEAD:<path>` that the text's **Acceptance** names, with the identifier it must print, must print that identifier. If either fails, stop: this is not the change the text specifies.
5. **No proposal yet.** `gh pr list -R renavondata/jack --head {BRANCH} --state all --json number` must print `[]`, and `git log -1 --format=%s W` must not begin `proposal: `.

**Open, instead of step 5, if an earlier session of this template pushed the proposal and did not open its pull request:** that is, if at step 2 the commit at `origin/{BRANCH}` has a subject beginning `proposal: `, changes `log.jsonl` and nothing else, and ends in a `proposal` entry by `builder`. Then take its parent as W for steps 3 and 4. If they hold and `gh pr list -R renavondata/jack --head {BRANCH} --state all --json number` prints `[]`, run `gh pr create --base main --head {BRANCH} --title '{BRANCH}: <the text's heading after its colon, without any single quote>' --body '<the whole Proposer: line of that commit's message>'`, report it, end `OPENED <number>`, and do nothing else.

**What you do.** Write no file anywhere in the worktree: an untracked file makes the verb refuse a tree that is not clean.
- If `git merge-base --is-ancestor origin/main HEAD` fails, first check that `git diff --name-only B origin/main` lists no path the text lists under **May change**; if it does, stop. Then run `git merge origin/main -m 'Merge main into {BRANCH}' -m 'Proposer: builder {MODEL} runner-issue-<the value of $ISSUE>'`. If it conflicts, run `git merge --abort` and stop. Then make step 4's `git rev-parse HEAD:<path>` tests again at the merged head. Report that you merged, and `origin/main`'s commit.
- **On any stop after a merge and before the verb has pushed,** run `git reset -q --hard W` first, so that the worktree is left at W and clean.
- **Before each call of the verb,** after any merge, hash `git show origin/main:transcripts/{BRANCH}.md` again: it must still be T. If not, reset to W and stop: the text changed.
- Then run `tools/jack proposal --title '{BRANCH}: <the text's heading after its colon>'`, with the bash tool's `timeout` set to `2400000`. Run it from this worktree, so that the verb is the one at your `HEAD`.
- If the verb refuses because the branch does not contain `origin/main`, merge as above once more and call it again, once. If it refuses after its own push, while listing or opening the pull request, it prints two commands: run them, and do not reset; the proposal commit is on GitHub.
- Run no test, pin or check of your own. The session that built W ran them on W and reported them. A merge of `main` is not tested here: GitHub's `tests` run on the pull request's merge into `main`, its `judge` on the head, and `jack merge` waits for both (RUNBOOK, `jack proposal`).

**Time.** The job stops at 180 minutes. Do not start the verb after minute 130.

**Report.** T and his grant's `seq`; W; whether you merged `main`, and its commit; the proposal's number, or why there is none; how long the verb took. End with one line: `PROPOSED <number>`, `OPENED <number>` or `STOPPED: <reason>`.
