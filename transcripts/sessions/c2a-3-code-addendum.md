model: {MODEL}
key: ~/.ssh/jack-reviewer
branch: {BRANCH}

# reviewer: read the one-line test change on `opening-c2a-3` and, on a pass, append the addendum to the code read (transcripts/C2a-3-TEST-FIX.md)

You are a **reader** and, on a pass, the **reviewer** (`JACK_KEY=~/.ssh/jack-reviewer`, party `reviewer`), in the worktree `~/git/worktrees/jack/{BRANCH}` on branch `{BRANCH}`, cut from `origin/main` now. Do not read `~/git/jack` or anything outside this worktree; never `Read` or `Glob` a path outside it. Name no path outside the worktree in any command, `/tmp` included. Your scratch directory is `.review/` at the top of the worktree. Never `git add` that directory. Do not set `TMPDIR`, `TEMP` or `TMP`. Never edit `log.jsonl`.

**The push branch.** You run no `tools/jack` verb and open no pull request. You change no file of the code, its tests or its pins. On a pass you append one section to `transcripts/REVIEW-C2a-3-code.md`, in one commit, and publish it with `git push -q origin HEAD:opening-c2a-3`. You push nothing else, and never with force. If that push fails, stop and report git's message; do not pull, merge or rebase.

**Quoting.** On this runner, double quotes in code copied from a prompt have reached bash as a literal `\"` (runners #1144 to #1146). Put no double quote in any shell command you copy from here.

**The scripts.** Two steps below name a script. The scripts are at the end of this prompt, under **Scripts**, each between two `~~~` lines. Run a script as one command, exactly as written there, from its line `python3 - <<'PY'` to its closing line `PY`, with nothing before those lines. They hold no double quote and no backslash. Write no script of your own for those steps.

**The clock.** Step 1 writes the session's start, in seconds, to `.review/start`. The job stops at 180 minutes; a single command at 15 unless you start it with `nohup` in the background and poll its output file in calls of at most ten minutes.

**Before anything else.** If any check fails, stop, report which, and change nothing.
1. If `.review/` exists, stop. Otherwise `mkdir .review && date -u +%s > .review/start`.
2. `git fetch -q origin main opening-c2a-3` (once more if it fails). `git status --porcelain --untracked-files=normal` must print `?? .review/` and nothing else. Then `git reset -q --hard origin/opening-c2a-3`.
3. `git rev-list 82ddc41bc6a12171729ddab1176bc0bdb7da10f4..HEAD` must print exactly one commit, B. `git log -1 --format=%P B` must print `82ddc41bc6a12171729ddab1176bc0bdb7da10f4`. `git log -1 --format='%(trailers:key=Proposer,valueonly)' B` must print one line that is not blank (git may print an empty line after it). Its first field must be exactly `builder`, at least two more fields must follow, and it must hold no `<` and no `{`.
4. The builder's whole diff, which must be the text's one line, at line 44, and nothing else:
   - `git ls-tree B tests/test_status_third.py` must print `100644 blob 41b789804d0f55098570667b58d70d04e4553a29`, then a tab and the path. That blob is the file at `82ddc41b` with the text's change at line 44 and nowhere else.
   - `git diff --stat 82ddc41bc6a12171729ddab1176bc0bdb7da10f4 B` must name `tests/test_status_third.py` alone, one insertion and one deletion.
   - `git diff --summary 82ddc41bc6a12171729ddab1176bc0bdb7da10f4 B` must print nothing: no mode change, no rename, no file made or removed.
   - `git diff -U0 82ddc41bc6a12171729ddab1176bc0bdb7da10f4 B` must show, after its header lines, exactly one hunk, whose header begins `@@ -44 +44 @@`, with one removed line and one added line. They must be exactly the old and new lines that `transcripts/C2a-3-TEST-FIX.md` on `main` quotes under **The change**, byte for byte. Do not compare them by eye: run **script 1**, with HEAD at B. It must print `one hunk at line 44, and the two lines are the text's: True`.
5. `git diff --quiet 82ddc41bc6a12171729ddab1176bc0bdb7da10f4 B -- judge kernel` must succeed, and `sha256sum judge/status.py` must give `44273c2a53be1fd881ab2880132ac0e7543efe3c66285bbe63e8b1a324901fe0`.

**The text you read against** is `transcripts/C2a-3-TEST-FIX.md` on `main`. Read it whole, and `transcripts/REVIEW-C2a-3-code.md` on this branch.

**The checks, at a scratch merge.** Record `git rev-parse origin/main` as M. On this branch, at B, run `git merge --no-commit --no-ff origin/main`. The only conflict should be `pins/pins.py`'s `EXPECTED` line; any other conflict is a failure. Set `EXPECTED` to the count of `Pin(` calls in the merged `pins/pins.py`: run **script 2**, which must print `EXPECTED set to` and the count, and note the count. If it fails, that is a failure: run `git merge --abort` and `git reset -q --hard` B, and report. Then run these three. (a) and (b) each take long: start each with `nohup` in the background, in the same shell line as its `ulimit`, with its output going to a file under `.review/`, and poll that file in calls of at most ten minutes until the process has ended. Run (a) and (b) one after the other, not together.
- (a) `ulimit -v 4194304 && python3 -m unittest discover -s tests -t .`: the last line of its output must begin `OK` (it may read `OK (skipped=1)`);
- (b) `ulimit -v 4194304 && python3 pins/run.py`: on its last line every count but `KILLED` must be 0;
- (c) in the foreground, `python3 tools/count_kernel.py; echo exit=$?`: the last line must be `exit=0`. Note the total it prints.
Then `git merge --abort` and `git reset -q --hard` B. `git status --porcelain --untracked-files=normal` must print `?? .review/` alone, and `git rev-parse HEAD` must print B.

**On a pass** (every check above holds): append to `transcripts/REVIEW-C2a-3-code.md`, with a script of your own that keeps every existing byte and adds at the end one blank line and then this section, filled in:

```
## Addendum, 4 December 2026: the test of V8 (transcripts/C2a-3-TEST-FIX.md)

- Builder's commit: <B>, parent 82ddc41bc6a12171729ddab1176bc0bdb7da10f4; tests/test_status_third.py, one line, as the text's The change quotes.
- Acceptance 1: git diff 82ddc41bc6a12171729ddab1176bc0bdb7da10f4 <B> is that one line of tests/test_status_third.py and nothing else (stat: one file, one insertion, one deletion; summary: empty; one hunk, at line 44; the file's blob 41b789804d0f55098570667b58d70d04e4553a29, mode 100644; the removed and added lines equal the text's, byte for byte). Holds.
- judge/ and kernel/ unchanged from 82ddc41b; judge/status.py sha256 44273c2a53be1fd881ab2880132ac0e7543efe3c66285bbe63e8b1a324901fe0.
- Acceptance 2: at a scratch merge of origin/main <M> with EXPECTED <the count>: unittest <the Ran line> OK; pins <the last line>; kernel total <the total>. Holds.
- Reader: reviewer; model {MODEL}; <date -u +%Y-%m-%dT%H:%M:%SZ>
- Addendum verdict: ACCEPT
```

The first line of the file must still be `VERDICT: ACCEPT`, and `grep -cx 'Evaluator: judge/status.py sha256 44273c2a53be1fd881ab2880132ac0e7543efe3c66285bbe63e8b1a324901fe0' transcripts/REVIEW-C2a-3-code.md` must print 1. Commit that file alone:
- Write the subject `REVIEW-C2a-3-code.md: addendum for the test of V8` into `.review/text`, run `git add transcripts/REVIEW-C2a-3-code.md`, then `I=${ISSUE:-{BRANCH}}; { cat .review/text; printf '\n\nProposer: reviewer {MODEL} runner-issue-%s\n' $I; } > .review/msg && git commit -q -F .review/msg`.
- `git log -1 --format=%P` must print B.
- `git log -1 --format='%(trailers:key=Proposer,valueonly)'` must print one line that is not blank (git may print an empty line after it): its first field `reviewer`, then at least two more fields, with no `<` and no `{` in it.
- `git show --stat --format= HEAD` must name that file alone.
- `git diff --numstat B HEAD` must print one line: a count of added lines, then `0`, then `transcripts/REVIEW-C2a-3-code.md`. No existing line may be removed or changed.
- With a script of your own, check that the bytes of `git show B:transcripts/REVIEW-C2a-3-code.md` are a prefix of the file's bytes now: the addendum is at the end, not in the middle.

Publish: `git push -q origin HEAD:opening-c2a-3`. Your runner issue is closed by the runner when the session ends. Say in your report if it is not.

**On a fail:** append nothing, push nothing, and report each failing check with its output.

**Report.** Give B, M, each check's result and elapsed time, and your commit's hash. End with one line: `PUSHED <hash>` or `FAILED: <reason>`.

## Scripts

**Script 1: the builder's diff, with HEAD at B.**

~~~
python3 - <<'PY'
import subprocess
g = lambda *a: subprocess.check_output(['git', *a]).decode()
text = g('show', 'origin/main:transcripts/C2a-3-TEST-FIX.md')
nl = chr(10)
fence = chr(96) * 3
part = text.split('## The change', 1)[1].split('## Paths', 1)[0].split(nl)
marks = [i for i, l in enumerate(part) if l == fence]
assert len(marks) == 4 and marks[1] == marks[0] + 2 and marks[3] == marks[2] + 2, 'the text does not quote two single lines'
old, new = part[marks[0] + 1], part[marks[2] + 1]
diff = g('diff', '-U0', '82ddc41bc6a12171729ddab1176bc0bdb7da10f4', 'HEAD').split(nl)
hunks = [l for l in diff if l.startswith('@@')]
changed = [l for l in diff if l[:1] in ('+', '-') and not l.startswith(('+++', '---'))]
ok = len(hunks) == 1 and hunks[0].startswith('@@ -44 +44 @@') and changed == ['-' + old, '+' + new]
print('one hunk at line 44, and the two lines are the text' + chr(39) + 's:', ok)
PY
~~~

**Script 2: `EXPECTED`, at the scratch merge.**

~~~
python3 - <<'PY'
import ast
p = 'pins/pins.py'
nl = chr(10)
lines = open(p, encoding='utf-8').read().split(nl)
a = [i for i, l in enumerate(lines) if l.startswith('<<<<<<< ')]
b = [i for i, l in enumerate(lines) if l == '=======']
c = [i for i, l in enumerate(lines) if l.startswith('>>>>>>> ')]
assert len(a) == len(b) == len(c) == 1 and b[0] == a[0] + 2 and c[0] == a[0] + 4, 'the conflict is not one line against one line'
ok = lambda s: s.startswith('EXPECTED = ') and s[len('EXPECTED = '):].isdigit()
assert ok(lines[a[0] + 1]) and ok(lines[a[0] + 3]), 'the conflict is not the EXPECTED line alone'
body = lines[:a[0]] + ['EXPECTED = 0'] + lines[c[0] + 1:]
n = sum(1 for x in ast.walk(ast.parse(nl.join(body))) if isinstance(x, ast.Call) and getattr(x.func, 'id', '') == 'Pin')
body[a[0]] = 'EXPECTED = ' + str(n)
open(p, 'w', encoding='utf-8').write(nl.join(body))
print('EXPECTED set to', n)
PY
~~~
