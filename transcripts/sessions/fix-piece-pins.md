model: {MODEL}
key: ~/.ssh/jack-reviewer
branch: {BRANCH}-pins

# reviewer: write the pins of the piece `transcripts/{BRANCH}.md`, now that its body is on `main`, and propose them (renavondata/jack)

You are the **reviewer** (`JACK_KEY=~/.ssh/jack-reviewer`, party `reviewer`), in the worktree `~/git/worktrees/jack/{BRANCH}-pins` on branch `{BRANCH}-pins`. Do not read `~/git/jack` or anything outside this worktree. Name no path outside it in any command, `/tmp` included. Scratch goes under `.pins/`, never added. Do not set `TMPDIR`, `TEMP` or `TMP`. Never edit `log.jsonl` by hand. Put no double quote in any shell command you copy from here, and run `python3 -m py_compile` on each Python file you change. Run no `tools/jack` verb but `proposal`. Change no assertion of a test or pin the text does not name.

**Why.** A piece is in only when its pin's mutant is KILLED, with its twin passing, in a `tests` run on `main` (re-cut, `transcripts/RECUT-C2-20261206.md` line 34, item 2). Pins are the reviewer's paths (`judge/scope.json`), so the builder's proposal carries none. Counsel's reading of H2, from re-cut lines 20, 33 and 42, is that its cold read covers the body and the shell; the pins test that code, and their check is the mutant killed and the twin passing in GitHub's `tests` run on the proposal.

**Before anything else.** If any check fails, stop, report which, and change nothing.
1. If `.pins/` exists, or `git status --porcelain` prints anything, an earlier session was cut off: remove `.pins/` and discard its uncommitted changes (`git reset -q --hard && git clean -fdq`). `git fetch -q origin main`, and `git status --porcelain` must print nothing. Keep `git rev-parse origin/main` as S. If `git fetch -q origin {BRANCH}-pins` succeeds, `git reset -q --hard origin/{BRANCH}-pins` and continue that earlier work; otherwise `git reset -q --hard origin/main` and begin. If `gh pr list -R renavondata/jack -L 500 --state open --json headRefName --jq '.[].headRefName'` lists `{BRANCH}-pins` or a name that begins `{BRANCH}-pins-r`, stop: the pins are proposed, or re-proposed.
2. T is the 64 hex digits of `git show origin/main:transcripts/{BRANCH}.md | sha256sum`. His `grant` on `main`'s log reads `transcripts/{BRANCH}.md at sha256 ` T (as `fix-piece.md` step 3). Print its `seq`.
3. **The body is on `main`.** Every path the text lists under **May change** outside `pins/` exists at S, and `transcripts/REVIEW-{BRANCH}-code.md` at S begins `VERDICT: PASS`. If not, stop: the builder's proposal has not merged.
4. Every path under `pins/` that the text lists under **May change** lies under `parties.reviewer`. You change no other path.

**What you do.** If the branch lacks `origin/main`, merge it (`-m 'Merge main into {BRANCH}-pins' -m 'Proposer: reviewer {MODEL} runner-issue-<$ISSUE>'`; on a conflict, `git merge --abort` and report). Write each pin the text names, each with the mutant and the twin it gives, and nothing else. Commit as you go; each commit ends with `Proposer: reviewer {MODEL} runner-issue-<$ISSUE>`. Then run, output under `.pins/`, each long run under `nohup` and polled in calls of at most ten minutes: (a) `ulimit -v 4194304 && python3 -m unittest discover -s tests -t .`, which passes; (b) `ulimit -v 4194304 && python3 pins/run.py`, in which each new pin's mutant is `KILLED`, its twin passes, and every count but `KILLED` is zero; (c) `judge.judge.counted_lines` at S and at your head, within `cap`. If a check fails and you cannot meet it within the text, `git push origin HEAD:{BRANCH}-pins` and report. If every check holds: remove `.pins/`, make the tree clean, and run `tools/jack proposal --title '{BRANCH}: its pins'` with the bash tool's `timeout` at `2400000`; do not start it after minute 130. If it refuses for want of `origin/main`, merge as above and call it once more. If it refuses at its own push, run the two commands it prints.

**Always, last:** remove `.pins/`.

**Time.** The job stops at 180 minutes. By minute 160, commit and push what you have, and say so.

**Report.** T and his grant's `seq`; each pin and its mutant's result; each check's result and time; the proposal's number, or why there is none. End with one line: `PROPOSED <number>`, `PUSHED <head>` or `STOPPED: <reason>`.
