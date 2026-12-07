#!/bin/bash
# The sovereign's hold of the diary for counsel's proposal of transcripts/FIX-20261207-proposal-check.md (jack #1902),
# at his "Yes" of 7 December 2026 (ADVISER.md entry 683), under the re-cut's line 61: "For each, counsel asks him for a
# hold of the diary until it has merged ... Each hold is entered twice, as two `fix` entries, made and lifted."
#
# What it does, in order. Leave its terminal open throughout; it prints a line every half minute.
#  1. Disables the diary workflow on renavondata/opencode-runner and cancels any diary run not yet started, so no new
#     stream or resolver session is filed. Runs already in progress and the herald are not touched.
#  2. Waits for the lane to drain: no session, re-proposal or request of counsel's queued or running, no pull request on
#     jack opened in the last day still open but #1902, no merge in progress, no resolution after the last merge.
#  3. Enters the first `fix` (the hold made). Then counsel files the sign of #1902.
#  4. Waits for #1902 to merge. Then paste the grant of the FIX text (jack-fix-grant.sh) in another terminal,
#     on counsel's cue; this waits for that grant, or 30 minutes if it does not come.
#  5. Waits for a quiet moment, enters the second `fix` (the hold lifted), then enables the diary again.
# A `fix` marks every forecast then open (re-cut line 40). The decision verb's self-check took about 25 minutes on this
# machine on 7 December and prints nothing; if main moves meanwhile the verb undoes itself and this stops.
# If this stops for any reason after step 1, the diary stays disabled: send counsel what it printed.
# Ctrl-C at any point also leaves the diary disabled. Saved as ~/.cache/jack-hold-fix.sh.
set -u
R=renavondata/jack; RR=renavondata/opencode-runner; PR=1902
X=~/.cache/jack-hold-fix
die() { echo "Stopped: $*"; echo "The diary is left as it is now ($(gh api "repos/$RR/actions/workflows/diary.yml" --jq .state 2>/dev/null)). Send counsel everything printed above."; exit 1; }

command -v pgrep > /dev/null || die "pgrep is not here"
p=$(pgrep -f '/\.cache/jack-hold-fix\.sh'); others=$(printf '%s\n' "$p" | grep -v -x -e "$$" -e '')
[ -z "$others" ] || die "another copy of this paste is running here (process $others)"
if pgrep -f '/\.cache/jack-(grant2?|paste(-read|-open|-replay)?|propose|promote2?)\.sh' > /dev/null; then die "another paste of counsel's is running here"; fi
cd ~/git/jack-guy || die "there is no ~/git/jack-guy"
git switch -q main || die "cannot switch to main"
[ "$(gh api user --jq .login)" = gfrmin ] || die "gh is not signed in as gfrmin"
git pull -q --ff-only || die "main does not fast-forward"
[ -z "$(git status --porcelain)" ] || die "the tree is not clean"
mkdir -p "$X" || die "cannot make $X"
[ "$(gh api "repos/$R/pulls/$PR" --jq .state)" = open ] || die "jack #$PR is not open"

mainlog() { git show origin/main:log.jsonl > "$X/main.jsonl" 2> /dev/null && [ -s "$X/main.jsonl" ] && \
  python3 -c 'import json, sys; [json.loads(l) for l in open(sys.argv[1])]' "$X/main.jsonl" 2> /dev/null; }
