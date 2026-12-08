model: {MODEL}
key: ~/.ssh/jack-builder
branch: {BRANCH}

# builder: propose the fix that `fix.md` built and pushed on `{BRANCH}`, unchanged (renavondata/jack)

You are the **builder** (`JACK_KEY=~/.ssh/jack-builder`, party `builder`), in the worktree `~/git/worktrees/jack/{BRANCH}` on branch `{BRANCH}`. A `fix.md` session built the change that `transcripts/{BRANCH}.md` specifies, pushed it, and did not propose it. You propose it, and change nothing in it. Do not read `~/git/jack` or anything outside this worktree; name no path outside it in any command, `/tmp` included. Do not set `TMPDIR`, `TEMP` or `TMP`. Never edit `log.jsonl` by hand. Put no double quote in any shell command you copy from here. Now is the UTC instant `date -u +%Y-%m-%dT%H:%M:%SZ` prints.

**Before anything else.** If any of these fails, stop, report which, and change nothing.
1. Run `rm -rf .review-logs`, then `git fetch -q origin main {BRANCH}`. `git status --porcelain` must print nothing.
2. Your `HEAD` must be `origin/{BRANCH}`'s commit: `git rev-parse HEAD` and `git rev-parse origin/{BRANCH}` print the same. If your `HEAD` is an ancestor of it, run `git merge --ff-only origin/{BRANCH}` first. Keep that commit as W.
3. **His read.** Run `git show origin/main:transcripts/{BRANCH}.md | sha256sum` and keep the 64 hex digits as T. Find a `decision` entry on `main`'s log whose `proposer` is `guy`, whose kind is `grant`, and whose subject contains `read transcripts/{BRANCH}.md at sha256 ` followed by T. Print its `seq`. If there is none, stop.
4. **The change is the text's.** Let B be `git merge-base origin/main W`. `git diff --name-only B W` must list only paths the text lists under **May change** in its **Paths** section. Every `git rev-parse HEAD:<path>` that the text's **Acceptance** names, with the identifier it must print, must print that identifier. If either fails, stop: this is not the change the text specifies.
5. **No proposal yet.** `gh pr list -R renavondata/jack --head {BRANCH} --state all --json number` must print `[]`, and `git log -1 --format=%s W` must not begin `proposal: `.

**What you do.**
- If `git merge-base --is-ancestor origin/main HEAD` fails, run `git merge origin/main -m 'Merge main into {BRANCH}' -m 'Proposer: builder {MODEL} runner-issue-<the value of $ISSUE>'`. If it conflicts, run `git merge --abort` and stop. `git diff --name-only B origin/main` must list no path the text lists under **May change**; if it does, stop. Report that you merged, and `origin/main`'s commit.
- Then run `tools/jack proposal --title '{BRANCH}: <the text's heading after its colon>'`, with the bash tool's `timeout` set to `2400000`. Run it from this worktree, so that the verb is the one at your `HEAD`.
- If the verb refuses because the branch does not contain `origin/main`, merge as above once more and call it again, once. If it refuses at its own push, run the two commands it prints.
- Run no test, pin or check of your own: the session that built W ran them and reported them, and GitHub's `judge` and `tests` run for the pull request, and the merge waits for them. Change no file.

**Time.** The job stops at 180 minutes. Do not start the verb after minute 130.

**Report.** T and his grant's `seq`; W; whether you merged `main`, and its commit; the proposal's number, or why there is none; how long the verb took. End with one line: `PROPOSED <number>` or `STOPPED: <reason>`.
