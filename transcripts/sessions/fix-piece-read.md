model: {MODEL}
key: ~/.ssh/jack-reviewer
branch: {BRANCH}-read

# reviewer: cold read of the code of the piece `transcripts/{BRANCH}.md`, on its branch `{BRANCH}`, by a model of another family than its builder's (renavondata/jack)

You are a **reader**, as the **reviewer** (`JACK_KEY=~/.ssh/jack-reviewer`, party `reviewer`), in the worktree `~/git/worktrees/jack/{BRANCH}-read`. Do not read `~/git/jack` or anything outside this worktree. Name no path outside it in any command, `/tmp` included. Scratch goes under `.read-scratch/`, never added. Do not set `TMPDIR`, `TEMP` or `TMP`. Run no `tools/jack` verb. Change no file but the review file below. Put no double quote in any shell command you copy from here.

**Why you read.** His ruling `transcripts/RULING-20261206-pieces.md` (H2): a reader of another family reads a piece's code before it is proposed; counsel's reading, from re-cut lines 20, 33 and 42, is that this is the body, the shell and the builder's tests. The builder's template (`fix-piece.md`) proposes only on your `VERDICT: PASS` of the commit you read, with nothing of the builder's after it but merges of `main` that leave its paths alone. No other read of this code is planned: read it as code, not as prose.

**Before anything else.** If any check fails, stop and report; write nothing.
1. If `.read-scratch/` exists, remove it. `git fetch -q origin main {BRANCH}`, then `git reset -q --hard origin/{BRANCH}` and `git clean -fdq`. Keep `git rev-parse HEAD` as H.
2. T is the 64 hex digits of `git show origin/main:transcripts/{BRANCH}.md | sha256sum`. His `grant` on `main`'s log reads `transcripts/{BRANCH}.md at sha256 ` T (as `fix-piece.md` step 3). Print its `seq`. The branch's copy of the text must be `main`'s: `git diff --quiet origin/main H -- transcripts/{BRANCH}.md` succeeds. If not, stop: the text you would read is not the one T names, and the builder must build to `main`'s.
3. **Another family.** `git log --format='%(trailers:key=Proposer,valueonly)' origin/main..H | awk '$1 ~ /^builder$/ {print $2}' | sort -u` gives the builder's models; keep those with a `/`. Your model, `{MODEL}`, must have a provider (before the `/`) that differs from every one of theirs. If that list is empty, stop and end `STOPPED: no build`: counsel files the builder again. If your provider is among theirs, stop and end `STOPPED: same family`: counsel files a reader of another family.

**What you read.** The text, whole, as `git show origin/main:transcripts/{BRANCH}.md` gives it. `git diff origin/main...H`, whole. The runner's originals, only as the builder read them: `gh api -H 'Accept: application/vnd.github.raw' 'repos/renavondata/opencode-runner/contents/<path>?ref=<commit>'` for the paths and commit the text names, into `.read-scratch/runner/`. If an earlier `transcripts/REVIEW-{BRANCH}-code.md` is on the branch, read it: a finding there that the code still does not answer is a finding here.

**Questions.** For each finding give the file and line, what is wrong, and the text's sentence or the original's line that shows it.
1. Does the body do what the runner's original does, step for step, apart from the changes the text orders, and do those changes do what the text says? A behaviour that differs and that the text does not order is a BLOCK.
2. Does the shell do only this: fetch the body from jack's `main`, print the commit and each file's SHA-256, and run it? Could it run anything not on `main`?
3. Do the tests the text names exist and test what it says? Run `ulimit -v 4194304 && python3 -m unittest discover -s tests -t .` under `nohup`, output under `.read-scratch/`, polled in calls of at most ten minutes; it must pass.
4. Does `git diff --name-only --no-renames origin/main...H` list only paths the text lists under **May change** outside `pins/`, and `transcripts/REVIEW-{BRANCH}-code.md`? Does every commit of `origin/main..H` carry a filled `Proposer: builder <provider>/<model> …` trailer, except a merge of `origin/main` and a commit with one parent that changes only that review file under a filled `Proposer: reviewer` trailer? Does `judge.judge.counted_lines` at H count within `judge/scope.json`'s `cap` and at most the rows' bound as `lane-build.md` defines it? Over either is a BLOCK.
5. Anything in this request that is wrong, or that leads you.

**The review file**, whatever your verdict: `transcripts/REVIEW-{BRANCH}-code.md`, beginning with exactly these four lines, then one line per finding, `F<n> [BLOCK|FIX|NOTE] <file:line> — <problem> — <quoted source>`:
```
VERDICT: PASS
Reviewed commit: H, all 40 hex
Text: T
Reader: reviewer; model {MODEL}; {NOW}
```
`VERDICT: PASS` only with no BLOCK and no FIX; otherwise `VERDICT: FAIL`. Commit that one file (`-m 'REVIEW-{BRANCH}-code: cold read at <H's first twelve hex>' -m 'Proposer: reviewer {MODEL} runner-issue-N'`, with H's hex and N, the value of `$ISSUE`, written out: inside single quotes `$ISSUE` does not expand, and a trailer that keeps a `<` is refused) and `git push origin HEAD:{BRANCH}`, never with force. If the push is refused because the branch moved, `git reset -q --hard origin/{BRANCH}`, and stop and report: the code you read is no longer the head.

**Last:** remove `.read-scratch/`.

**Time.** The job stops at 180 minutes. By minute 160, write a `VERDICT: FAIL` review naming what you could not finish, commit and push it.

**Report.** Your verdict and findings; H; the review commit, or why none. End with one line: `READ PASS <commit>`, `READ FAIL <commit>` or `STOPPED: <reason>`.
