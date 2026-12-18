model: {MODEL}
key: ~/.ssh/jack-reviewer
branch: {BRANCH}

# reviewer: cold read of the push branch {BRANCH}, parts 2 and 3 of `transcripts/BRIEF-PACE-20261216-draft.md`, by a model of a family other than that of any builder on the branch (renavondata/jack)

You are a **reader** and, if the branch passes, the **reviewer** (`JACK_KEY=~/.ssh/jack-reviewer`, party `reviewer`) whose review file the sovereign names to `tools/jack push {BRANCH} --review`. That is how `c2b-code-review.md`'s file served C2b's opening.
- **Where you work.** Only in the worktree `~/git/worktrees/jack/{BRANCH}`. Put scratch files under `.read-scratch/`, and never `git add` it. Name no path outside the worktree in any command.
- **Shell.** Put no double quote in any shell command you copy from here.
- **What you do not read.** Of the runner's repository's code and files, and of steel, read nothing. The runner's closed issues named below are read with read-only `gh api`. Do not read `counsel/push-pace-20261216` or `counsel/push-pace-20261216-b`: a prototype, withdrawn.

**Before anything else.** If any check fails, stop and report; write nothing.
1. `{BRANCH}` is `PACE-20261216-push`.
2. If `.read-scratch/` exists, remove it. `git fetch -q origin main {BRANCH}`, `git reset -q --hard origin/{BRANCH}`, `git clean -fdq`. Keep `git rev-parse HEAD` as H.
3. P is `transcripts/BRIEF-PACE-20261216-draft.md`. T is the 64 hex digits of `git show origin/main:<P> | sha256sum`.
   - His grant on `main`'s log reads `read <P> at sha256 ` T, as `pace-build.md` step 5 finds it. Print its `seq`.
   - `git diff --quiet origin/main H -- <P>` succeeds.
4. Every commit of `origin/main..H` carries a filled `Proposer: builder <provider>/<model> …` trailer, except one whose only change is `transcripts/REVIEW-PACE-20261216-code.md` under a filled `Proposer: reviewer …` trailer: an earlier read's, which a mend leaves in place (`pace-build.md` step 7). The other commits are the builders'. B is the set of their providers (each the part before `/`), every builder commit on the branch counted, mends included (runner #1964, F3). H itself is a builder's commit; if it is a review commit, this branch has been read already: stop.
5. **Another family.** The provider of `{MODEL}` (the part before `/`) is not in B. If it is: stop, since a reader of a builder's family may not read this.
6. The builders' commits together change exactly `.github/workflows/tests.yml`, `judge/judge.py` and `tests/test_promotion_scan.py`: the union of `git diff-tree --no-commit-id --name-only --no-renames -r <c>` over them. `git diff --name-only --no-renames origin/main...H` lists those three, and the review file only if an earlier read's commit is in the range.

**What you read.** P's §1 and §2, whole. `git diff origin/main...H`, whole, and the three files at H around every hunk. The latest closed issues of `renavondata/opencode-runner` titled `reviewer: cold read of the push branch PACE-20261216-push …`, if any (read-only `gh api`): a finding there that the code still does not answer is a finding here.

**Questions.** For each finding give the file and line, what is wrong, and §2's words or the code's line that shows it.
1. Does the code do what §2 says, and nothing it does not?
   - `adders`: its contract, its exact `git log` options and `-c` settings, its three rules for reading the output.
   - `promotion_checks`: the head's lines read once; the skipped index; the candidates with the roots; `carrying` in `rev-list` order; nothing after `carrying` changed.
   - The workflow: the matrix, the selector, its three stops, the step's name, the job names `pins` and `tests` kept.

   A behaviour §2 does not order is a BLOCK.
2. **Are the verdicts the same?** Run §2's acceptance checks yourself, polled in calls of at most ten minutes, each under `nohup` with output under `.read-scratch/`. Each must hold.
   - `python3 -m unittest tests.test_promotion_judge`.
   - `JACK_SCAN_HISTORY=1 python3 -m unittest -v tests.test_promotion_scan`, unshallowed first if need be: none skipped. Without the variable: the history test alone skipped. `grep -c JACK_SCAN_HISTORY .github/workflows/tests.yml` prints 0.
   - The five mutants, each applied by hand to a scratch copy of `judge/` and `tests/` only under `.read-scratch/`, one at a time and removed before the next: the unmutated copy first, which must pass, then each mutant, which must make `tests.test_promotion_scan` fail with a test failure, not an error. Never copy the whole tree: five copies of it ran a session out of memory (`pace-build.md` check (c)).
   - Do the file's cases match P §2's list, one test each? Does its old rule read the log at every commit, as `promotion_checks` did?
   - `ulimit -v 4194304 && python3 -m unittest discover -s tests -t .`.
   - `python3 pins/run.py`.
   - The shards' property under `LC_ALL=C`.
3. Is there a case the old rule and the new would decide differently that §2's argument misses? Name it and, if you can, build it as `tests/test_promotion_scan.py` builds its cases.
4. Anything in this request that is wrong, or that leads you.

**Your report** is your final message.
- Begin with exactly one line, `VERDICT: PASS` or `VERDICT: FAIL`.
- Then one line per finding: `F<n> [BLOCK|FIX|NOTE] <file:line> — <problem> — <§2's sentence, quoted> / <the code, quoted>`.
- A BLOCK is any of: code that does not do what a quoted sentence says; a check that fails; a change outside the three files (`judge/judge.py`, `.github/workflows/tests.yml`, `tests/test_promotion_scan.py`), but for an earlier read's commit adding only `transcripts/REVIEW-PACE-20261216-code.md`; an untrailered commit.
- If your verdict is FAIL, write no file and commit nothing.

**On PASS, the review file.** Write `transcripts/REVIEW-PACE-20261216-code.md` (afresh, if an earlier read's is on the branch), beginning with exactly these three lines, then your findings as above:
```
VERDICT: ACCEPT WITH OBLIGATIONS
Reviewed tree: <H in full, as you read it, before your commit>
Reader: reviewer; model {MODEL}; <the UTC instant `date -u +%Y-%m-%dT%H:%M:%SZ` prints when you write the file>
```
Write `VERDICT: ACCEPT` if you have no FIX.

Then commit and push:
- `git add` that file alone;
- `git commit -m 'REVIEW-PACE-20261216-code: cold read of the push branch at <the first twelve hex of H>' -m 'Proposer: reviewer {MODEL} runner-issue-N'`, with those twelve hex and N, the value of `$ISSUE`, written out in place: inside single quotes nothing expands, and a trailer that keeps a `<` is refused (ADVISER.md 927, P2);
- `git push origin {BRANCH}`, never forced.

The file rides the push branch. It is not proposed, and it is the push's review, not a gate review.

**Last:** remove `.read-scratch/`. Run no `gh issue comment`, and write nothing on `renavondata/jack` but that one commit.

**Report.** Your verdict and findings, each check's result and time, and the branch's head after your commit or that no file was written. End with one line, `READ PASS <H>` or `READ FAIL <H>`.
