#!/bin/bash
# Counsel's file for the sovereign's opening paste of C2a-3 (BRIEF-C2a-3 §Order of acts step 2), to the design of
# ADVISER.md entries 327 to 337, as revised for counsel's pre-read of 26 November (entries 376 to 378).
# It runs on steel, as gfrmin, in tmux, in ~/git/jack-guy. It may be started before 2026-11-30T00:00:00Z: it waits
# for that instant itself, and may be left: it ends by itself with a `push` on main's log or a line that says where
# it stopped. It may be pasted again after a stop.
#   1. checks the push branch, entering nothing;
#   2. waits, replaying main's new commits as it waits, until the clock, the lane and the diary's timer allow;
#   3. enters his `fix` (skipped on a second paste, if it is the first `fix` that names C2a-prime);
#   4. replays what is left, merges main into the branch with his trailer, tests, and pushes with --opens C2a-3.
set -u
R=renavondata/jack; RR=renavondata/opencode-runner
H0=82ddc41bc6a12171729ddab1176bc0bdb7da10f4  # the head the opening note's part 1 records
HP=8bf69f53573828dc9e1d1ad83df393eceb8f2feb  # H', the new head of the note's part 4, named here by its hash once the reviewer had pushed (4 December, 22:52Z)
S=44273c2a53be1fd881ab2880132ac0e7543efe3c66285bbe63e8b1a324901fe0   # judge/status.py on the branch
SP=c4a5b44b8465f4be9cd4a5bbeb294cfd5c56a7397319e7f1c167853d7fd628a7  # SPEC.md as counsel's patch leaves it
T=96658263399ec7eeb815fc07210ce09b8e5ca3a4                           # the table's T
L=deabad5082b88e1332a9ed56d5ca8fcae06cadb5   # the last chain commit the reviewer's record holds
FLOOR=203                  # the commits the record held when the paste of 4 December began on steel; it only grows
END=1795996800             # 2026-11-30T00:00:00Z
DP=25                      # minutes the next tick must still lie ahead when the push verb starts (about 21 measured)
D=45                       # minutes the diary's next tick must lie ahead: about 39 measured on steel (opening note, part 2)
TRIES=3                    # attempts at the push, each after main moved, before it stops
FIX="C2a-prime: criterion 3 read unmet from 2026-11-17T13:32:51Z to its end — its test walked every ancestor of main, and a branch cut before the opening was merged after it (jack #1071); for C2a-3 the test reads main's own commits"
NB=opening-c2a-3; PB=opening-c2a-3-push
WT=~/git/worktrees/jack-guy/$PB
X=~/.cache/jack-c2a-3-open        # scratch: the replay's checkouts and files
die() { echo "Stopped: $*"; echo "Send counsel everything printed above before pasting anything again."; exit 1; }

# Guards, as his read's paste.
command -v pgrep > /dev/null || die "pgrep is not here, so this cannot tell whether another paste is running"
if pgrep -f '/\.cache/jack-paste(-read|-replay)?\.sh' > /dev/null; then die "another paste of counsel's is still running here"; fi
p=$(pgrep -f '/\.cache/jack-paste-open\.sh')    # a lone command in $(...) is exec'd: no fork of this script is counted
others=$(printf '%s\n' "$p" | grep -v -x -e "$$" -e '')
[ -z "$others" ] || die "another copy of this paste is running here (process $others)"
cd ~/git/jack-guy || die "there is no ~/git/jack-guy"
git switch -q main || die "cannot switch to main"
[ "$(gh api user --jq .login)" = gfrmin ] || die "gh is not signed in as gfrmin"
git pull -q --ff-only || die "main does not fast-forward"
[ -z "$(git status --porcelain)" ] || die "the tree is not clean"
git fetch -q origin main "$NB" || die "cannot fetch main and $NB"

