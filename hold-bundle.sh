#!/bin/bash
# The sovereign's hold of the diary for counsel's amendment bundle, at his "Yes" of 8 December 2026 (ADVISER.md 763),
# under the re-cut's line 61: "For each, counsel asks him for a hold of the diary until it has merged ... Each hold is
# entered twice, as two `fix` entries, made and lifted." The bundle is the branch counsel/recut-c2-amend-bundle-20261208.
# It is a new branch because the courier signs a second act only on a new branch (counsel-sign.py, "a second act is a
# new branch"); the stale #1924, from counsel/recut-c2-amend-20261208, is closed. While the lane is held, the paste also
# enters his grants of the texts the bundle brings that he has read. FS names them and TS the SHA-256 of the bytes he
# read, in the same order. The amendment comes first: if its grant is not entered, none after it is (L1a's text: "This
# text is granted only after that amendment is").
#
# Run it as: bash ~/.cache/jack-hold-bundle.sh 2>&1 | tee -a ~/.cache/jack-hold-bundle.log
# He pastes it once and may leave it, overnight too. Leave its terminal open until it prints "Done" or "Stopped", and
# keep the machine awake (a tmux session is safest). Paste nothing else in this checkout meanwhile. If another of
# counsel's pastes is running here (grant-texts.sh among them, which this replaces), it stops at once with nothing done:
# Ctrl-C that one first. The signing key must sign without a prompt, as on 7 December. While it waits it prints a line
# every five minutes.
#  1. It waits, touching no repository, until counsel marks the bundle ready. Ready means the branch
#     counsel/bundle-ready-20261208 on jack names the same commit as the bundle's branch, and the amendment there hashes
#     to the first of TS. It waits 24 hours at most, then stops with nothing done. Nothing is held while it waits.
#  2. If the amendment's grant paste (~/.cache/jack-grant-text.sh) is running here, it stops that paste. That paste is
#     still waiting for its text to reach main, so it has entered nothing. This paste enters that grant itself, in
#     step 6. If this paste stops later without entering it, the grant is left for counsel to bring again.
#  3. It disables the diary workflow on renavondata/opencode-runner and cancels any diary run not yet started.
#  4. It waits for the lane to drain. Drained means:
#     - no session, re-proposal or request of counsel's is queued or running;
#     - no pull request on jack opened in the last day is still open, except the bundle's and #1924's branch;
#     - no merge is in progress;
#     - no resolution comes after the last merge.
#     Sessions already running are left alone, so this can take an hour or more. If the lane has not drained in six
#     hours, it enables the diary again and stops, with nothing held.
#  5. It enters the first `fix`: the hold made. Counsel then files the sign of the bundle. The paste waits for the bundle
#     to merge, for six hours at most, or eight if a merge of it is under way at six.
#  6. If the bundle merged, it enters his grant for each text in FS, in order, provided the text is on main at its hash
#     in TS. A grant already on main is not entered again. A text that is not on main, or is on main at another hash, is
#     passed over and named. If the amendment's grant, or any grant that fails, is not entered, the later ones are
#     passed over too.
#  7. It enters the second `fix`, which lifts the hold, and enables the diary again.
# Each entry runs the decision verb, whose self-check took about 25 minutes on 7 December and prints nothing. The verb
# prints a "watch main's run" command at its end; that is not for him to run. If the verb is refused (main moved
# meanwhile), it is tried again once the lane is quiet, three times at most. Each entry waits at most six hours for a
# quiet lane. Any forecast still open when a `fix` is entered scores zero (judge/status.py lines 112-129). If the first
# fix cannot be entered, the diary is enabled again and nothing is held, unless the verb reported a push that main
# cannot then be read to confirm. If the paste stops after the first fix, the diary stays disabled: send counsel what
# it printed. Ctrl-C stops it, after a running verb has undone itself, and leaves the diary as it then is.
# Saved as ~/.cache/jack-hold-bundle.sh.
{ # bash reads to the closing brace before it runs anything
set -u
R=renavondata/jack; RR=renavondata/opencode-runner
B=counsel/recut-c2-amend-bundle-20261208   # the bundle's branch
OLD=counsel/recut-c2-amend-20261208        # #1924's branch, stale and closed
READY=counsel/bundle-ready-20261208        # counsel pushes it at the bundle's head once the bundle's reads and pre-read pass
FS=(transcripts/RECUT-C2-AMEND-20261208.md transcripts/L1A-20261208-herald.md transcripts/FIX-20261208-evidence-runner.md)
TS=(8a3a5da2f3ca1289485f852751347e8e2b2ecf718dfece9b83ca5f565b1c459e 70bb30f10e9800a6c918d31891861cd49711f60b207dbca532ad4123ed547ee4 074ad614e7e403667ab7b6341fbc32ee8f33efb3569f34906e27223df1613fd3)
X=~/.cache/jack-hold-bundle
OTHERS='/\.cache/jack-(grant2?|grant-texts|fix-grant|hold-fix|paste(-read|-open|-replay)?|propose|promote2?)\.sh'
GT='/\.cache/jack-grant-text\.sh'
HELD=no        # no; yes (the hold is on main); lifted (the lift is on main)
DISABLED=no    # yes once this paste has disabled the diary
STOPPED=no     # yes once this paste has stopped the amendment's grant paste
PUSHED=""      # the kind of the last entry whose verb reported a push
DONE=""; SKIP=""
die() {
  echo "Stopped ($(date -u '+%F %H:%MZ')): $*"
  case "$HELD" in
    yes) echo "His hold is on main and is not lifted.";;
    lifted) echo "His hold is lifted on main.";;
    no) [ "$DISABLED" = yes ] && echo "No hold of his is on main for this bundle$([ -n "$PUSHED" ] && echo ", unless the verb's reported push of the $PUSHED shows there later"); this paste disabled the diary.";;
  esac
  echo "The diary is $(gh api "repos/$RR/actions/workflows/diary.yml" --jq .state 2> /dev/null | grep -E '^[a-z_]+$' || echo 'in a state that could not be read')."
  [ "$HELD" != yes ] && [ "$DISABLED" = yes ] && echo "If it is disabled_manually and no hold is on main, enable it with: gh workflow enable diary -R $RR"
  [ -n "$DONE" ] && echo "Grants entered or found:$DONE"
  [ -n "$SKIP" ] && echo "Passed over:$SKIP"
  [ "$STOPPED" = yes ] && case " $DONE " in *" ${FS[0]} "*|*" ${FS[0]}(unseen) "*) ;; *) echo "This paste stopped the amendment's grant paste, and his grant of ${FS[0]} is not entered.";; esac
  echo "Send counsel everything printed above before pasting anything again."; exit 1; }
