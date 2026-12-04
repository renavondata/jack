#!/bin/bash
# Counsel's file for a replay-only paste before C2a-3's opening (ADVISER.md entries 482 to 484, 4 December 2026).
# It brings the opening paste's replay record up to date. To do that it switches his clone to main and fast-forwards it,
# and removes and remakes the opening paste's scratch directory ~/.cache/jack-c2a-3-open with the replay's three
# checkouts, keeping the record (the scratch's other files, which the opening paste writes afresh, go). Each paste
# that finds a record also leaves a copy of it beside the scratch, ~/.cache/jack-c2a-3-open.done.<UTC stamp>.<pid>, and
# does not remove it. It does nothing else: it enters nothing on jack's log, runs no tools/jack verb, makes no commit,
# pushes nothing and calls no gh. The opening paste keeps the record and replays only what main gained after it.
# It runs on steel, as gfrmin, in tmux, in ~/git/jack-guy. It may be left; it ends by itself when every commit of main
# is replayed. It may be stopped with Ctrl-C in its own window at any time: every commit that passed stays in the
# record. It will not start a replay from L: if the record holds fewer commits than it held on 4 December, it stops.
# The replay code below, from "The replay of main's first-parent chain" to the end of replay_next, is the opening
# paste's own (c2a-3-open.sh at agent/pastes 8b3d2221), byte for byte.
set -u
H0=82ddc41bc6a12171729ddab1176bc0bdb7da10f4  # the head the opening note's part 1 records
S=44273c2a53be1fd881ab2880132ac0e7543efe3c66285bbe63e8b1a324901fe0   # judge/status.py on the branch
T=96658263399ec7eeb815fc07210ce09b8e5ca3a4                           # the table's T
L=deabad5082b88e1332a9ed56d5ca8fcae06cadb5   # the last chain commit the reviewer's record holds
FLOOR=203                  # the commits the record held when the paste of 4 December began on steel; it only grows
NB=opening-c2a-3
X=~/.cache/jack-c2a-3-open        # scratch: the replay's checkouts and files, the opening paste's own
die() { echo "Stopped: $*"; echo "Send counsel everything printed above before pasting anything again."; exit 1; }

# Guards: no reading or opening paste of counsel's may be running, since they use this clone and this scratch, and no
# second copy of this one.
command -v pgrep > /dev/null || die "pgrep is not here, so this cannot tell whether another paste is running"
if pgrep -f '/\.cache/jack-paste(-read|-open)?\.sh' > /dev/null; then die "another paste of counsel's is still running here"; fi
p=$(pgrep -f '/\.cache/jack-paste-replay\.sh')    # a lone command in $(...) is exec'd: no fork of this script is counted
others=$(printf '%s\n' "$p" | grep -v -x -e "$$" -e '')
[ -z "$others" ] || die "another copy of this paste is running here (process $others)"
cd ~/git/jack-guy || die "there is no ~/git/jack-guy"
git switch -q main || die "cannot switch to main"
git pull -q --ff-only || die "main does not fast-forward"
[ -z "$(git status --porcelain)" ] || die "the tree is not clean"
git fetch -q origin main "$NB" || die "cannot fetch main and $NB"

# The evaluator the replay runs against is the branch's at H0. The opening paste will run against the branch's new head,
# so the record is only worth keeping if that head still descends from H0 with judge/ and kernel/ unchanged.
H=$H0
git cat-file -e "$H^{commit}" 2> /dev/null || die "$H0 is not in this clone"
[ "$(git show "$H:judge/status.py" | sha256sum | cut -c1-64)" = "$S" ] || die "the evaluator at $H0 is not the one the code read accepted"
git merge-base --is-ancestor "$H" "origin/$NB" || die "origin/$NB does not descend from $H0"
git diff --quiet "$H" "origin/$NB" -- judge kernel || die "judge/ or kernel/ on origin/$NB differs from $H0"
echo "1. the evaluator: judge/status.py at $H0, and origin/$NB ($(git rev-parse --short=8 "origin/$NB")) has the same judge/ and kernel/"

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