# 1. The branch, before anything is entered.
# The new head H' of the opening note's part 4 (transcripts/C2a-3-TEST-FIX.md, his yes of 4 December): H0 and exactly two
# commits after it, the builder's one line and the reviewer's addendum. The branch must be at the hash this paste names,
# and that hash must be of that form; anything else is refused.
H=$(git rev-parse "origin/$NB")
[ "$H" = "$HP" ] || die "origin/$NB is at $H, and this paste names $HP; nothing was entered"
git show origin/main:transcripts/C2a-3-TEST-FIX.md > /dev/null 2>&1 || die "transcripts/C2a-3-TEST-FIX.md is not on main"
python3 - "$H0" "$H" <<'FORM' || die "$NB is not of the form the opening note's part 4 names (two commits after $H0); nothing was entered"
import re, subprocess, sys
H0, H = sys.argv[1:3]
g = lambda *a: subprocess.check_output(['git', *a])
cs = g('rev-list', '--reverse', '--parents', H0 + '..' + H).decode().split('\n')
cs = [c.split() for c in cs if c.strip()]
assert len(cs) == 2 and cs[0][1:] == [H0] and cs[1][1:] == [cs[0][0]], 'not two commits in a line on H0'
B, R = cs[0][0], cs[1][0]
party = lambda c: (g('log', '-1', '--format=%(trailers:key=Proposer,valueonly)', c).decode().split() or ['none'])[0]
assert party(B) == 'builder' and party(R) == 'reviewer', 'parties'
text = g('show', 'origin/main:transcripts/C2a-3-TEST-FIX.md').decode()
blocks = re.findall(r'(?s)```\n(.*?)\n```', text.split('## The change', 1)[1].split('## Paths', 1)[0])
assert len(blocks) == 2, 'the text does not quote two lines'
old, new = blocks
assert g('diff', '--name-only', H0, B).decode().split() == ['tests/test_status_third.py'], 'B touches another path'
d = [l for l in g('diff', '-U0', H0, B).decode().split('\n') if l[:1] in ('+', '-') and not l.startswith(('+++', '---'))]
assert d == ['-' + old, '+' + new], 'B is not the quoted line'
assert g('diff', '--summary', H0, B).strip() == b'', 'B changes a mode'
assert g('ls-tree', B, 'tests/test_status_third.py').decode().split('\t')[0] == '100644 blob 41b789804d0f55098570667b58d70d04e4553a29', 'B is not the file with the change at line 44'
assert g('diff', '--name-only', B, R).decode().split() == ['transcripts/REVIEW-C2a-3-code.md'], 'R touches another path'
fb, fr = g('show', B + ':transcripts/REVIEW-C2a-3-code.md'), g('show', R + ':transcripts/REVIEW-C2a-3-code.md')
assert fr.startswith(fb), 'R does not append'
add = fr[len(fb):].decode()
assert add.lstrip('\n').startswith('## Addendum, 4 December 2026: the test of V8 (transcripts/C2a-3-TEST-FIX.md)\n'), 'heading'
assert '\n- Addendum verdict: ACCEPT\n' in '\n' + add + ('' if add.endswith('\n') else '\n'), 'verdict line'
lines = fr.decode().split('\n')
assert lines[0] == 'VERDICT: ACCEPT' and sum(1 for l in lines if l.startswith('Evaluator: ')) == 1, 'head of the read'
assert subprocess.run(['git', 'diff', '--quiet', H0, H, '--', 'judge', 'kernel']).returncode == 0, 'judge or kernel changed'
print('   the new head: ' + H + ' = ' + H0[:8] + ' + ' + B[:8] + ' (builder) + ' + R[:8] + ' (reviewer)')
FORM
P=$(git rev-list --reverse origin/main.."$H" | head -1)
git log -1 --format=%s "$P" | grep -q '^push: C2a-3 opening' || die "the branch's first commit over main is not the opening patch"
[ -z "$(git rev-list --merges origin/main.."$H")" ] || die "the branch holds a merge before the opening's"
[ "$(git show "$H:SPEC.md" | sha256sum | cut -c1-64)" = "$SP" ] || die "the branch's SPEC.md is not the one his grant names"
[ "$(git show "$H:judge/scope.json" | python3 -c 'import json,sys; print(json.load(sys.stdin)["cap"])')" = 9100 ] || die "the branch's cap is not 9100"
[ "$(git show "$H:judge/status.py" | sha256sum | cut -c1-64)" = "$S" ] || die "the branch's evaluator is not the one the code read accepted"
git show "$H:pins/replay.py" | grep -qF "$S" || die "pins/replay.py does not hold the evaluator's hash"
git show "$H:transcripts/REVIEW-C2a-3-code.md" | head -1 | grep -qE '^VERDICT: ACCEPT( WITH OBLIGATIONS)?$' || die "the code read does not accept"
git show "$H:transcripts/REVIEW-C2a-3-code.md" | grep -qx "Evaluator: judge/status.py sha256 $S" || die "the code read names another evaluator"
echo "1. the branch: $NB at $H, of the form the opening note's part 4 records"

