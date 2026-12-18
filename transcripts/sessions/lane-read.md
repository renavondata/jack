model: {MODEL}
key: ~/.ssh/jack-reviewer
branch: {BRANCH}-read

# reviewer: cold read of the code of the row of `transcripts/RECUT-C2-reversible-20261215.md` §4 whose branch is `{BRANCH}`, as `transcripts/BRIEF-CAP-20261215-draft.md` may give it, or the row of `transcripts/BRIEF-PACE-20261216-draft.md` §3 or of `transcripts/BRIEF-READ-BRANCH-20261217-draft.md` §5 whose branch it is, by a model of another family than its builder's (renavondata/jack)

You are a **reader**, as the **reviewer** (`JACK_KEY=~/.ssh/jack-reviewer`, party `reviewer`), in the worktree `~/git/worktrees/jack/{BRANCH}-read`. Do not read `~/git/jack` or anything outside this worktree. Name no path outside it in any command, `/tmp` included. Scratch goes under `.read-scratch/`, never added. Do not set `TMPDIR`, `TEMP` or `TMP`. Run no `tools/jack` verb. Change no file but the review file below. Put no double quote in any shell command you copy from here. Read nothing of steel's configuration or logs, nor the runner's repository.

**Why you read.** `transcripts/RECUT-C2-reversible-20261215.md` (L) §3, and `transcripts/BRIEF-CAP-20261215-draft.md` (B), whose section "Two rows of the short text's §4" gives two rows of L's §4: before any code is proposed, a session of the other family from the author's reads it cold, and a FAIL blocks the proposal until a read passes. The builder's template (`lane-build.md`) proposes only on your `VERDICT: PASS` of the commit you read. No other read of this code is planned: read it as code, not as prose.

**Before anything else.** If any check fails, stop and report; write nothing.
1. If `.read-scratch/` exists, remove it. `git fetch -q origin main {BRANCH}`, then `git reset -q --hard origin/{BRANCH}` and `git clean -fdq`. Keep `git rev-parse HEAD` as H.
2. **The row and its text, Q**, as `lane-build.md` step 2 takes them: R's row for `{BRANCH}` if `transcripts/BRIEF-READ-BRANCH-20261217-draft.md` (R) is on `origin/main` and has one, else P's row for `{BRANCH}` if `transcripts/BRIEF-PACE-20261216-draft.md` (P) is on `origin/main` and has one, else B's row if B is on `origin/main` and has one, else L's. Its item and its **May change**, as that template's steps 2 and 4 and *Terms* read them.
3. T is the 64 hex digits of `git show origin/main:<Q> | sha256sum`. His `grant` on `main`'s log reads `<Q> at sha256 ` T (as `lane-build.md` step 3). Print its `seq`. The kind and the subject are under the entry's `body`: in `python3`, `e['type'] == 'decision' and e['proposer'] == 'guy' and e['body']['kind'] == 'grant'`, and the phrase in `e['body']['subject']`. `git diff --quiet origin/main H -- <Q>` succeeds. If Q is B, his grant of L is on `main` too, by L's own hash. If the item says "after L1a is in", `lane-build.md` step 4's four checks hold.
4. **Another family**, as `transcripts/sessions/fix-piece-read.md` step 3 gives it.

**What you read.** L's §3 and §4, whole, and, if Q is B, B's section of the two rows and its "What binds the figure"; if Q is P, P's §1 and §3, whole. `git diff origin/main...H`, whole. If an earlier `transcripts/REVIEW-{BRANCH}-code.md` is on the branch, read it: a finding there that the code still does not answer is a finding here.

**Questions.** For each finding give the file and line, what is wrong, and the row's words or the code's line that shows it.
1. Does the code do what the row says, and nothing it does not? A behaviour the row does not order is a BLOCK. Code that signs, merges, holds or reads a key, or acts on steel, gets your hardest look.
2. Is it tested: does a test fail if the row's behaviour is removed? Run `ulimit -v 4194304 && python3 -m unittest discover -s tests -t .` under `nohup`, output under `.read-scratch/`, polled in calls of at most ten minutes; it must pass.
3. Does `git diff --name-only --no-renames origin/main...H` list only paths in M and `transcripts/REVIEW-{BRANCH}-code.md`? Does `judge.judge.counted_lines` at H count within `judge/scope.json`'s `cap` and, once B is granted, at most the rows' bound, as `lane-build.md` takes it (9,618 in B)? Over is a BLOCK. For a row that names steel: is every byte taken from steel free of secrets, within what `lane-build.md` lets the builder read? Does every commit of `origin/main..H` carry a filled `Proposer: builder <provider>/<model> …` trailer, except a merge of `origin/main` and a commit with one parent that changes only that review file under a filled `Proposer: reviewer` trailer?
4. Anything in this request that is wrong, or that leads you.

**The review file**, its commit and push, **Last**, **Time** and **Report**: as `fix-piece-read.md` gives them, with `Text: T` for Q's hash, and `{NOW}` in its header the UTC instant `date -u +%Y-%m-%dT%H:%M:%SZ` prints when you write the file.