trap 'die "interrupted (Ctrl-C)"' INT
trap 'die "ended by a signal (the terminal closed?)"' HUP TERM
[ "${#FS[@]}" = "${#TS[@]}" ] || die "the paste names ${#FS[@]} texts and ${#TS[@]} hashes; nothing done"

command -v pgrep > /dev/null || die "pgrep is not here, so this cannot tell whether another paste is running; nothing done"
p=$(pgrep -f '/\.cache/jack-hold-bundle\.sh'); others=$(printf '%s\n' "$p" | grep -v -x -e "$$" -e '')
[ -z "$others" ] || die "another copy of this paste is running here (process $others); nothing done"
pgrep -f "$OTHERS" > /dev/null && die "another paste of counsel's is running here; Ctrl-C it, then paste this again; nothing done"
[ "$(gh api user --jq .login)" = gfrmin ] || die "gh is not signed in as gfrmin; nothing done"
[ -d ~/git/jack-guy/.git ] || die "there is no ~/git/jack-guy; nothing done"
echo "Started $(date -u '+%F %H:%MZ'). Paste nothing else in ~/git/jack-guy until this prints Done or Stopped."

# 1. Ready. gh only: the amendment's grant paste may be fetching in ~/git/jack-guy, and this must not collide with it.
# A failed read is read again; only a text read whole and found different stops it.
sha_at() {  # the sha256 of $1 at commit $2; "absent" if the commit lacks it; nothing if it could not be read
  local f
  f=$(mktemp) || return 1
  if gh api -H 'Accept: application/vnd.github.raw' "repos/$R/contents/$1?ref=$2" > "$f" 2> /dev/null; then
    sha256sum < "$f" | cut -c1-64
  elif gh api "repos/$R/commits/$2" --jq .sha > /dev/null 2>&1 && \
       [ "$(gh api "repos/$R/commits?sha=$2&path=$1&per_page=1" --jq length 2> /dev/null)" = 0 ]; then
    echo absent
  fi
  rm -f "$f"; }