# The fixes that name C2a-prime on main's log, by the sovereign. Ours, first and alone: skip the `fix`. Any other: stop.
# main's log, read into a file and checked: no reading of the log takes an empty or failed read for an empty log.
mainlog() { git show origin/main:log.jsonl > "$X/main.jsonl" 2> /dev/null && [ -s "$X/main.jsonl" ] && \
  python3 -c 'import json, sys; [json.loads(l) for l in open(sys.argv[1])]' "$X/main.jsonl" 2> /dev/null; }
fixes() { mainlog || { echo unread; return; }; F="$FIX" python3 -c '
import json, os, sys
f = os.environ["F"]
xs = [e for e in map(json.loads, open(sys.argv[1])) if e["type"] == "decision" and e["proposer"] == "guy"
      and e["body"].get("kind") == "fix" and e["body"].get("subject", "").startswith("C2a-prime")]
print("none" if not xs else "ours" if len(xs) == 1 and xs[0]["body"]["subject"] == f else "other")' "$X/main.jsonl"; }

# The replay of main's first-parent chain after L, as the replay's template defines a chain commit: the evaluator on
# main twice and the table driver's `mark`, against the branch's evaluator once. Run at low priority.
# A paste stopped and pasted again keeps the commits an earlier paste replayed (4 December: 205 chain commits after L,
# about 49 hours at 858 s each, against 70 hours left in the window). A line of `done` is written only after its
# commit passed, and the replay of a commit depends only on that commit, the branch's evaluator at H, and the table's
# driver; so `done` is kept when the driver on main is still the one every paste has read (unchanged on main since
# 24 November), and only well-formed lines are kept. Otherwise it starts afresh, as before.
DRV=6011b34870fca690f16a23c3e7f0eab16335db5459052df568c0bc6c0a39cd2b
replay_setup() {
  local keep="$X.done.kept" n=0
  rm -f "$keep"
  if [ -s "$X/done" ] && [ "$(git show origin/main:transcripts/evidence/promotion-replay-c2a-3-driver.py | sha256sum | cut -c1-64)" = "$DRV" ]; then
    grep -E -x '[0-9a-f]{40}' "$X/done" > "$keep"; n=$(wc -l < "$keep")
  fi
  rm -rf "$X"; git worktree prune; mkdir -p "$X" || die "cannot make $X"
  git worktree add -q --detach "$X/old" origin/main && git worktree add -q --detach "$X/new" "$H" \
    && git worktree add -q --detach "$X/w" origin/main || die "cannot make the replay's checkouts"
  git show origin/main:transcripts/evidence/promotion-replay-c2a-3-driver.py > "$X/driver.py" || die "cannot read the table's driver"
  [ "$(sha256sum < "$X/driver.py" | cut -c1-64)" = "$DRV" ] || { rm -f "$keep"; n=0; }
  if [ -s "$keep" ]; then mv "$keep" "$X/done" || die "cannot keep the earlier replay"; else rm -f "$keep"; : > "$X/done" || die "cannot start the replay's record"; n=0; fi
  echo "   the replay: $n commits after L kept from an earlier paste"
}
replay_next() {  # replays the oldest chain commit after L not yet replayed; prints its line.
  # Returns 0 when one commit passed, 1 when caught up, 2 when main could not be fetched, 3 when a commit did not
  # pass, and 4 for anything else (a crash, a failed checkout, a mark that raises): only 1 lets the paste go on.
  git fetch -q origin main || return 2
  nice -n 19 python3 - "$X" "$T" "$L" <<'PY'
import ast, json, os, subprocess, sys
X, T, L = sys.argv[1:4]
src = open(os.path.join(X, 'driver.py')).read()
ns = {}
for node in ast.parse(src).body:
    if isinstance(node, ast.FunctionDef) and node.name in ('lines_from', 'mark'):
        exec(compile(ast.Module([node], []), 'driver.py', 'exec'), ns)
chain = subprocess.check_output(['git', 'rev-list', '--first-parent', '--reverse', T + '..origin/main']).decode().split()
done = set(open(os.path.join(X, 'done')).read().split())
if L not in chain:
    print('the record\'s last chain commit', L, 'is not on main\'s first-parent chain'); sys.exit(4)
todo = [c for c in chain[chain.index(L) + 1:] if c not in done]
if not todo:
    sys.exit(10)
c = todo[0]
ENV = {k: v for k, v in os.environ.items() if not k.startswith('GIT_')}
w = os.path.join(X, 'w')
subprocess.run(['git', '-c', 'core.autocrlf=false', '-c', 'core.eol=lf', '-C', w, 'checkout', '-q', '--detach', c], check=True, env=ENV)
ledger = open(os.path.join(w, 'log.jsonl'), 'rb').read().splitlines()
as_of, updated = json.loads(ledger[-1])['ts'], json.loads(ledger[0])['ts']
assert len(ledger) > 7181, c
ev = os.path.join(X, 'ev'); os.makedirs(ev, exist_ok=True)
run = {'path': '.github/workflows/tests.yml', 'event': 'push', 'head_branch': 'main', 'head_sha': c,
       'conclusion': 'success', 'updated_at': updated}
open(os.path.join(ev, 'run.json'), 'w').write(json.dumps(run))
open(os.path.join(ev, 'runs.json'), 'w').write('[]\n')
open(os.path.join(ev, 'acts.csv'), 'w').write('repo,time_hkt,class,kind,ref,note\n')
def run_with(evaluator, at):
    argv = ['python3', '-I', os.path.join(X, evaluator, 'judge', 'status.py'), '--subject', 'C2a', '--as-of', at,
            '--log', os.path.join(w, 'log.jsonl'), '--root', w, '--run', os.path.join(ev, 'run.json'),
            '--runs', os.path.join(ev, 'runs.json'), '--acts', os.path.join(ev, 'acts.csv')]
    r = subprocess.run(argv, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, env=ENV)
    return r.returncode, ns['lines_from'](r.stdout)
e1, R = run_with('old', as_of)
_, V = run_with('old', '2026-11-22T11:44:05Z')
expected = ns['mark'](c, R, V)
e3, new = run_with('new', as_of)
if (e3, new) != (e1, expected):
    print('FAILED', c, json.dumps({'exit': [e1, e3], 'expected': expected, 'printed': new}))
    sys.exit(3)
open(os.path.join(X, 'done'), 'a').write(c + '\n')
print('passed', c)
PY
  case $? in 0) return 0;; 10) return 1;; 3) return 3;; *) return 4;; esac
}

