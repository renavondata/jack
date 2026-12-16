model: {MODEL}
key: ~/.ssh/jack-reviewer
branch: {BRANCH}

# reviewer: cold read of the push branch {BRANCH}, parts 2 and 3 of `transcripts/BRIEF-PACE-20261216-draft.md`, by a model of another family than its builder's (renavondata/jack)

You are a **reader** and, if the branch passes, the **reviewer** (`JACK_KEY=~/.ssh/jack-reviewer`, party `reviewer`) whose review file the sovereign names to `tools/jack push {BRANCH} --review`. That is how `c2b-code-review.md`'s file served C2b's opening.
- **Where you work.** Only in the worktree `~/git/worktrees/jack/{BRANCH}`. Put scratch files under `.read-scratch/`, and never `git add` it. Name no path outside the worktree in any command.
- **Shell.** Put no double quote in any shell command you copy from here.
- **What you do not read.** Of the runner's repository and of steel, read nothing. Do not read `counsel/push-pace-20261216` or `counsel/push-pace-20261216-b`: a prototype, withdrawn.

**Before anything else.** If any check fails, stop and report; write nothing.
1. `{BRANCH}` is `PACE-20261216-push`.
2. If `.read-scratch/` exists, remove it. `git fetch -q origin main {BRANCH}`, `git reset -q --hard origin/{BRANCH}`, `git clean -fdq`. Keep `git rev-parse HEAD` as H.
3. P is `transcripts/BRIEF-PACE-20261216-draft.md`. T is the 64 hex digits of `git show origin/main:<P> | sha256sum`.
   - His grant on `main`'s log reads `read <P> at sha256 ` T, as `pace-build.md` step 5 finds it. Print its `seq`.
   - `git diff --quiet origin/main H -- <P> transcripts/PACE-20261216-scan-check.py` succeeds.
4. Every commit of `origin/main..H` carries a filled `Proposer: builder <provider>/<model> …` trailer. B is the provider of the last of them (the part before `/`).
5. **Another family.** The provider of `{MODEL}` (the part before `/`) is not B. Equal: stop, since a reader of the builder's family may not read this.
6. `git diff --name-only --no-renames origin/main...H` lists exactly `.github/workflows/tests.yml` and `judge/judge.py`.
7. **Not the prototype.** `git rev-parse H:judge/judge.py` is not `c65aee96497393b1244fc38a4c42692e92aa9c07`, and `git rev-parse H:.github/workflows/tests.yml` is not `82b8d9a1233efe314ff7e438610d458cefb2b87d` (P §2). A match: stop, since the code was copied from counsel's withdrawn prototype.

**What you read.** P's §1 and §2, whole. `git diff origin/main...H`, whole, and the two files at H around every hunk. The latest closed issues of `renavondata/opencode-runner` titled `reviewer: cold read of the push branch PACE-20261216-push …`, if any (read-only `gh api`): a finding there that the code still does not answer is a finding here.

**Questions.** For each finding give the file and line, what is wrong, and §2's words or the code's line that shows it.
1. Does the code do what §2 says, and nothing it does not?
   - `adders`: its contract, its exact `git log` options and `-c` settings, its three rules for reading the output.
   - `promotion_checks`: the head's lines read once; the skipped index; the candidates with the roots; `carrying` in `rev-list` order; nothing after `carrying` changed.
   - The workflow: the matrix, the selector, its three stops, the step's name, the job names `pins` and `tests` kept.

   A behaviour §2 does not order is a BLOCK.
2. **Are the verdicts the same?** Run §2's acceptance checks yourself, polled in calls of at most ten minutes, each under `nohup` with output under `.read-scratch/`. Each must hold.
   - `python3 -m unittest tests.test_promotion_judge`.
   - `python3 -I transcripts/PACE-20261216-scan-check.py --built`.
   - The five mutants, each on a scratch copy under `.read-scratch/`, each `"equal": false`.
   - `python3 -I transcripts/PACE-20261216-scan-check.py . origin/main` (unshallow first if need be).
   - `ulimit -v 4194304 && python3 -m unittest discover -s tests -t .`.
   - `python3 pins/run.py`.
   - The shards' property under `LC_ALL=C`.
3. Is there a case the old rule and the new would decide differently that §2's argument misses? Name it and, if you can, build it as `--built` builds its cases.
4. Anything in this request that is wrong, or that leads you.

**Your report** is your final message.
- Begin with exactly one line, `VERDICT: PASS` or `VERDICT: FAIL`.
- Then one line per finding: `F<n> [BLOCK|FIX|NOTE] <file:line> — <problem> — <§2's sentence, quoted> / <the code, quoted>`.
- A BLOCK is any of: code that does not do what a quoted sentence says; a check that fails; a change outside the two files; an untrailered commit.
- If your verdict is FAIL, write no file and commit nothing.

**On PASS, the review file.** Write `transcripts/REVIEW-PACE-20261216-code.md`, beginning with exactly these three lines, then your findings as above:
```
VERDICT: ACCEPT WITH OBLIGATIONS
Reviewed tree: <H in full, as you read it, before your commit>
Reader: reviewer; model {MODEL}; <the UTC instant `date -u +%Y-%m-%dT%H:%M:%SZ` prints when you write the file>
```
Write `VERDICT: ACCEPT` if you have no FIX.

Then commit and push:
- `git add` that file alone;
- `git commit -m "REVIEW-PACE-20261216-code: cold read of the push branch at <H's first twelve hex>" -m "Proposer: reviewer {MODEL} runner-issue-N"`, with N the value of `$ISSUE` written out;
- `git push origin {BRANCH}`, never forced.

The file rides the push branch. It is not proposed, and it is the push's review, not a gate review.

**Last:** remove `.read-scratch/`. Run no `gh issue comment`, and write nothing on `renavondata/jack` but that one commit.

**Report.** Your verdict and findings, each check's result and time, and the branch's head after your commit or that no file was written. End with one line, `READ PASS <H>` or `READ FAIL <H>`.