W0=$(date +%s); i=0
while :; do
  rd=$(gh api "repos/$R/git/ref/heads/$READY" --jq .object.sha 2> /dev/null) || rd=""
  bh=$(gh api "repos/$R/git/ref/heads/$B" --jq .object.sha 2> /dev/null) || bh=""
  if [ -n "$rd" ] && [ "$rd" = "$bh" ]; then
    h=$(sha_at "${FS[0]}" "$bh")
    [ "$h" = "${TS[0]}" ] && break
    [ -n "$h" ] && die "${FS[0]} on the bundle's branch at ${bh:0:8} is not the text you read ($h); nothing done"
  fi
  [ $(( $(date +%s) - W0 )) -ge 86400 ] && die "counsel did not mark the bundle ready within 24 hours; nothing done"
  [ $((i % 5)) = 0 ] && echo "1. waiting for counsel to mark the bundle ready ($(date -u +%H:%MZ)); nothing is held yet. You may leave this."
  i=$((i+1)); sleep 60
done
echo "1. the bundle is ready: $B at ${bh:0:8} ($(date -u +%H:%MZ))"
for idx in "${!FS[@]}"; do
  h=$(sha_at "${FS[$idx]}" "$bh")
  case "$h" in
    "${TS[$idx]}") echo "   ${FS[$idx]}: the text you read; its grant is entered after the merge";;
    absent) echo "   ${FS[$idx]}: not in the bundle; no grant for it";;
    "") echo "   ${FS[$idx]}: could not be read now; it is checked again on main before its grant";;
    *) echo "   ${FS[$idx]}: in the bundle at another hash ($h), not the text you read; no grant for it";;
  esac
done
pgrep -f "$OTHERS" > /dev/null && die "another paste of counsel's started here meanwhile; nothing done"
st=$(gh api "repos/$RR/actions/workflows/diary.yml" --jq .state 2> /dev/null) || st=""
[ "$st" = active ] || die "the diary is not active now (${st:-its state could not be read}); nothing done"

# 2. The amendment's grant paste, if it runs here. Until its text is on main it can only be waiting (its step 1), so it
# has entered nothing. Its bash is paused, its children listed, then all are ended and waited for.
pids=$(pgrep -f "$GT")
if [ -n "$pids" ]; then
  grep -q "^F=${FS[0]}\$" ~/.cache/jack-grant-text.sh 2> /dev/null || die "a grant paste for another text is running here; nothing done"
  fm=$(stat -c %Y ~/.cache/jack-grant-text.sh) || die "~/.cache/jack-grant-text.sh cannot be read; nothing done"
  for pid in $pids; do
    pst=$(date -d "$(LC_ALL=C ps -o lstart= -p "$pid")" +%s 2> /dev/null) || pst=0
    [ "$fm" -le "$pst" ] || die "~/.cache/jack-grant-text.sh was saved after the grant paste began, so it may be running another text; nothing done"
  done
  n=$(gh api "repos/$R/commits?sha=main&path=${FS[0]}&per_page=1" --jq length 2> /dev/null) || n=""
  [ "$n" = 0 ] || die "${FS[0]} is on main, or main could not be read, so the amendment's grant paste may be entering its grant; nothing done"
  kill -STOP $pids 2> /dev/null
  kids=""
  for pid in $pids; do
    pgrep -P "$pid" -f 'tools/jack' > /dev/null && { kill -CONT $pids; die "the amendment's grant paste is running the verb; nothing done"; }
    kids="$kids $(pgrep -P "$pid" | tr '\n' ' ')"
  done
  kill -TERM $pids $kids 2> /dev/null; kill -CONT $pids 2> /dev/null
  left=""
  for k in $(seq 150); do
    left=""; for pid in $pids $kids; do kill -0 "$pid" 2> /dev/null && left="$left $pid"; done
    [ -z "$left" ] && break; sleep 2
  done
  [ -n "$left" ] && die "the amendment's grant paste, or a command of it, did not end within five minutes (process$left); nothing else done"
  STOPPED=yes
  echo "2. the amendment's grant paste, still waiting for its text, is stopped; this paste enters that grant in step 6"
