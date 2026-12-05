#!/bin/bash
# The sovereign's promotion of C2a at C2a-3 (BRIEF-C2a-3; the opening note's part 3), 5 December 2026. It enters one
# `decision promote C2a` under his key, with the acts evidence committed on main, and nothing else. The verb itself
# reads the status at main's head, with the tests run verified at that head, and refuses unless it reads
# "promote C2a: lawful". It waits for: the acts evidence on main; a tests run at main's head completed green; a quiet
# lane; and the diary's next tick at least D minutes away, since the verb's status run takes several minutes and a
# merge landing meanwhile would make it refuse.
set -u
R=renavondata/jack; RR=renavondata/opencode-runner
ACTS=transcripts/evidence/acts-c2a3-20261205T215900Z.csv
A=44a70e2e47d01ffdaa727553b7770e5236a21debf834ab6217c6638a4690a4d6
D=25
X=~/.cache/jack-c2a-3-promote
die() { echo "Stopped: $*"; echo "Send counsel everything printed above before pasting anything again."; exit 1; }

command -v pgrep > /dev/null || die "pgrep is not here, so this cannot tell whether another paste is running"
if pgrep -f '/\.cache/jack-(paste(-read|-open|-replay)?|grant|propose)\.sh' > /dev/null; then die "another paste of counsel's is still running here"; fi
p=$(pgrep -f '/\.cache/jack-promote\.sh')
others=$(printf '%s\n' "$p" | grep -v -x -e "$$" -e '')
[ -z "$others" ] || die "another copy of this paste is running here (process $others)"
cd ~/git/jack-guy || die "there is no ~/git/jack-guy"
git switch -q main || die "cannot switch to main"
[ "$(gh api user --jq .login)" = gfrmin ] || die "gh is not signed in as gfrmin"
git pull -q --ff-only || die "main does not fast-forward"
[ -z "$(git status --porcelain)" ] || die "the tree is not clean"
mkdir -p "$X" || die "cannot make $X"

mainlog() { git show origin/main:log.jsonl > "$X/main.jsonl" 2> /dev/null && [ -s "$X/main.jsonl" ] && \
  python3 -c 'import json, sys; [json.loads(l) for l in open(sys.argv[1])]' "$X/main.jsonl" 2> /dev/null; }
# What the log says of the window: prints open, promoted, closed, unopened or unread.
state() { git fetch -q origin main && mainlog || { echo unread; return; }; python3 -c '
import json, sys
es = [json.loads(l) for l in open(sys.argv[1])]
o = [e for e in es if e["type"] == "push" and e["ts"] > "2026-11-30T00:00:00Z"]
if not o: print("unopened"); sys.exit()
p = [e for e in es if e["type"] == "decision" and e["body"].get("kind") in ("promote", "veto") and e["seq"] > o[0]["seq"]]
print("promoted" if any(e["body"]["kind"] == "promote" for e in p) else "closed" if p else "open")' "$X/main.jsonl"; }
# A tests run at main's head, pushed on main, completed with success: 0 yes, 1 not yet.
green() { local h; h=$(git rev-parse origin/main) && \
  [ "$(gh api "repos/$R/actions/workflows/tests.yml/runs?head_sha=$h&event=push&branch=main&per_page=5" --jq '[.workflow_runs[] | select(.status == "completed" and .conclusion == "success")] | length')" -ge 1 ]; }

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


# 1. The acts evidence on main, and the window open.
LAST=$(date -u -d 2026-12-06T22:00:00Z +%s)
until git fetch -q origin main && git cat-file -e "origin/main:$ACTS" 2> /dev/null; do
  [ "$(date -u +%s)" -ge "$LAST" ] && die "the acts evidence was not on main by 2026-12-06T22:00Z; nothing entered"
  echo "1. waiting ($(date -u +%H:%MZ): the acts evidence is not on main yet). You may leave this."
  sleep 120
done
[ "$(git show "origin/main:$ACTS" | sha256sum | cut -c1-64)" = "$A" ] || die "$ACTS on main is not the file this paste names"
case "$(state)" in
  promoted) echo "Done: C2a is already promoted at C2a-3; nothing entered. Send counsel this line."; exit 0;;
  closed) die "C2a-3 is already closed by a veto; nothing entered";;
  unopened) die "C2a-3's opening push is not on main's log; nothing entered";;
  open) ;;
  *) die "main's log could not be read; nothing entered";;
esac
echo "1. the acts evidence: $ACTS at sha256 $A, on main; C2a-3 open"

# 2. The wait: a green tests run at main's head, three quiet rounds running, and the next tick at least D minutes away.
q=0
while :; do
  [ "$(date -u +%s)" -ge "$LAST" ] && die "no quiet slot by 2026-12-06T22:00Z; nothing entered"
  why=""
  git fetch -q origin main
  if ! green; then why="the tests run at main's head is not complete and green yet"
  elif ! quiet_round; then why="the lane is busy"
  else timer_round "$D"; case $? in
    0) ;; 1) why="a tick of the timer is due within $D minutes";;
    2) die "the diary's timer cannot be read, or is stopped; nothing entered";;
    *) die "the diary's timer does not show both its calendars; nothing entered";;
  esac
  fi
  if [ -z "$why" ]; then q=$((q+1)); else q=0; fi
  [ "$q" -ge 3 ] && break
  echo "2. waiting ($(date -u +%H:%MZ): ${why:-quiet round $q of 3}). You may leave this."
  sleep 30
done

# 3. The promotion. The verb reads the status itself and refuses unless it is lawful; it then places the run, the runs
# and the acts as evidence and enters the decision.
git pull -q --ff-only || die "main does not fast-forward; nothing entered"
[ "$(state)" = open ] || die "the log changed while this waited ($(state)); nothing entered"
green || die "the tests run at main's head is not green after the wait; nothing entered. Paste again."
quiet_round || die "the lane was no longer quiet at the promotion; nothing entered. Paste again."
echo "3. promoting; the verb reads the status first (several minutes)."
tools/jack decision promote C2a --acts "$ACTS" || die "the promotion was refused"
git pull -q --ff-only || die "main does not fast-forward after the promotion"
[ "$(state)" = promoted ] || die "the promotion is not on main as entered"
echo "Done: C2a is promoted at C2a-3. Send counsel this line."