# The lane, as his read's paste reads it, and one more test: no resolution follows the last merge on main's log.
quiet_round() {
  local s c t=0
  [ "$(gh api "repos/$R/pulls?state=open&per_page=100" --jq 'map(select(.number!=125 and .number!=316 and .number!=562))|length')" = 0 ] || return 1
  [ "$(gh api "repos/$RR/issues?state=open&labels=run&per_page=100" --jq 'map(select(.pull_request==null and ((.created_at|fromdate) > (now-86400))))|length')" = 0 ] || return 1
  for s in queued in_progress requested waiting pending; do
    c=$(gh api "repos/$RR/actions/runs?status=$s&per_page=100" --jq '[.workflow_runs[]|select(.name=="repropose" or .name=="counsel-sign" or .name=="counsel" or .name=="opencode")]|length') || return 1
    t=$((t+c))
  done
  [ "$t" = 0 ] || return 1
  git fetch -q origin main || return 1
  mainlog || return 1
  python3 -c '
import json, sys
es = [json.loads(l) for l in open(sys.argv[1])]
last = max((i for i, e in enumerate(es) if e["type"] == "merge"), default=-1)
sys.exit(1 if any(e["type"] == "resolution" for e in es[last + 1:]) else 0)' "$X/main.jsonl"
}
# The diary's timer: both calendars present, and its next tick at least D minutes away.
# While the timer's service runs (about three seconds after each tick), systemd shows no next elapse, which once read
# as a stopped timer (4 December, 00:10Z, 02:10 IST: the paste stopped at the very tick it waited for). So an unreadable timer is
# read again four times, fifteen seconds apart, before it stops anything; any other answer is taken at once.
timer_round() {  # as timer_read, which it retries only on 2
  local i rc
  for i in 1 2 3 4 5; do
    timer_read "$@"; rc=$?
    [ "$rc" = 2 ] || return "$rc"
    [ "$i" = 5 ] || sleep 15
  done
  return 2
}
timer_read() {  # $1: minutes; 0: the next tick is at least that far; 1: nearer; 2: the timer cannot be read; 3: a calendar is missing
  local cal next
  cal=$(systemctl --user show jack-diary.timer -p TimersCalendar --value) || return 2
  printf '%s\n' "$cal" | grep -qF 'OnCalendar=*-*-* 00/3:20:00 UTC' || return 3   # the streams' calendar
  printf '%s\n' "$cal" | grep -qF 'OnCalendar=*-*-* *:10:00 UTC' || return 3       # the resolver's calendar
  if next=$(systemctl --user show jack-diary.timer -p NextElapseUSecRealtime --value --timestamp=unix 2> /dev/null); then
    next=${next#@}
    [ -n "$next" ] || return 2                       # an empty next elapse: the timer is stopped
  else
    next=""                                          # a systemd without --timestamp
  fi
  case "$next" in ''|*[!0-9]*)                       # read the time in UTC, which date parses
    next=$(TZ=UTC systemctl --user show jack-diary.timer -p NextElapseUSecRealtime --value) || return 2
    case "$next" in ''|n/a) return 2;; esac
    next=$(TZ=UTC date -d "$next" +%s 2> /dev/null) || return 2;;
  esac
  [ "$next" -ge $(( $(date +%s) + ${1:-$D} * 60 )) ]
}