fixes() { git fetch -q origin main && mainlog || { echo unread; return; }; python3 -c '
import json, sys
es = [json.loads(l) for l in open(sys.argv[1])]
print(sum(1 for e in es if e["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "fix" and "jack #1902" in str(e["body"].get("subject", ""))))' "$X/main.jsonl"; }
runs_busy() {  # any session, re-proposal or request of counsel's queued or running on the runner
  local s c t=0
  for s in queued in_progress requested waiting pending; do
    c=$(gh api "repos/$RR/actions/runs?status=$s&per_page=100" --jq '[.workflow_runs[]|select(.name=="opencode" or .name=="repropose" or .name=="counsel" or .name=="counsel-sign" or .name=="diary")]|length') || return 0
    t=$((t+c))
  done
  [ "$t" != 0 ]; }
fresh_prs() {  # open jack pull requests opened in the last day, #1902 apart
  gh api "repos/$R/pulls?state=open&per_page=100" --jq "[.[]|select(.number!=$PR and .created_at > \"$(date -u -d '-1 day' +%FT%TZ)\")]|length"; }
quiet_round() {
  local n h prs
  git fetch -q origin main || return 1
  mainlog || return 1
  prs=$(gh api "repos/$R/pulls?state=open&per_page=100" --jq '.[].number') || return 1
  for n in $prs ; do
    h=$(gh api "repos/$R/pulls/$n" --jq .head.sha) || return 1
    git fetch -q origin "$h" 2> /dev/null || git fetch -q origin "+refs/pull/$n/head:refs/remotes/pr/$n" || return 1
    git show "$h:log.jsonl" > "$X/pr.jsonl" 2> /dev/null || continue
    [ "$(stat -c %s "$X/pr.jsonl")" -gt "$(stat -c %s "$X/main.jsonl")" ] || continue
    cmp -s <(head -c "$(stat -c %s "$X/main.jsonl")" "$X/pr.jsonl") "$X/main.jsonl" || continue
    [ "$(tail -n 1 "$X/pr.jsonl" | python3 -c 'import json, sys; print(json.load(sys.stdin)["type"])')" = merge ] && return 1
  done
  python3 -c '
import json, sys
es = [json.loads(l) for l in open(sys.argv[1])]
last = max((i for i, e in enumerate(es) if e["type"] == "merge"), default=-1)
sys.exit(1 if any(e["type"] == "resolution" for e in es[last + 1:]) else 0)' "$X/main.jsonl"
}
enter_fix() {  # $1: the subject. Three quiet rounds running, then the verb.
  local q=0
  while :; do
    if quiet_round && ! runs_busy && ! pgrep -f '/\.cache/jack-fix-grant\.sh' > /dev/null; then q=$((q+1)); else q=0; fi
    [ "$q" -ge 3 ] && break
    echo "   waiting ($(date -u +%H:%MZ): ${q} quiet round(s) of 3). You may leave this."
    sleep 30
  done
  git pull -q --ff-only || die "main does not fast-forward; nothing entered"
  quiet_round || { q=0; enter_fix "$1"; return; }
  echo "   entering the fix: the verb signs, then runs the judge's self-check, which can take half an hour and prints nothing"
  tools/jack decision fix "$1" || die "the fix was refused"
  git pull -q --ff-only || die "main does not fast-forward after the fix"
}

case "$(fixes)" in
  0) ;;
  unread) die "main's log could not be read; nothing done";;
  *) die "main's log already holds a fix of his naming jack #$PR; nothing done";;
esac

# 1. The hold.
gh workflow disable diary -R "$RR" || die "the diary could not be disabled; nothing else done"
T0=$(date -u +%H:%MZ)
echo "1. diary disabled at $T0"
for s in queued requested waiting pending; do
  for id in $(gh api "repos/$RR/actions/runs?status=$s&per_page=100" --jq '.workflow_runs[]|select(.name=="diary")|.id'); do
    gh run cancel "$id" -R "$RR" > /dev/null && echo "   diary run $id ($s) cancelled"
  done
done

# 2. The lane drains.
while :; do
  b=""; runs_busy && b="a session or request is queued or running"
  [ -z "$b" ] && [ "$(fresh_prs)" != 0 ] && b="a pull request opened in the last day is still open"
  [ -z "$b" ] && ! quiet_round && b="a merge is in progress or a resolution follows the last merge"
  [ -z "$b" ] && break
  echo "2. draining ($(date -u +%H:%MZ): $b). You may leave this."
  sleep 30
done

# 3. The first fix: the hold made.
enter_fix "held the diary of renavondata/opencode-runner (gh workflow disable diary) from $T0 on 7 Dec 2026, at my word of that day under transcripts/RECUT-C2-20261206.md line 61, until counsel's proposal of transcripts/FIX-20261207-proposal-check.md (jack #$PR) has merged"
[ "$(fixes)" = 1 ] || die "the first fix is not on main as entered"
echo "3. entered: the hold. Counsel files the sign of #$PR now."

# 4. The merge.
while [ "$(gh api "repos/$R/pulls/$PR" --jq '.merged_at // ""')" = "" ]; do
  st=$(gh api "repos/$R/pulls/$PR" --jq .state) || { sleep 30; continue; }
  [ "$st" = open ] || die "jack #$PR was closed without merging; the diary stays disabled"
  echo "4. waiting for #$PR to merge ($(date -u +%H:%MZ)). You may leave this."
  sleep 30
done
TM=$(gh api "repos/$R/pulls/$PR" --jq .merged_at)
echo "4. #$PR merged at $TM. Paste the grant of the FIX text now, in another terminal, on counsel's cue; this waits up to 30 minutes for it."
granted() { git fetch -q origin main && mainlog && python3 -c '
import json, sys
w = "read transcripts/FIX-20261207-proposal-check.md at sha256 fb30ba69039bbf07643600699ddcd8d418e2711120421cf69283bdc781084ccb"
es = [json.loads(l) for l in open(sys.argv[1])]
sys.exit(0 if any(e["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "grant" and w in str(e["body"].get("subject", "")) for e in es) else 1)' "$X/main.jsonl"; }
t1=$(( $(date +%s) + 1800 ))
until granted || { [ "$(date +%s)" -ge "$t1" ] && ! pgrep -f '/\.cache/jack-fix-grant\.sh' > /dev/null; }; do
  echo "4. waiting for the grant of the FIX text ($(date -u +%H:%MZ)). You may leave this."
  sleep 30
done

# 5. The second fix: the hold lifted, then the diary enabled.
enter_fix "lifted my hold of the diary of renavondata/opencode-runner made for jack #$PR, which merged at $TM; the diary is enabled again straight after this entry"
[ "$(fixes)" = 2 ] || die "the second fix is not on main as entered; the diary stays disabled"
gh workflow enable diary -R "$RR" || die "the diary could not be enabled; enable it with: gh workflow enable diary -R $RR"
echo "5. entered: the hold lifted; diary enabled at $(date -u +%H:%MZ)"
echo "Done: both fix entries are on main and the diary runs again. Send counsel this line."
