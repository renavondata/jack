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
   - Does S1's script refuse unless the label's sender and the issue's opener are each listed in `~/.config/jack/filers`, both read from the event through `env:`?
   - Does it refuse an issue whose `lastEditedAt` is not null?
   - Does it take the prompt from the payload, through `env:`?
   - Does it refuse a `key:` that is not its own user's?
   - Does `repropose.yml`'s script run only when its actor is listed in `~/.config/jack/filers`, with its fallback filing as a second job on the `lane` runner?
   - Do `diary.yml` and `herald.sh` act as the filer App?
   - Does any `${{ … }}` of the event reach a `run:` other than through `env:`? That is a BLOCK.
2. **Q §1: the installer.**
   - Does it place in each home only what its row names?
   - Does it move the keys and check their hashes, and leave his key and login in `g`'s home alone?
   - Does it refuse a staged file that Q §1 does not name, a missing one, a running `Runner.Worker`, and a local branch of `g`'s checkout ahead of `origin`?
   - Does `--root` mode touch nothing outside its root?
   - Does the check report each item that Q §1 says it checks?
3. **The hand.** Does each workflow differ from the runner's file at `b2f8fdaa…` only by what Q §1 and §2 order? A change that they do not order is a BLOCK.
4. **Do the checks hold?** Run B's checks (a) to (h) yourself, one at a time and never two at once, each under `nohup` with output under `.read-scratch/` in place of `.review-logs/`, polled in calls of at most ten minutes. In (g), `.read-scratch/` stands for `.review-logs/`. Leave the tree as you found it after each, and check that with `cmp` where B does. Report each check's result and time, and (h)'s read in full.
5. **The live read.** Is the `lastEditedAt` that (h) printed for an unedited issue null? If it is not, Q §2's test refuses every issue, which is a BLOCK.
6. **The tests and the pin.** Do they show what Q §3 says they show, and not something easier?
7. **Anything else.** Is anything in this request wrong, or does it lead you?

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