# 2. The wait, replaying as it waits. It has no bound of its own: the brief's step 2 has it wait, and not stop, while
# what it waits for can still come, and from 30 November the date, the lane and a gap in the timer always can.
wait_clear() {  # $1: the step's number, for its lines; $2: what has been entered, for a stop
  local q=0 caught rc
  while :; do
    replay_next; rc=$?              # every round: a commit that lands while it waits is replayed as it waits
    [ "$rc" = 3 ] && die "a commit of main does not replay as the brief says; $2"
    [ "$rc" = 4 ] && die "the replay could not run; $2"
    caught=0; [ "$rc" = 1 ] && caught=1
    [ "$rc" = 2 ] && echo "$1. could not fetch main for the replay; trying again"
    r=$(log_pre); [ "$r" = ok ] || die "$r; $2"
    why=""
    if [ "$caught" != 1 ]; then why="replaying main"
    elif [ "$(date +%s)" -le "$END" ]; then why="before 2026-11-30T00:00Z"
    elif ! quiet_round; then why="the lane is busy"
    else timer_round; case $? in
      0) ;; 1) why="a tick of the timer is due within $D minutes";;
      2) die "the diary's timer cannot be read, or is stopped; $2";;
      *) die "the diary's timer does not show both its calendars: the streams may be paused, which is his to lift (BRIEF-C2a-3, Stop and report if); $2";;
    esac
    fi
    if [ -z "$why" ]; then q=$((q+1)); else q=0; fi
    [ "$q" -ge 3 ] && return 0        # each of the three rounds found the replay caught up
    echo "$1. waiting ($(date -u +%H:%MZ): ${why:-quiet round $q of 3}). You may leave this."
    sleep 30
  done
}
# The log's own preconditions (BRIEF-C2a-3 §Stop and report if): counsel's V8 once, with a seq the opening's will
# be above; no push after the stated end yet; no push inside C2a-prime's window (after seq 5564, before its veto of
# seq 7180). Prints "ok" or what fails.
log_pre() { mainlog || { echo "main's log could not be read"; return; }; python3 -c '
import json, sys, time
es = [json.loads(l) for l in open(sys.argv[1])]
v8 = [e for e in es if e["type"] == "forecast" and e["proposer"] == "counsel" and (e["body"].get("args") or {}).get("id") == "V8"]
late = [e["seq"] for e in es if e["type"] == "push" and e["ts"] > "2026-11-30T00:00:00Z"]
inside = [e["seq"] for e in es if e["type"] == "push" and 5564 < e["seq"] < 7180]
now = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
gone = len(v8) == 1 and now >= v8[0]["body"]["resolves_by"]
print("ok" if len(v8) == 1 and not gone and not late and not inside else
      "V8 is on the log %d times, not once" % len(v8) if len(v8) != 1 else
      "V8\x27s resolves_by (%s) has passed with no opening push: the brief ends this window, and the next is pre-stated afresh" % v8[0]["body"]["resolves_by"] if gone else
      "a push after the stated end is already on the log (seq %s)" % late if late else
      "a push lies inside C2a-prime\x27s window (seq %s)" % inside)' "$X/main.jsonl"; }
# The windows' fixes over the whole log, by the branch's evaluator, as the brief's §Stop and report if asks between the
# fix and the push: prints "ok" if it returns the seq of his fix, unverified nothing; otherwise what it returned.
fix_found() { mainlog && cp "$X/main.jsonl" "$X/log.jsonl" && (cd "$X/new" && python3 - "$X/log.jsonl" "$FIX" <<'PY'
import json, sys
sys.path.insert(0, '.')
import judge.status as st
es = [json.loads(l) for l in open(sys.argv[1])]
mine = [e["seq"] for e in es if e["type"] == "decision" and e["body"].get("kind") == "fix" and e["body"].get("subject") == sys.argv[2]]
unverified = []
got = st.window_fixes(es, '.', None, unverified)
print("ok" if len(mine) == 1 and mine[0] in got and not unverified else "window_fixes gave %s, unverified %s, for fix seq %s" % (sorted(got), unverified, mine))
PY
); }

# The record of replayed commits is about fifty hours of work, and replay_setup (above, as every paste has read it)
# handles it unguarded: it removes $X.done.kept first, copies the record there without checking the copy, and then
# removes the scratch. Counsel's three pre-reads of 4 December found three ways to lose the record so. The lines from
# here to the check after the call close them, and leave the replay code as it is.
ids() { tr -s ' \t\r\v\f\034-\037' '\n' 2> /dev/null < "$1" | grep -a -c -E -x '[0-9a-f]{40}'; }   # the commit ids a file holds, as the replay's Python reads them
# (a) A paste stopped inside replay_setup, between its removal of the scratch and its last line, leaves the record only
# in $X.done.kept, and the next replay_setup would remove that file first. Put it back before anything touches it.
[ -s "$X/done" ] || [ ! -s "$X.done.kept" ] || { mkdir -p "$X" && mv "$X.done.kept" "$X/done"; } || die "cannot restore the record a stopped paste left in $X.done.kept; nothing was entered"
# (b) Every paste copies the record aside before the call, at (e). The record only grows, so if it now holds fewer ids
# than a copy does, something was lost: stop, and touch nothing more.
r=$(ids "$X/done"); r=${r:-0}
for a in "$X".done.2*; do
  [ ! -e "$a" ] || [ "$r" -ge "$(ids "$a")" ] || die "the record holds fewer commits ($r) than the copy $a that an earlier paste left; nothing more is touched; nothing was entered"
done
# (c) The record held 203 commits when the paste of 4 December began on steel (that paste's own line: "203 commits
# after L kept"), and it only grows. Fewer now means it was lost or is not there, and a replay from L is longer than
# the window has left (217 commits at about 858 seconds each): stop, and let counsel find the record.
[ "$r" -ge "$FLOOR" ] || die "the record holds $r commits, and it held $FLOOR on 4 December; a replay from L would outlast the window, so nothing is replayed and the record is left as it is; nothing was entered"
# (d) replay_setup keeps the record only while the table's driver on main is the one every paste has read, and starts
# afresh otherwise. Afresh is longer than the window has left: stop instead, and leave the record as it is.
[ "$(git show origin/main:transcripts/evidence/promotion-replay-c2a-3-driver.py | sha256sum | cut -c1-64)" = "$DRV" ] || die "the table's driver on main is not the one the record was made with; the record is left as it is; nothing was entered"
# (e) replay_setup's own grep must be able to copy every id the record holds. Of a record this size with a NUL byte in
# it, it copies nothing; and it copies no id that a carriage return follows, that blanks pad, or that shares its line
# with another. If it would not copy them all, stop before anything is removed. Then copy the record aside.
b=0; aside=""
if [ -s "$X/done" ]; then
  b=$r
  [ "$(grep -E -x '[0-9a-f]{40}' "$X/done" | wc -l)" -eq "$b" ] || die "the record holds $b commits and replay_setup would keep fewer of them; the record is left as it is; nothing was entered"
  aside="$X.done.$(date -u +%Y%m%dT%H%M%SZ).$$"
  cp "$X/done" "$aside" || die "cannot copy the record aside; the record is left as it is; nothing was entered"
  sync "$aside" 2> /dev/null
fi
replay_setup
# (f) After the call the record must hold at least as many ids as it held; if not, put the copy back and stop.
if ! [ "$(ids "$X/done")" -ge "$b" ]; then
  cp "$aside" "$X/done" || die "replay_setup kept fewer commits than the record held ($b), and the record could NOT be put back: it is in $aside; nothing was entered"
  die "replay_setup kept fewer commits than the record held ($b); the record is put back as it was, and a copy is in $aside; nothing was entered"
fi
[ "$(log_pre)" = ok ] || die "$(log_pre); nothing was entered"
wait_clear 2 "nothing was entered"
git pull -q --ff-only || die "main does not fast-forward; nothing was entered"
[ "$(log_pre)" = ok ] || die "$(log_pre); nothing was entered"

# 3. The fix.
case "$(fixes)" in
  ours) echo "3. skipped: his fix is already on main";;
  other) die "another fix names C2a-prime on main's log; the brief sends that to counsel and to him";;
  none) tools/jack decision fix "$FIX" || die "the fix was refused"
        git pull -q --ff-only || die "main does not fast-forward after the fix"
        [ "$(fixes)" = ours ] || die "the fix is not on main as entered"
        echo "3. entered: the fix";;
  *) die "the log's fixes could not be read; nothing was entered";;