fi
pgrep -f "$OTHERS" > /dev/null && die "another paste of counsel's started here meanwhile; nothing else done"

cd ~/git/jack-guy || die "there is no ~/git/jack-guy; nothing else done"
git switch -q main || die "cannot switch to main; nothing else done"
git pull -q --ff-only || die "main does not fast-forward; nothing else done"
[ -z "$(git status --porcelain)" ] || die "the tree is not clean; nothing else done"
mkdir -p "$X" || die "cannot make $X; nothing else done"

mainlog() { git show origin/main:log.jsonl > "$X/main.jsonl" 2> /dev/null && [ -s "$X/main.jsonl" ] && \
  python3 -c 'import json, sys; [json.loads(l) for l in open(sys.argv[1])]' "$X/main.jsonl" 2> /dev/null; }
fixes() {  # his fix entries naming the bundle's branch, or unread
  local c
  git fetch -q origin main && mainlog || { echo unread; return; }
  c=$(B="$B" python3 -c '
import json, os, sys
es = [json.loads(l) for l in open(sys.argv[1])]
print(sum(1 for e in es if e["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "fix" and os.environ["B"] in str(e["body"].get("subject", ""))))' "$X/main.jsonl" 2> /dev/null)
  case "$c" in ''|*[!0-9]*) echo unread;; *) echo "$c";; esac; }
fixes_read() { local k c; for k in 1 2 3 4 5 6 7 8 9 10; do c=$(fixes); [ "$c" != unread ] && break; sleep 30; done; echo "$c"; }
fix_count() { local c; c=$(fixes); [ "$c" = unread ] && return 2; [ "$c" -ge "$1" ] && return 0; return 1; }
grant_test() {  # 0: his grant of $1 at $2 is on main; 1: not yet, and $1 is on main at $2; 4: $1 is not on main at $2; 2: unread
  local r
  git fetch -q origin main && mainlog || return 2
  W="read $1 at sha256 $2" python3 -c '
import json, os, sys
es = [json.loads(l) for l in open(sys.argv[1])]
sys.exit(0 if any(e["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "grant" and os.environ["W"] in str(e["body"].get("subject", "")) for e in es) else 3)' "$X/main.jsonl" 2> /dev/null
  r=$?
  [ "$r" = 0 ] && return 0
  [ "$r" = 3 ] || return 2
  git cat-file -e "origin/main:$1" 2> /dev/null || return 4
  [ "$(git show "origin/main:$1" | sha256sum | cut -c1-64)" = "$2" ] || return 4
  return 1; }
seqs() {  # the log positions (seq) of his decisions whose subject holds $1
  git show origin/main:log.jsonl 2> /dev/null | W="$1" python3 -c '
import json, os, sys
print(" ".join(str(i) for i, l in enumerate(sys.stdin) if (e := json.loads(l))["type"] == "decision" and e["proposer"] == "guy" and os.environ["W"] in str(e["body"].get("subject", ""))))' 2> /dev/null; }
diary_state() { gh api "repos/$RR/actions/workflows/diary.yml" --jq .state 2> /dev/null | grep -E '^[a-z_]+$'; }
runs_busy() {  # any session, re-proposal or request of counsel's queued or running on the runners; unread counts as busy
  local s c t=0
  for s in queued in_progress requested waiting pending; do
    c=$(gh api "repos/$RR/actions/runs?status=$s&per_page=100" --jq '[.workflow_runs[]|select(.name=="opencode" or .name=="repropose" or .name=="counsel" or .name=="counsel-sign" or .name=="diary")]|length') || return 0
    t=$((t+c))
  done
  [ "$t" != 0 ]; }
fresh_prs() {  # open jack pull requests opened in the last day, the bundle's and #1924's branch apart
  gh api "repos/$R/pulls?state=open&per_page=100" --jq "[.[]|select(.head.ref != \"$B\" and .head.ref != \"$OLD\" and .created_at > \"$(date -u -d '-1 day' +%FT%TZ)\")]|length"; }
# A merge under way, as the amendment's grant paste tests it: pull request $1 is open and not a draft, its live head's log
# holds main's as a byte prefix and ends in a merge entry main lacks, made within 120 minutes, and its checks have not
# failed. 0: under way; 1: not; 2: unread (callers take it as under way). main.jsonl must be fresh.
ends_in_merge() {
  local st h ts e c
  st=$(gh api "repos/$R/pulls/$1" --jq '.state + " " + (.draft | tostring) + " " + .head.sha') || return 2
  [ "${st%% *}" = open ] || return 1
  st=${st#* }; [ "${st%% *}" = false ] || return 1
  h=${st#* }
  git fetch -q origin "$h" 2> /dev/null || git fetch -q origin "+refs/pull/$1/head:refs/remotes/pr/$1" 2> /dev/null
  git cat-file -e "$h^{commit}" 2> /dev/null || return 2
  git show "$h:log.jsonl" > "$X/pr.jsonl" 2> /dev/null || return 1
  [ "$(stat -c %s "$X/pr.jsonl")" -gt "$(stat -c %s "$X/main.jsonl")" ] || return 1
  cmp -s <(head -c "$(stat -c %s "$X/main.jsonl")" "$X/pr.jsonl") "$X/main.jsonl" || return 1
  ts=$(tail -n 1 "$X/pr.jsonl" | python3 -c 'import json, sys; e = json.load(sys.stdin); print(e["ts"] if e["type"] == "merge" else "")') || return 2
  [ -n "$ts" ] || return 1
  e=$(date -d "$ts" +%s 2> /dev/null) || return 1
  [ $(( $(date +%s) - e )) -lt 7200 ] || return 1
  c=$(gh api "repos/$R/commits/$h/check-runs?per_page=100" --jq '[.check_runs[] | select(.conclusion != null and .conclusion != "success" and .conclusion != "neutral" and .conclusion != "skipped")] | length') || return 2
  [ "$c" = 0 ]; }
quiet_round() {  # no merge in progress, and no resolution after the last merge; a failed read is not quiet
  local n prs
  git fetch -q origin main || return 1
  mainlog || return 1
  prs=$(gh api "repos/$R/pulls?state=open&per_page=100" --jq '.[].number') || return 1
  for n in $prs ; do
    ends_in_merge "$n"
    case $? in 0|2) return 1;; esac
  done
  python3 -c '
import json, sys
es = [json.loads(l) for l in open(sys.argv[1])]
last = max((i for i, e in enumerate(es) if e["type"] == "merge"), default=-1)
sys.exit(1 if any(e["type"] == "resolution" for e in es[last + 1:]) else 0)' "$X/main.jsonl"
}
merged_since() {  # prints "NUMBER TIME" of a pull request from the bundle's branch merged at or after $1, or nothing;
  local out      # returns 2 when it could not be read
  out=$(gh api "repos/$R/pulls?state=closed&head=renavondata:$B&per_page=100" \
    --jq "[.[] | select(.head.ref == \"$B\" and .merged_at != null and .merged_at >= \"$1\") | \"\(.number) \(.merged_at)\"] | first // \"\"" 2> /dev/null) || return 2
  case "$out" in ''|[0-9]*' '20[0-9][0-9]-*) printf '%s' "$out";; *) return 2;; esac; }
merged_read() {  # merged_since, read again up to ten times; returns 2 if it never could be read
  local k m
  for k in 1 2 3 4 5 6 7 8 9 10; do m=$(merged_since "$1") && { printf '%s' "$m"; return 0; }; sleep 30; done
  return 2; }
bundle_merging() {  # 0: an open pull request from the bundle's branch is merging, or this cannot be read
  local n ns
  git fetch -q origin main && mainlog || return 0
  ns=$(gh api "repos/$R/pulls?state=open&head=renavondata:$B&per_page=100" --jq '.[].number') || return 0
  for n in $ns; do
    ends_in_merge "$n"
    case $? in 0|2) return 0;; esac
  done
  return 1; }
# enter KIND SUBJECT DEADLINE TEST [ARGS]: one decision of his, entered at a quiet moment, by the epoch DEADLINE.
# TEST ARGS returns 0 once the entry is on main, 1 while it is not and may be entered, 4 if it cannot be entered,
# 2 when main cannot be read. enter returns 0: on main, seen; 3: the verb pushed it but main could not be read to see
# it; 4: it cannot be entered; 1: not entered (the reason is printed); 5: no quiet lane by the deadline.
# Only 0 and 3 can follow a verb that reported a push (PUSHED names the kind then).
enter() {
  local kind=$1 subj=$2 dl=$3 q t=0 i r k why; shift 3
  while :; do
    q=0; i=0
    while :; do
      why=""
      quiet_round || why="a merge is in progress, a resolution follows the last merge, or main could not be read"
      [ -z "$why" ] && runs_busy && why="a session or request is queued or running"
      if [ -z "$why" ]; then q=$((q+1)); else q=0; fi
      [ "$q" -ge 3 ] && break
      [ "$(date +%s)" -ge "$dl" ] && { echo "   no quiet lane for the $kind by its deadline (${why:-quiet round $q of 3})"; return 5; }
      [ $((i % 10)) = 0 ] && echo "   waiting before the $kind ($(date -u +%H:%MZ): ${why:-quiet round $q of 3}). You may leave this."
      i=$((i+1)); sleep 30
    done
    pgrep -f "$OTHERS" > /dev/null && { echo "   another paste of counsel's is running here"; return 1; }
    pgrep -f "$GT" > /dev/null && { echo "   the amendment's grant paste is running here again"; return 1; }
    [ "$(git branch --show-current)" = main ] || { echo "   the checkout is no longer on main"; return 1; }
    [ -z "$(git status --porcelain)" ] || { echo "   the tree is no longer clean"; return 1; }
    "$@"; r=$?
    [ "$r" = 0 ] && { echo "   the $kind is already on main"; return 0; }
    [ "$r" = 4 ] && return 4
    [ "$r" = 2 ] && { sleep 30; continue; }
    quiet_round || continue
    git pull -q --ff-only || { echo "   main could not be pulled ($(date -u +%H:%MZ)); waiting again"; sleep 30; continue; }
    echo "   entering the $kind ($(date -u +%H:%MZ)): the verb signs, then runs the judge's self-check, about 25 minutes, printing nothing. Leave it."
    if tools/jack decision "$kind" "$subj"; then
      PUSHED=$kind
      for k in 1 2 3 4 5 6 7 8 9 10; do "$@"; r=$?; [ "$r" = 0 ] && return 0; sleep 30; done
      echo "   the verb pushed the $kind, but main could not be read to see it"; return 3
    fi
    t=$((t+1))
    if [ "$t" -ge 3 ]; then
      "$@"; r=$?; [ "$r" = 0 ] && { echo "   the $kind is on main after all"; return 0; }
      echo "   the $kind was refused three times"; return 1
    fi
    echo "   the $kind was refused (above); it is tried again once the lane is quiet"
  done
}

case "$(fixes_read)" in
  0) ;;
  unread) die "main's log could not be read; nothing else done";;
  *) die "main's log already holds a fix of his naming $B; nothing else done";;
esac
m=$(merged_read 2000-01-01T00:00:00Z) || die "whether the bundle has merged could not be read; nothing else done"
[ -z "$m" ] || die "the bundle has already merged (jack #${m%% *}); nothing else done"

# 3. The hold begins: the diary disabled.
gh workflow disable diary -R "$RR" || die "the diary could not be disabled; nothing else done"
DISABLED=yes
T0=$(date -u +%FT%TZ); E0=$(date +%s)
echo "3. diary disabled at $T0"
for s in queued requested waiting pending; do
  for id in $(gh api "repos/$RR/actions/runs?status=$s&per_page=100" --jq '.workflow_runs[]|select(.name=="diary")|.id' 2> /dev/null | grep -E '^[0-9]+$'); do
    gh run cancel "$id" -R "$RR" > /dev/null && echo "   diary run $id ($s) cancelled"
  done
done
undo() {  # no hold on main: the diary enabled again, then stop
  if gh workflow enable diary -R "$RR"; then DISABLED=no; die "$1; the diary is enabled again and nothing is held"; fi
  die "$1; nothing is held, but the diary could not be enabled"; }

# 4. The lane drains.
i=0
while :; do
  b=""; runs_busy && b="a session or request is queued or running"
  [ -z "$b" ] && [ "$(fresh_prs)" != 0 ] && b="a pull request opened in the last day is still open"
  [ -z "$b" ] && ! quiet_round && b="a merge is in progress, a resolution follows the last merge, or main could not be read"
  [ -z "$b" ] && break
  [ $(( $(date +%s) - E0 )) -ge 21600 ] && undo "the lane did not drain within six hours ($b)"
  [ $((i % 10)) = 0 ] && echo "4. draining ($(date -u +%H:%MZ): $b). You may leave this."
  i=$((i+1)); sleep 30
done
echo "4. the lane is drained ($(date -u +%H:%MZ))"
m=$(merged_read 2000-01-01T00:00:00Z) || undo "whether the bundle has merged could not be read"
[ -z "$m" ] || undo "the bundle merged before the hold (jack #${m%% *})"
[ "$(diary_state)" = disabled_manually ] || undo "the diary is no longer disabled"

# 5. The first fix: the hold made. Then the bundle's merge.
HS="held the diary of renavondata/opencode-runner (gh workflow disable diary) from ${T0:11:5}Z on $(LC_ALL=C date -u -d "$T0" '+%-d %b %Y'), at my word of 8 Dec 2026 under transcripts/RECUT-C2-20261206.md line 61, until counsel's proposal of the amendment bundle ($B) has merged"
enter fix "$HS" $(( $(date +%s) + 21600 )) fix_count 1; r=$?
if [ "$r" != 0 ] && [ "$r" != 3 ]; then
  [ -z "$PUSHED" ] && undo "the hold could not be entered"
  case "$(fixes_read)" in
    0) undo "the hold could not be entered";;
    unread) die "the hold could not be entered, and main's log could not be read to see whether it is there";;
  esac
