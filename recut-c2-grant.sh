#!/bin/bash
# The sovereign's grant for transcripts/RECUT-C2-20261206.md (A2.10: code is written to a text he has read), counsel's
# re-cut of what remains of C2, merged on 6 December 2026 as jack #1893 after a reader of each of two other families
# had passed it cold (ADVISER.md entries 620, 624 and 628). The text binds nothing until this grant names its SHA-256. It says what the grant
# states beside that: that he replaces the two orders its section 2 names, and that the hands' code may be public
# (its section 4). It enters one `decision grant` under his key, and nothing else. A grant is no repair
# (judge/status.py, item_process), but any sovereign entry moves main's log, which stales every live proposal, and
# drops the resolutions entered since the last merge. So it waits for a lane with no live proposal and no session or
# request in flight, a log with no resolution after its last merge, and the timer's next tick ten minutes away.
set -u
R=renavondata/jack; RR=renavondata/opencode-runner
T=a6ec4db4108312ac29c85c02480f933f57213ce310ba2c1e24db34181af07626   # transcripts/RECUT-C2-20261206.md on main
D=10                       # minutes the diary's next tick must lie ahead: the verb takes about two
X=~/.cache/jack-recut-c2-grant
SUBJ="A2.10 for transcripts/RECUT-C2-20261206.md: before entering this I read transcripts/RECUT-C2-20261206.md at sha256 $T and approved it unchanged. By its section 2 I replace the order of transcripts/RESEARCH-meta-jack-20261107.md section 3 and step 5 of BRIEF-C2a-3's order of acts. By its section 4 the hands' code may be public."
die() { echo "Stopped: $*"; echo "Send counsel everything printed above before pasting anything again."; exit 1; }

command -v pgrep > /dev/null || die "pgrep is not here, so this cannot tell whether another paste is running"
if pgrep -f '/\.cache/jack-(paste(-read|-open|-replay)?|propose|promote2?)\.sh' > /dev/null; then die "another paste of counsel's is still running here"; fi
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
# What the log says of this grant: prints granted, none or unread.
state() { git fetch -q origin main && mainlog || { echo unread; return; }; W="read transcripts/RECUT-C2-20261206.md at sha256 $T" python3 -c '
import json, os, sys
es = [json.loads(l) for l in open(sys.argv[1])]
g = [e for e in es if e["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "grant" and os.environ["W"] in str(e["body"].get("subject", ""))]
print("granted" if g else "none")' "$X/main.jsonl"; }
quiet_round() {
  local n h s c t=0 prs
  git fetch -q origin main || return 1
  mainlog || return 1
  prs=$(gh api "repos/$R/pulls?state=open&per_page=100" --jq '.[].number') || return 1   # unread: not quiet
  for n in $prs ; do                                                                   # a live proposal: an open pull
    h=$(gh api "repos/$R/pulls/$n" --jq .head.sha) || return 1                         # request whose log has main's
    git fetch -q origin "$h" 2> /dev/null || git fetch -q origin "+refs/pull/$n/head:refs/remotes/pr/$n" || return 1
    git show "$h:log.jsonl" > "$X/pr.jsonl" 2> /dev/null || continue                    # log as a byte-prefix and
    [ "$(stat -c %s "$X/pr.jsonl")" -gt "$(stat -c %s "$X/main.jsonl")" ] || continue          # entries main lacks
    cmp -s <(head -c "$(stat -c %s "$X/main.jsonl")" "$X/pr.jsonl") "$X/main.jsonl" && return 1   # (the herald's own test).
  done                                                                                 # A stale one cannot merge as it is.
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

# 1. The text, before anything is entered. T is the text he read.
git fetch -q origin main || die "main could not be fetched; nothing entered"
git cat-file -e origin/main:transcripts/RECUT-C2-20261206.md 2> /dev/null || die "transcripts/RECUT-C2-20261206.md is not on main; nothing entered"
[ "$(git show origin/main:transcripts/RECUT-C2-20261206.md 2> /dev/null | sha256sum | cut -c1-64)" = "$T" ] || die "transcripts/RECUT-C2-20261206.md on main is not the text this paste names"
case "$(state)" in
  granted) echo "Done: his grant for this text is already on main's log; nothing entered. Send counsel this line."; exit 0;;
  none) ;;
  *) die "main's log could not be read; nothing entered";;
esac
echo "1. the text: transcripts/RECUT-C2-20261206.md at sha256 $T, on main"

# 2. The wait: three quiet rounds running, and the timer's next tick at least D minutes away. It has no last hour.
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
[ "$(git show origin/main:transcripts/RECUT-C2-20261206.md | sha256sum | cut -c1-64)" = "$T" ] || die "the text changed on main while this waited; nothing entered"
[ "$(state)" = none ] || die "the log changed while this waited ($(state)); nothing entered"
quiet_round || die "the lane was no longer quiet at the grant; nothing entered. Paste again."
tools/jack decision grant "$SUBJ" || die "the grant was refused"
git pull -q --ff-only || die "main does not fast-forward after the grant"
[ "$(state)" = granted ] || die "the grant is not on main as entered"
echo "3. entered: the grant"
echo "Done: his grant for transcripts/RECUT-C2-20261206.md is on main's log. Send counsel this line."