esac
r=$(fix_found) || die "window_fixes could not run; the fix stands and nothing was pushed"
[ "$r" = ok ] || die "$r: the question goes to him (BRIEF-C2a-3, Stop and report if); the fix stands and nothing was pushed"
echo "3. window_fixes over the whole log returns his fix"

# 4. Replay what is left, merge, test, push; again if main moves, up to TRIES times.
tries=0; again=0
while :; do
  if [ "$tries" -gt 0 ] || [ "$again" = 1 ]; then   # a retry, or a slot spent on the replay, waits as the first push did
    wait_clear 4 "the fix stands and nothing was pushed"
  fi
  again=0
  # His main brought up to origin/main, and every commit on it replayed; again if main moved meanwhile, so that the
  # merge takes only replayed commits and the verb finds HEAD equal to origin/main.
  while :; do
    git pull -q --ff-only || die "main does not fast-forward; the fix stands and nothing was pushed"
    while :; do replay_next; rc=$?; [ "$rc" = 1 ] && break; [ "$rc" = 3 ] && die "a commit of main does not replay after the fix; the fix stands and nothing was pushed"; [ "$rc" = 4 ] && die "the replay could not run after the fix; the fix stands and nothing was pushed"; [ "$rc" = 2 ] && sleep 30; done
    git fetch -q origin main || die "cannot fetch main; the fix stands and nothing was pushed"
    [ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] && break
  done
  rm -rf "$WT"; git worktree prune; git branch -q -D "$PB" 2>/dev/null
  git worktree add -q -B "$PB" "$WT" "$H" || die "cannot make the push's worktree; the fix stands and nothing was pushed"
  if ! git -C "$WT" merge -q --no-ff "$(git rev-parse HEAD)" -m "Merge main into $NB for C2a-3's opening" -m "Proposer: guy guy-master"; then
    [ "$(git -C "$WT" diff --name-only --diff-filter=U)" = pins/pins.py ] || die "the merge conflicts beyond pins/pins.py; the fix stands and nothing was pushed"
    python3 - "$WT" <<'PY' || die "the conflict in pins/pins.py is not the EXPECTED line alone; the fix stands and nothing was pushed"
