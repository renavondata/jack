model: {MODEL}
key: ~/.ssh/jack-reviewer
branch: {BRANCH}

# reviewer: cold read of the host row {BRANCH}, §3 of `transcripts/BRIEF-HOST-PARTIES-20261226-draft.md`, by a model of a family other than its writer's (renavondata/jack)

You are a **reader**, as the **reviewer** (`JACK_KEY=~/.ssh/jack-reviewer`, party `reviewer`), in the worktree `~/git/worktrees/jack/{BRANCH}`.
- **Where you work.** Only in that worktree. Put scratch under `.read-scratch/`, and never `git add` it. Do not set `TMPDIR`, `TEMP` or `TMP`. Name no path outside the worktree in any command.
- **Shell.** Put no double quote in any shell command you copy from here.
- **What you do not touch.** Run no `tools/jack` verb. Steel is not yours: run nothing as root, and read nothing of steel but `nproc`. The runner's files are read only as `host-parties-build.md` reads them, at the same commit, into `.read-scratch/runner/`.

Q is `transcripts/BRIEF-HOST-PARTIES-20261226-draft.md`. R is `transcripts/REVIEW-{BRANCH}-code.md`. B is `transcripts/sessions/host-parties-build.md`. M is Q §3's **May change** cell. If `{BRANCH}` is not `LANE-20261226-host-parties`, stop.

**Before anything else.** If any check fails, stop and report; write nothing.
1. If `.read-scratch/` exists, remove it. Run `git fetch -q origin main {BRANCH}`, `git reset -q --hard origin/{BRANCH}` and `git clean -fdq`. Keep `git rev-parse HEAD` as H.
2. **Q's grant.** T is the 64 hex digits of `git show origin/main:<Q> | sha256sum`.
   - His grant on `main`'s log reads `read <Q> at sha256 ` T, found as B's step 4 finds it. Print its `seq`.
   - `git diff --quiet origin/main H -- <Q>` succeeds.
   - B's step 5 holds on `origin/main`.
3. **The writers.** Every commit of `origin/main..H` is either a writer's commit or a merge whose second parent is an ancestor of `origin/main`.
   - A writer's commit carries a filled `Proposer: builder <provider>/<model> …` trailer, and changes paths of M alone.
   - W is the set of the writers' providers.
   - If H changes R, the branch has been read already: stop.
4. **Another family.** The provider of `{MODEL}`, the part before `/`, is not in W. If it is, stop: a reader of the writer's family may not read this.
5. `git diff --name-only --no-renames origin/main...H` lists only paths of M.

**What you read.**
- Q, whole, and B, whole.
- `git diff origin/main...H`, whole.
- The runner's five workflows at `b2f8fdaa…`, whole.
- The latest closed issues of `renavondata/opencode-runner` whose titles begin `reviewer: cold read of the host row {BRANCH},`, if any (read-only `gh api`). A finding there that the code still does not answer is a finding here.

**Questions.** For each finding, give the file and line, what is wrong, and Q's sentence or the code's line that shows it.
1. **Q §2: who may start a run.**
   - Does `route`, on the `lane` runner, test the label's sender and the issue's opener against `/etc/jack/filers` before anything else, both read from the event through `env:`?
   - Does it take the header only from the payload's lines before the first blank line, at most four? Does it refuse a header with no `key:`, and a `key:` other than the builder's or the reviewer's?
   - Is the session job's `runs-on` exactly `route`'s labels?
   - Does S1 repeat the filers and header tests? Does it refuse a `key:` that is not its own user's, and an issue whose `lastEditedAt` is not null? Does it take the prompt from the payload, through `env:`?
   - Does `repropose.yml`'s first job refuse a `party` other than `builder` or `reviewer`, and set `fallback` to `yes` only after its actor test and a refusal by `repropose.py`? Does its second job run only on that output, and test the actor again before it files?
   - Does `diary.yml` act as the filer App? Does `herald.sh` dispatch as the filer App when its files are in the home, and as today when they are not?
   - Does any `${{ … }}` of the event reach a `run:` other than through `env:`? That is a BLOCK.
2. **Q §1: the installer.**
   - Does it place in each home only what its row names, `.pub` files included?
   - Does it move the keys and the tokens and check their hashes, and leave his key and login in `g`'s home alone?
   - Does each pushing user's `~/.gitconfig` name its credential helper, and do the helpers mint or give exactly what Q §1 says, running as their caller?
   - Does it refuse each of the four things Q §3 lists?
   - Does it write `/etc/jack/caps` on its first run and read it on a later one? Are the caps and the second runners exactly Q §1's rule, in its order?
   - Does `--root` mode touch nothing outside its root?
   - Does the check report each item Q §3 lists, `/etc/jack`, `/etc/jack/filers` and `/etc/jack/caps` with their owners and modes included?
3. **The hand.** Does each workflow differ from the runner's file at `b2f8fdaa…` only by what Q §1 and §2 order? A change that they do not order is a BLOCK.
4. **Do the checks hold?** Run B's checks (a) to (h) yourself, one at a time and never two at once, each under `nohup` with output under `.read-scratch/` in place of `.review-logs/`, polled in calls of at most ten minutes. In (g), `.read-scratch/` stands for `.review-logs/`. Leave the tree as you found it after each, and check that with `cmp` where B does. Report each check's result and time, and (h)'s read in full.
5. **The live read.** Is the `lastEditedAt` that (h) printed for an unedited issue null? If it is not, Q §2's test refuses every issue, which is a BLOCK.
6. **The walk.** Take each of his acts in Q §4 in order, and each job from its filing to its run: the diary's, the re-proposer's, the herald's, counsel's and a session's. At each step, which user runs it, which credential it uses, and what happens if a line it reads is absent? A step that fails, or that runs as a user Q §1 does not give it, is a BLOCK.
7. **The tests.** Do they show what Q §3 says they show, and not something easier?
8. **Anything else.** Is anything in this request wrong, or does it lead you?

**Your report** is your final message.
- Begin with exactly one line: `VERDICT: PASS` or `VERDICT: FAIL`.
- Then one line per finding: `F<n> [BLOCK|FIX|NOTE] <file:line> — <problem> — <Q's words, quoted> / <the code, quoted>`.
- A BLOCK is any of these: code that does not do what a quoted sentence says; a check that fails; a change outside M; an untrailered commit.
- If your verdict is FAIL, write no file and commit nothing.

**On PASS, the review file.** Write R. It begins with exactly these three lines, then your findings as above:
```
VERDICT: ACCEPT WITH OBLIGATIONS
Reviewed tree: <H in full>
Reader: reviewer; model {MODEL}; <the UTC instant `date -u +%Y-%m-%dT%H:%M:%SZ` prints when you write the file>
```
Write `VERDICT: ACCEPT` if you have no FIX.

Then commit and push:
- `git add` that file alone.
- `git commit -m 'REVIEW-{BRANCH}-code: cold read of the host row at <the first twelve hex of H>' -m 'Proposer: reviewer {MODEL} runner-issue-N'`, with those twelve hex and N, the value of `$ISSUE`, written out in place. Inside single quotes nothing expands, and a trailer that keeps a `<` is refused.
- `git push origin HEAD:{BRANCH}`, never forced.

**Last:** remove `.read-scratch/`. Write nothing on `renavondata/jack` but that one commit.

**Report.** Your verdict and findings, each check's result and time, and the branch's head after your commit, or that no file was written. End with one line: `READ PASS <H>` or `READ FAIL <H>`.