# The record of replayed commits is about fifty hours of work, and replay_setup (above, as every paste has read it)
# handles it unguarded: it removes $X.done.kept first, copies the record there without checking the copy, and then
# removes the scratch. Counsel's three pre-reads of 4 December found three ways to lose the record so. The lines from
# here to the check after the call close them, and leave the replay code as it is.
ids() { tr -s ' \t\r\v\f\034-\037' '\n' 2> /dev/null < "$1" | grep -a -c -E -x '[0-9a-f]{40}'; }   # the commit ids a file holds, as the replay's Python reads them
# (a) A paste stopped inside replay_setup, between its removal of the scratch and its last line, leaves the record only
# in $X.done.kept, and the next replay_setup would remove that file first. Put it back before anything touches it.
[ -s "$X/done" ] || [ ! -s "$X.done.kept" ] || { mkdir -p "$X" && mv "$X.done.kept" "$X/done"; } || die "cannot restore the record a stopped paste left in $X.done.kept"
# (b) Every paste copies the record aside before the call, at (e). The record only grows, so if it now holds fewer ids
# than a copy does, something was lost: stop, and touch nothing more.
r=$(ids "$X/done"); r=${r:-0}
for a in "$X".done.2*; do
  [ ! -e "$a" ] || [ "$r" -ge "$(ids "$a")" ] || die "the record holds fewer commits ($r) than the copy $a that an earlier paste left; nothing more is touched"
done
# (c) The record held 203 commits when the paste of 4 December began on steel (that paste's own line: "203 commits
# after L kept"), and it only grows. Fewer now means it was lost or is not there, and a replay from L is longer than
# the window has left (217 commits at about 858 seconds each): stop, and let counsel find the record.
[ "$r" -ge "$FLOOR" ] || die "the record holds $r commits, and it held $FLOOR on 4 December; a replay from L would outlast the window, so nothing is replayed and the record is left as it is"
# (d) replay_setup keeps the record only while the table's driver on main is the one every paste has read, and starts
# afresh otherwise. Afresh is longer than the window has left: stop instead, and leave the record as it is.
[ "$(git show origin/main:transcripts/evidence/promotion-replay-c2a-3-driver.py | sha256sum | cut -c1-64)" = "$DRV" ] || die "the table's driver on main is not the one the record was made with; the record is left as it is"
# (e) replay_setup's own grep must be able to copy every id the record holds. Of a record this size with a NUL byte in
# it, it copies nothing; and it copies no id that a carriage return follows, that blanks pad, or that shares its line
# with another. If it would not copy them all, stop before anything is removed. Then copy the record aside.
b=0; aside=""
if [ -s "$X/done" ]; then
  b=$r
  [ "$(grep -E -x '[0-9a-f]{40}' "$X/done" | wc -l)" -eq "$b" ] || die "the record holds $b commits and replay_setup would keep fewer of them; the record is left as it is"
  aside="$X.done.$(date -u +%Y%m%dT%H%M%SZ).$$"
  cp "$X/done" "$aside" || die "cannot copy the record aside; the record is left as it is"
  sync "$aside" 2> /dev/null
fi
replay_setup
# (f) After the call the record must hold at least as many ids as it held; if not, put the copy back and stop.
if ! [ "$(ids "$X/done")" -ge "$b" ]; then
  cp "$aside" "$X/done" || die "replay_setup kept fewer commits than the record held ($b), and the record could NOT be put back: it is in $aside"
  die "replay_setup kept fewer commits than the record held ($b); the record is put back as it was, and a copy is in $aside"
fi
k=0
while :; do
  replay_next; rc=$?
  case $rc in
    0) k=$((k+1));;
    1) break;;
    2) echo "2. could not fetch main for the replay; trying again in 30 seconds"; sleep 30;;
    3) die "a commit of main does not replay as the brief says; nothing was entered";;
    *) die "the replay could not run; nothing was entered";;
  esac
done
echo
echo "Done: main ($(git rev-parse --short=8 origin/main)) is replayed to its head; $k commits replayed by this paste, and the record holds $(wc -l < "$X/done") lines. Nothing was entered."