fi
HELD=yes
c=$(fixes_read)
[ "$c" = 1 ] || [ "$c" = unread ] || die "main's log holds $c fixes naming $B after the first"
echo "5. entered: the hold, seq $(seqs "$B") ($(date -u +%H:%MZ)). Counsel files the sign of the bundle now; this waits for it to merge."
E5=$(date +%s); i=0; M=""
while :; do
  if m=$(merged_since "$T0"); then
    [ -n "$m" ] && { M=$m; break; }
    el=$(( $(date +%s) - E5 ))
    if [ "$el" -ge 21600 ]; then { bundle_merging && [ "$el" -lt 28800 ]; } || break; fi
  fi
  [ $((i % 5)) = 0 ] && echo "5. waiting for the bundle to merge ($(date -u +%H:%MZ)). You may leave this."
  [ $(( $(date +%s) - E5 )) -ge 32400 ] && break
  i=$((i+1)); sleep 60
done
if [ -z "$M" ]; then
  M=$(merged_read "$T0") || die "whether the bundle has merged could not be read; the hold is kept"
fi

# 6. His grants, while the lane is held.
if [ -n "$M" ]; then
  TM=${M#* }
  echo "5. the bundle merged: jack #${M%% *} at $TM"
  for idx in "${!FS[@]}"; do
    F=${FS[$idx]}; T=${TS[$idx]}
    echo "6. the grant for $F"
    enter grant "A2.10 for $F: before entering this I read $F at sha256 $T and approved it unchanged." $(( $(date +%s) + 21600 )) grant_test "$F" "$T"; r=$?
    case "$r" in
      0) echo "6. his grant for $F is on main, seq $(seqs "read $F at sha256 $T")"; DONE="$DONE $F";;
      3) echo "6. his grant for $F was pushed; main could not be read to see it"; DONE="$DONE $F(unseen)";;
      4) echo "6. $F is not on main at the hash you read: no grant entered for it"; SKIP="$SKIP $F";;
      *) echo "6. no grant entered for $F (above)";;
    esac
    if [ "$r" != 0 ] && [ "$r" != 3 ]; then
      [ "$r" = 4 ] || SKIP="$SKIP $F"
      if [ "$idx" = 0 ] || { [ "$r" != 4 ]; }; then
        for j in "${!FS[@]}"; do [ "$j" -gt "$idx" ] && SKIP="$SKIP ${FS[$j]}"; done
        echo "6. the grants after it are passed over, and the hold is lifted"
        break
      fi
    fi
  done
  WHY="which merged at $TM (jack #${M%% *})"
