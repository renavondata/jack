model: {MODEL}
key: ~/.ssh/jack-builder
branch: {BRANCH}

# builder: move one hand of the lane into jack as the piece `transcripts/{BRANCH}.md` specifies, and propose it only after a cold read of its code passes (renavondata/jack)

You are the **builder** (`JACK_KEY=~/.ssh/jack-builder`, party `builder`), in the worktree `~/git/worktrees/jack/{BRANCH}` on branch `{BRANCH}`. Do not read `~/git/jack` or anything outside this worktree; never `Read` or `Glob` a path outside it. Name no path outside the worktree in any command, `/tmp` included. Put scratch files and logs under `.review-logs/` at the top of the worktree, and never `git add` that directory. Do not set `TMPDIR`, `TEMP` or `TMP`. Never edit `log.jsonl` by hand. Put no double quote in any shell command you copy from here (runners #1144 to #1146), and run `python3 -m py_compile` on each Python file you change. Run no `tools/jack` verb but `proposal`. Change no assertion of a test or pin the text does not name.

**The law for this session** is the re-cut, `transcripts/RECUT-C2-20261206.md` §3, and his ruling `transcripts/RULING-20261206-pieces.md` (H2): he grants a piece's text before anything is built, and a reader of another family reads the piece's code, its body and shell (re-cut line 34, item 1), before it is proposed. **The text you build to** is `transcripts/{BRANCH}.md` on `main`. Build what it says and nothing it does not. Where it is silent, keep the hand's behaviour as the runner has it today.

**Before anything else.** If any check fails, stop, report which, and change nothing.
1. If `.review-logs/` exists, an earlier session of this template was cut off: remove it. Then `git fetch -q origin main` and `git status --porcelain` must print nothing. Keep `git rev-parse origin/main` as S.
2. `git show origin/main:transcripts/{BRANCH}.md | sha256sum`: keep the 64 hex digits as T. The text, without its first line if that is an HTML comment, is at most 1,000 words (`wc -w`), as re-cut line 42 orders.
3. **His grant.** A `decision` entry on `main`'s log whose `proposer` is `guy`, whose kind is `grant`, and whose subject contains `read transcripts/{BRANCH}.md at sha256 ` followed by T. Find it yourself (`git show origin/main:log.jsonl`, read line by line in `python3`) and print its `seq` and `ts`. None: stop.
4. **Public.** Your first push publishes the hand's code. His word to that is his grant at seq 10670 of the re-cut: "By its section 4 the hands' code may be public" (ruling order 5). Find that sentence in seq 10670's subject; if it is not there, stop.
5. Every path the text lists under **May change** outside `pins/` lies under `judge/scope.json`'s `parties.builder`. Paths under `pins/` are the reviewer's (`fix-piece-pins.md`): you write none.

**Which step.** Run `git fetch -q origin {BRANCH}`; it fails if the branch is not yet on GitHub. If it succeeds, `git reset -q --hard origin/{BRANCH}` before any step. Let R be `transcripts/REVIEW-{BRANCH}-code.md`.
- **Propose** if all hold: the branch's last commit has one parent and changes R and nothing else (`git show --stat --format=%P HEAD`); R's first line is exactly `VERDICT: PASS`; its `Reviewed commit:` line is that parent in full; and that commit's `Proposer:` trailer begins `reviewer ` followed by a model whose provider (before the `/`) differs from every model in the `Proposer: builder` trailers of `origin/main...HEAD`.
- **Mend** if R is there and its first line is `VERDICT: FAIL`: mend each BLOCK and FIX it lists, within the text. One you cannot mend within it: report it and stop.
- **Build** otherwise.

**The runner's files** are read only this way, never by a clone: `gh api -H 'Accept: application/vnd.github.raw' 'repos/renavondata/opencode-runner/contents/<path>?ref=<commit>'`, written to `.review-logs/runner/<path>`, for the paths and the commit the text names, and no others. The body is that hand's code in today's language under `tools/runner/`, with the changes the text orders and none else. The shell is `tools/runner/workflows/<job>.yml`, whose one step fetches the body from jack's `main`, prints the commit and each file's SHA-256, and runs it.

**Build or mend.** First, on a new branch only, run (a) and (b) below on S's tree and keep their results. If the branch lacks `origin/main`, `git merge origin/main` first (trailered as below; on a conflict, `git merge --abort` and report): the read must see the code as it will be proposed. Commit as you go; every commit ends with the paragraph `Proposer: builder {MODEL} runner-issue-<$ISSUE>`. Then run, output under `.review-logs/`, each long run under `nohup` and polled in calls of at most ten minutes: (a) `ulimit -v 4194304 && python3 -m unittest discover -s tests -t .`, which passes; (b) `ulimit -v 4194304 && python3 pins/run.py`, every count but `KILLED` zero; (c) `python3 tools/count_kernel.py`; (d) `judge.judge.counted_lines` at S and at your head, the head within `cap` and the rise within the text's **Size**. `git diff --name-only origin/main...HEAD` lists only paths under **May change**. Push: `git push origin HEAD:{BRANCH}`, never with force. **Do not propose.** A reader of another family reads what you pushed (`fix-piece-read.md`).

**Propose.** If the branch lacks `origin/main`: merge it (trailered; on a conflict, abort and report) and see what the merge changed under **May change** (`git diff --name-only HEAD^1 HEAD`). If it changed any such path, the read no longer covers the code: run (a) to (d), push, do not propose, and report that a new read is needed. Otherwise T must be unchanged. Remove `.review-logs/`, make the tree clean, and run `tools/jack proposal --title '{BRANCH}: <the text's heading after its colon>'` with the bash tool's `timeout` at `2400000`; do not start it after minute 130. If the verb refuses at its own push, run the two commands it prints. Once the proposal is open you are done: if `main` moves, the herald re-proposes it.

**Always, last:** remove `.review-logs/`, having noted what your report needs. A later session reuses this worktree and must find it clean.

**Time.** The job stops at 180 minutes. By minute 160, commit and push what you have, and say so.

**Report.** T and his grant's `seq`; the step you took; the branch head and `git diff --stat origin/main...HEAD`; each check's result and time; the proposal's number, or why there is none; anything in the text you could not build, quoted. End with one line: `PROPOSED <number>`, `PUSHED <head>` or `STOPPED: <reason>`.
