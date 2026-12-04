model: {MODEL}
key: ~/.ssh/jack-builder
branch: {BRANCH}

# builder: make the one-line test change on `opening-c2a-3` that `transcripts/C2a-3-TEST-FIX.md` specifies (renavondata/jack)

You are the **builder** (`JACK_KEY=~/.ssh/jack-builder`, party `builder`), in the worktree `~/git/worktrees/jack/{BRANCH}` on branch `{BRANCH}`, cut from `origin/main` now. Do not read `~/git/jack` or anything outside this worktree; never `Read` or `Glob` a path outside it. Name no path outside the worktree in any command, `/tmp` included. Your scratch directory is `.build/` at the top of the worktree. Never `git add` that directory. Do not set `TMPDIR`, `TEMP` or `TMP`. Never edit `log.jsonl`.

**The push branch.** `opening-c2a-3` is the sovereign's published branch. He applies it to `main` with `jack push`. You run no `tools/jack` verb, open no pull request, and publish one commit with `git push -q origin HEAD:opening-c2a-3`. You push nothing else, and never with force. If that push fails, stop and report git's message; do not pull, merge or rebase.

**Quoting.** On this runner, double quotes in code copied from a prompt have reached bash as a literal `\"` (runners #1144 to #1146). Put no double quote in any shell command you copy from here.

**The scripts.** Three steps below name a script. The scripts are at the end of this prompt, under **Scripts**, each between two `~~~` lines. Run a script as one command, exactly as written there, from its line `python3 - <<'PY'` to its closing line `PY`, with nothing before those lines. They hold no double quote and no backslash. Write no script of your own for those steps.

**Before anything else.** If any check fails, stop, report which, and change nothing.
1. If `.build/` exists, stop. Otherwise `mkdir .build && date -u +%s > .build/start`. (Git does not list an empty directory, so the file is what makes the next check's line appear.)
2. `git fetch -q origin main opening-c2a-3` (once more if it fails). `git status --porcelain --untracked-files=normal` must print `?? .build/` and nothing else.
3. `git rev-parse origin/opening-c2a-3` must print `82ddc41bc6a12171729ddab1176bc0bdb7da10f4`. Then `git reset -q --hard origin/opening-c2a-3`.
4. `git cat-file -e origin/main:transcripts/C2a-3-TEST-FIX.md` must succeed: if the text is not on `main`, stop. Then `git show origin/main:transcripts/C2a-3-TEST-FIX.md | sha256sum`; keep the 64 hex digits as T.
5. **His read.** `main`'s log must hold a `decision` entry whose `proposer` is `guy`, whose `body` has `kind` equal to `grant`, and whose `body`'s `subject` contains `read transcripts/C2a-3-TEST-FIX.md at sha256 ` followed by T. The kind and the subject are inside the entry's `body`. Run **script 1**. It prints each such entry's `seq` and `ts`, and then `found` or `none`. If it ends `none`, or fails, stop.
6. `sha256sum judge/status.py` must give `44273c2a53be1fd881ab2880132ac0e7543efe3c66285bbe63e8b1a324901fe0`. `sed -n 44p tests/test_status_third.py` must print the old line that the text's **The change** quotes.

**The text you build to** is `transcripts/C2a-3-TEST-FIX.md` on `main`. Read it whole. Build its **The change** and nothing else.

**The clock.** The job stops at 180 minutes, and a single command at 15. Each test run below takes about ten minutes: start it with `nohup` in the background, in the same shell line as its `ulimit`, with its output in a file under `.build/`, and poll that file in calls of at most ten minutes until the process has ended.

**What you do.**
- Replace line 44 of `tests/test_status_third.py` by the new line the text quotes: run **script 2**. It takes the old and the new line from the text on `main`, checks that line 44 is the old line exactly, and writes the new line in its place. It must print `line 44 replaced`. Then `python3 -m py_compile tests/test_status_third.py`.
- `git diff --stat` must name that file alone, one insertion and one deletion. `git diff` must show the old line removed and the new line added, and nothing else. `git hash-object tests/test_status_third.py` must print `41b789804d0f55098570667b58d70d04e4553a29`: that is the file with the text's change at line 44 and nowhere else.
- Run `ulimit -v 4194304 && python3 -m unittest tests.test_status_third` on this tree, as **The clock** says. The last line of its output must begin `OK`.
- **Commit** that file alone. Write the subject `C2a-3: test_change_1_window_and_acts drops every V8 (transcripts/C2a-3-TEST-FIX.md)` into `.build/text`. Then run `git add tests/test_status_third.py` and `I=${ISSUE:-{BRANCH}}; { cat .build/text; printf '\n\nProposer: builder {MODEL} runner-issue-%s\n' $I; } > .build/msg && git commit -q -F .build/msg`. Keep `git rev-parse HEAD` as B.
- **Check the commit.**
  - `git log --format=%P -1` must print `82ddc41bc6a12171729ddab1176bc0bdb7da10f4`.
  - `git log -1 --format='%(trailers:key=Proposer,valueonly)'` must print one line that is not blank (git may print an empty line after it): its first field `builder`, then at least two more fields, with no `<` and no `{` in it.
  - `git ls-tree HEAD tests/test_status_third.py` must print `100644 blob 41b789804d0f55098570667b58d70d04e4553a29`, then a tab and the path.
  - `git show --stat --format= HEAD` must name `tests/test_status_third.py` alone.
  - `git status --porcelain --untracked-files=normal` must print `?? .build/` alone.
- **At a scratch merge**, which you do not keep:
  - Run `git merge --no-commit --no-ff origin/main`.
  - The only conflict should be `pins/pins.py`'s `EXPECTED` line. If any other file conflicts, run `git merge --abort` and `git reset -q --hard` B, then stop and report.
  - Resolve the conflict: run **script 3**, which sets `EXPECTED` to the count of `Pin(` calls in the merged `pins/pins.py`. It must print `EXPECTED set to` and the count. If it fails, run `git merge --abort` and `git reset -q --hard` B, then stop and report.
  - Run `ulimit -v 4194304 && python3 -m unittest tests.test_status_third` as **The clock** says. The last line of its output must begin `OK`.
  - Then run `git merge --abort` and `git reset -q --hard` B. `git rev-parse HEAD` must print B, and `git status --porcelain --untracked-files=normal` must print `?? .build/` alone.
- **Publish** with `git push -q origin HEAD:opening-c2a-3`.
- Your runner issue is closed by the runner when the session ends. Say in your report if it is not.

**What you do not do.** Change no other path or line. Run no full test suite and no pins: the reviewer runs them next.

**Report.** Give T and his grant's `seq`; your commit's hash and `git show --stat` for it; each test's result. End with one line: `PUSHED <hash>` or `STOPPED: <reason>`.

## Scripts

**Script 1: his read.**

~~~
python3 - <<'PY'
import hashlib, json, subprocess
text = subprocess.check_output(['git', 'show', 'origin/main:transcripts/C2a-3-TEST-FIX.md'])
want = 'read transcripts/C2a-3-TEST-FIX.md at sha256 ' + hashlib.sha256(text).hexdigest()
log = subprocess.check_output(['git', 'show', 'origin/main:log.jsonl']).decode()
entries = [json.loads(line) for line in log.splitlines() if line.strip()]
found = [e for e in entries if e['type'] == 'decision' and e['proposer'] == 'guy' and e['body'].get('kind') == 'grant' and want in str(e['body'].get('subject', ''))]
for e in found:
    print(e['seq'], e['ts'])
print('found' if found else 'none')
PY
~~~

**Script 2: the change.**

~~~
python3 - <<'PY'
import subprocess
text = subprocess.check_output(['git', 'show', 'origin/main:transcripts/C2a-3-TEST-FIX.md']).decode()
nl = chr(10)
fence = chr(96) * 3
part = text.split('## The change', 1)[1].split('## Paths', 1)[0].split(nl)
marks = [i for i, l in enumerate(part) if l == fence]
assert len(marks) == 4 and marks[1] == marks[0] + 2 and marks[3] == marks[2] + 2, 'the text does not quote two single lines'
old, new = part[marks[0] + 1], part[marks[2] + 1]
p = 'tests/test_status_third.py'
lines = open(p, encoding='utf-8').read().split(nl)
assert lines[43] == old, 'line 44 is not the old line'
lines[43] = new
open(p, 'w', encoding='utf-8').write(nl.join(lines))
print('line 44 replaced')
PY
~~~

**Script 3: `EXPECTED`, at the scratch merge.**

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