else
  echo "5. the bundle had not merged when this stopped waiting ($(date -u +%H:%MZ)); no grant is entered, and the hold is lifted"
  WHY="which had not merged when the paste stopped waiting for it, at $(date -u '+%H:%MZ on %-d %b %Y')"
  SKIP=" ${FS[*]}"
fi

# 7. The second fix: the hold lifted, then the diary enabled.
[ "$(diary_state)" = disabled_manually ] || echo "   note: the diary is not disabled_manually now ($(diary_state)); the lift is entered all the same"
PUSHED=""
enter fix "lifted my hold of the diary of renavondata/opencode-runner made for the amendment bundle ($B), $WHY; the diary is enabled again straight after this entry" $(( $(date +%s) + 21600 )) fix_count 2; r=$?
if [ "$r" != 0 ] && [ "$r" != 3 ]; then
  [ -z "$PUSHED" ] && die "the hold could not be lifted"
  case "$(fixes_read)" in
    1) die "the hold could not be lifted";;
    unread) die "the hold could not be lifted, and main's log could not be read to see whether the lift is there";;
  esac
fi
HELD=lifted
gh workflow enable diary -R "$RR" || die "the diary could not be enabled"
DISABLED=no
echo "7. entered: the hold lifted; diary enabled at $(date -u +%H:%MZ)"
c=$(fixes_read)
[ "$c" = 2 ] || echo "   note: main's log shows $c fixes naming $B, not two"
[ "$STOPPED" = yes ] && case " $DONE " in *" ${FS[0]} "*|*" ${FS[0]}(unseen) "*) ;; *) echo "   note: this paste stopped the amendment's grant paste, and his grant of ${FS[0]} is not entered";; esac
echo "Done ($(date -u '+%F %H:%MZ')): the hold and its lift are seq $(seqs "$B"); his grants entered or found for:${DONE:- none}${SKIP:+; passed over:$SKIP}. Send counsel this line."
exit 0
}
