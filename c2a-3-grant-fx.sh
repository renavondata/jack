#!/bin/bash
# The sovereign's grant for transcripts/FIX-20261205-third-fixture.md (A2.10: code is written to a text he has read),
# which states his ruling of 5 December and which the builder's `fix` session checks before it changes anything
# (ADVISER.md entries 500 to 503). It enters one `decision grant` under his key, and nothing else. A grant is no repair
# (judge/status.py, item_process), but any sovereign entry drops the resolutions entered since the last merge, so it
# waits for a quiet lane and a log with no resolution after its last merge, as the grant of 4 December did.
set -u
R=renavondata/jack; RR=renavondata/opencode-runner
T=a3b036023757c5a259067cdb9b4f0b3788d43ed81e4e7a8b11398e46864b7ae8   # transcripts/FIX-20261205-third-fixture.md on main
D=10                       # minutes the diary's next tick must lie ahead: the verb takes about two
X=~/.cache/jack-c2a-3-grant-fx
SUBJ="A2.10 for transcripts/FIX-20261205-third-fixture.md: before entering this I read transcripts/FIX-20261205-third-fixture.md at sha256 $T and approved it unchanged, with the ruling it states."
die() { echo "Stopped: $*"; echo "Send counsel everything printed above before pasting anything again."; exit 1; }

command -v pgrep > /dev/null || die "pgrep is not here, so this cannot tell whether another paste is running"
if pgrep -f '/\.cache/jack-paste(-read|-open)?\.sh' > /dev/null; then die "another paste of counsel's is still running here"; fi
p=$(pgrep -f '/\.cache/jack-grant\.sh')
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
# What the log says of this grant and of the window: prints granted, promoted, none, unopened or unread.
state() { git fetch -q origin main && mainlog || { echo unread; return; }; W="read transcripts/FIX-20261205-third-fixture.md at sha256 $T" python3 -c '
import json, os, sys
es = [json.loads(l) for l in open(sys.argv[1])]
g = [e for e in es if e["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "grant" and os.environ["W"] in str(e["body"].get("subject", ""))]
o = [e for e in es if e["type"] == "push" and e["ts"] > "2026-11-30T00:00:00Z"]
p = [e for e in es if e["type"] == "decision" and e["body"].get("kind") == "promote" and o and e["seq"] > o[0]["seq"]]
print("promoted" if p else "granted" if g else "none" if o else "unopened")' "$X/main.jsonl"; }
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

# 1. The text, before anything is entered. This may be pasted before counsel's proposal of the text has merged: it then
# waits for the text to be on main, until LAST, entering nothing. T is the text he read, wherever he read it.
LAST=$(date -u -d 2026-12-06T18:00:00Z +%s)
until git fetch -q origin main && git cat-file -e origin/main:transcripts/FIX-20261205-third-fixture.md 2> /dev/null; do
  [ "$(date -u +%s)" -ge "$LAST" ] && die "the text was not on main by 2026-12-06T18:00Z; nothing entered"
  echo "1. waiting ($(date -u +%H:%MZ): the text is not on main yet). You may leave this."
  sleep 120
done
[ "$(git show origin/main:transcripts/FIX-20261205-third-fixture.md 2> /dev/null | sha256sum | cut -c1-64)" = "$T" ] || die "transcripts/FIX-20261205-third-fixture.md on main is not the text this paste names"
for f in transcripts/sessions/fix.md; do
  git cat-file -e "origin/main:$f" 2> /dev/null || die "$f is not on main"
done
case "$(state)" in
  granted) echo "Done: his grant for this text is already on main's log; nothing entered. Send counsel this line."; exit 0;;
  promoted) die "C2a-3 is already promoted; nothing entered";;
  unopened) die "C2a-3's opening push is not on main's log; nothing entered";;
  none) ;;
  *) die "main's log could not be read; nothing entered";;
esac
echo "1. the text: transcripts/FIX-20261205-third-fixture.md at sha256 $T, on main"

# 2. The wait: three quiet rounds running, and the timer's next tick at least D minutes away.
q=0
while :; do
  why=""
  if ! quiet_round; then why="the lane is busy"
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

# 3. The grant.
git pull -q --ff-only || die "main does not fast-forward; nothing entered"
[ "$(git show origin/main:transcripts/FIX-20261205-third-fixture.md | sha256sum | cut -c1-64)" = "$T" ] || die "the text changed on main while this waited; nothing entered"
[ "$(state)" = none ] || die "the log changed while this waited ($(state)); nothing entered"
quiet_round || die "the lane was no longer quiet at the grant; nothing entered. Paste again."
tools/jack decision grant "$SUBJ" || die "the grant was refused"
git pull -q --ff-only || die "main does not fast-forward after the grant"
[ "$(state)" = granted ] || die "the grant is not on main as entered"
echo "3. entered: the grant"
echo "Done: his grant for transcripts/FIX-20261205-third-fixture.md is on main's log. Send counsel this line."
