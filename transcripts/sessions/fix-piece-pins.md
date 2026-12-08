model: {MODEL}
key: ~/.ssh/jack-reviewer
branch: {BRANCH}-pins

# reviewer: write the pins of the piece `transcripts/{BRANCH}.md`, now that its body is on `main`, and propose them (renavondata/jack)

You are the **reviewer** (`JACK_KEY=~/.ssh/jack-reviewer`, party `reviewer`), in the worktree `~/git/worktrees/jack/{BRANCH}-pins` on branch `{BRANCH}-pins`, cut from `origin/main`. Do not read `~/git/jack` or anything outside this worktree. Name no path outside it in any command, `/tmp` included. Scratch goes under `.pins/`, never added. Do not set `TMPDIR`, `TEMP` or `TMP`. Never edit `log.jsonl` by hand. Put no double quote in any shell command you copy from here, and run `python3 -m py_compile` on each Python file you change.

**Why.** A piece is in only when its pin's mutant is KILLED, with its twin passing, in a `tests` run on `main` (re-cut, `transcripts/RECUT-C2-20261206.md` line 34). Pins are the reviewer's paths (`judge/scope.json`), so the builder's proposal carries none; you write them to the text's own section on pins.

**Before anything else.** If any check fails, stop, report which, and change nothing.
1. `git fetch -q origin main`. `git status --porcelain` must print nothing, and `git log --oneline origin/main..HEAD` nothing. Keep `git rev-parse origin/main` as S.
2. T is `git show origin/main:transcripts/{BRANCH}.md | sha256sum`. His `grant` on `main`'s log reads `transcripts/{BRANCH}.md at sha256 ` T (as `fix-piece.md` step 3). Print its `seq`.
3. **The body is on `main`.** Every path the text lists under **May change** outside `pins/` exists at S, and `transcripts/REVIEW-{BRANCH}-code.md` at S begins `VERDICT: PASS`. If not, stop: the builder's proposal has not merged.
4. Every path you will change lies under `parties.reviewer`.

**What you do.** Write each pin the text names, each with the mutant and the twin it gives, under `pins/`, and nothing else. Commit as you go; each commit ends with `Proposer: reviewer {MODEL} runner-issue-<$ISSUE>`. Then run, with output under `.pins/` and each long run under `nohup` polled in calls of at most ten minutes: (a) `ulimit -v 4194304 && python3 -m unittest discover -s tests -t .`, which must pass; (b) `ulimit -v 4194304 && python3 pins/run.py`, in which each new pin's mutant is `KILLED`, its twin passes, and every count but `KILLED` is zero; (c) the counted lines at S and at your head, within `cap`. If every check holds: remove `.pins/`, make the tree clean, `git merge origin/main` if `main` moved (on a conflict, `git merge --abort` and report), then `tools/jack proposal --title '{BRANCH}: its pins'`. If a check fails and you cannot meet it within the text, push the branch with `git push origin HEAD:{BRANCH}-pins` and report.

**Always, last:** remove `.pins/`.

**Time.** The job stops at 180 minutes. By minute 160, commit and push what you have, and say so.

**Report.** T and his grant's `seq`; each pin and its mutant's result; each check's result and time; the proposal's number, or why there is none. End with one line: `PROPOSED <number>`, `PUSHED <head>` or `STOPPED: <reason>`.