import ast, re, sys
p = sys.argv[1] + '/pins/pins.py'; t = open(p).read()
m = re.fullmatch(r'(?s)(.*?)<<<<<<< [^\n]*\nEXPECTED = \d+\n=======\nEXPECTED = \d+\n>>>>>>> [^\n]*\n(.*)', t)
assert m and '<<<<<<<' not in m.group(2)
body = m.group(1) + 'EXPECTED = 0\n' + m.group(2)
n = sum(1 for x in ast.walk(ast.parse(body)) if isinstance(x, ast.Call) and getattr(x.func, 'id', '') == 'Pin')
open(p, 'w').write(body.replace('EXPECTED = 0\n', 'EXPECTED = %d\n' % n, 1))
print('EXPECTED set to', n)
PY
    git -C "$WT" add pins/pins.py && git -C "$WT" commit -q --cleanup=strip -m "Merge main into $NB for C2a-3's opening" -m "Proposer: guy guy-master" || die "cannot commit the merge"
    git -C "$WT" log -1 --format=%B | grep -qx 'Proposer: guy guy-master' || die "the merge commit lacks his trailer"
  fi
  # The opening note's tests at the merged head.
  [ "$(cd "$WT" && python3 -c 'import json,subprocess; from judge.judge import counted_lines; s=json.load(open("judge/scope.json")); print(counted_lines(".", subprocess.check_output(["git","rev-parse","HEAD"]).decode().strip(), s["counted"]) <= 9100)')" = True ] \
    || die "the merged head holds more than 9100 counted lines; the fix stands and nothing was pushed"
  [ "$(sha256sum < "$WT/judge/status.py" | cut -c1-64)" = "$S" ] || die "the merged evaluator is not the one the code read accepted"
  grep -qF "$S" "$WT/pins/replay.py" || die "the merged pins/replay.py does not hold the evaluator's hash"
  grep -qx "Evaluator: judge/status.py sha256 $S" "$WT/transcripts/REVIEW-C2a-3-code.md" || die "the merged code read names another evaluator"
  # Each commit's Proposer party against its paths (the opening note's second record): counsel's patch first, with
  # SPEC.md and judge/scope.json alone; the builder's under judge/status.py and tests/; the reviewer's among the
  # reviewer's paths in judge/scope.json; and the merge, his.
  (cd "$WT" && python3 - "$P" <<'PARTIES') || die "a commit of the branch is outside its party's paths; the fix stands and nothing was pushed"
import json, subprocess, sys
P = sys.argv[1]
g = lambda *a: subprocess.check_output(['git', *a]).decode()
reviewer = json.loads(open('judge/scope.json').read())['parties']['reviewer']
for c in g('rev-list', '--reverse', 'origin/main..HEAD').split():
    party = (g('log', '-1', '--format=%(trailers:key=Proposer,valueonly)', c).split() or ['none'])[0]
    merge = len(g('rev-list', '--parents', '-n', '1', c).split()) > 2
    paths = set(g('diff-tree', '--no-commit-id', '--name-only', '-r', '--no-renames', c).split()) if not merge else set()
    if c == P:
        ok = party == 'counsel' and paths == {'SPEC.md', 'judge/scope.json'}
    elif merge:
        ok = party == 'guy'
    elif party == 'builder':
        ok = all(p == 'judge/status.py' or p.startswith('tests/') for p in paths)
    elif party == 'reviewer':
        ok = all(any(p == r or p.startswith(r) for r in reviewer) for p in paths)
    else:
        ok = False
    print(c[:8], party, 'merge' if merge else ' '.join(sorted(paths)), 'ok' if ok else 'OUTSIDE')
    if not ok:
        sys.exit(1)
PARTIES
  [ "$(log_pre)" = ok ] || die "$(log_pre); the fix stands and nothing was pushed"
  # The replay after the fix may have taken the slot: the push verb itself needs about 21 minutes on steel (its
  # reading of the log, the_check, selfcheck), so the next tick must still be DP minutes away, or it waits again.
  timer_round "$DP"; case $? in
    0) ;;
    1) echo "4. the timer's slot was spent on the replay; waiting again"; again=1; continue;;
    *) die "the diary's timer cannot be read, or does not show both its calendars; the fix stands and nothing was pushed";;
  esac
  before=$(git rev-parse HEAD)      # his main, which the merge took and the verb compares with origin/main
  tools/jack push "$PB" --opens C2a-3 --review "$WT/transcripts/REVIEW-C2a-3-code.md" 2>&1 | tee "$X/push.out"
  [ "${PIPESTATUS[0]}" = 0 ] && break
  git fetch -q origin main || die "cannot fetch main after a refused push; the fix stands and nothing was pushed"
  # A retry only for a refusal that a moved main causes: the verb's own words for it, and main moved.
  grep -qE 'main is not up to date|does not contain origin/main|not a fast-forward' "$X/push.out" && [ "$(git rev-parse origin/main)" != "$before" ] \
    || die "the push was refused for another reason than a moved main (BRIEF-C2a-3, Stop and report if); the fix stands and nothing was pushed"
  tries=$((tries+1)); [ "$tries" -ge "$TRIES" ] && die "the push was refused $TRIES times as main moved; the fix stands and nothing was pushed"
  echo "4. the push was refused; main has moved; again ($tries of $TRIES)"
done
git pull -q --ff-only
echo
echo "Done: C2a-3 is open. Its push is on main's log."
