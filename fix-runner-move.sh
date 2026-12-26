#!/bin/bash
# His `fix` for the move of the runners on 25 December 2026, entered late, in one paste. ADVISER.md 1242 to 1244.
#
# Why. transcripts/RECUT-C2-reversible-20261215.md, which he granted, line 23: "Changes to steel and to the runner's
# workflows are his acts, each a `fix`, which zeroes the forecasts then open (a meeting's included) unless a window
# registers it"; line 40 names among his acts "a user of the lane's own, with the runner's services moved to it". On
# 25 December he merged gfrmin/ops #455, #460 and #472 and moved the runners to that user; no `fix` was entered (his last
# entry on main is seq 12010, of 21 December). The ops plan of the move (docs/superpowers/plans/
# 2026-12-23-jack-runner-user.md, section 5, point 1) gives this entry as his.
#
# What it marks. No window registers it: CAP3-20261221 is not a window (judge/status.py line 284, WINDOW_NAMES). So it
# marks every forecast open when it is entered, and a marked forecast counts 0 (judge/status.py item_process). It prints
# how many are open, and whose, before it enters anything. It is a late report, as every repair after the first item is.
#
# Its order beside his sitting (jack-grant-sitting.sh). Either order is lawful, and neither changes what this marks but
# by the minute it is entered: a grant is not a repair, and a push clears only a window's fixes (item_process). The two
# pastes do not run together: each refuses to start, and to enter anything, while another ~/.cache/jack-*.sh runs here.
# So paste this one when the sitting has printed its Done line, or before starting the sitting, as suits him.
#
# What it does, in order. He may leave it once step 1 has passed. Keep the machine awake.
#   1. Checks: no other paste of counsel's running here, ~/git/jack-guy on a clean main, gh as gfrmin, and no `fix` of
#      his on main already naming the move. It makes a trial signature with his key ($JACK_KEY, else ~/.ssh/id_ed25519,
#      as tools/jack signs) with no terminal. If that fails, the key has a passphrase and is in no agent: in a terminal
#      it asks for the passphrase once, keeps the key in an agent until it ends (14 hours at most) and takes it out
#      again at the end; with no terminal it stops. It prints the forecasts open now.
#   2. Waits for a merge to begin and land, then three quiet rounds, as the sitting's grants do; twelve hours at most.
#   3. Prints the forecasts open at that moment, then enters the `fix`. The verb signs, then runs the judge's self-check,
#      which prints nothing while it runs (15 to 25 minutes). If main moves under it, the verb undoes itself and this
#      tries again after the next merge, three tries in all.
#   4. Checks the entry is on main as entered, and prints its seq.
# Ctrl-C before step 3's verb enters nothing. It is saved as ~/.cache/jack-fix-runner-move.sh.
{ # bash reads to the closing brace before it runs anything
set -u
R=renavondata/jack; RR=renavondata/opencode-runner
TRIES=3
X=~/.cache/jack-fix-runner-move
MARK="from user g to the system user jack-runner"
SUBJ="moved the three runners of $RR on steel (steel-opencode, steel-opencode-2, steel-herald) $MARK, as steel-jack-1, steel-jack-2 and steel-jack-herald, and g's timers herald-tick and jack-diary to the system timers jack-tick@herald and jack-tick@diary, with the keys of builder-2, reviewer-2, herald-2 and counsel-3, the court App's files and counsel's token copied to it and the model keys to /etc/jack-runner/1.env and 2.env (gfrmin/ops #455, #460 and #472, merged 2026-12-25 from 11:26Z to 11:55Z; its first entry on jack, seq 12940, at 2026-12-25T12:22:25Z), under transcripts/RECUT-C2-reversible-20261215.md line 40, \"a user of the lane's own, with the runner's services moved to it\"; entered late, on "
die() { echo "Stopped: $*"; echo "Send counsel everything printed above before pasting anything again."; exit 1; }

alone() {  # stops unless no other paste of counsel's (any ~/.cache/jack-*.sh), and no other copy of this one, is
  local all mine x others  # running here. Never call it in $(...): a subshell of this script would count as another copy.
  all=$(pgrep -f '/\.cache/jack-[a-z0-9-]+\.sh')
  mine=$(pgrep -f '/\.cache/jack-fix-runner-move\.sh')
  x=$(comm -23 <(printf '%s\n' "$all" | grep -v -x -e '' | sort) <(printf '%s\n' "$mine" | grep -v -x -e '' | sort) | tr '\n' ' ')
  [ -z "${x// /}" ] || die "another paste of counsel's is running here (process $x); $1"
  others=$(printf '%s\n' "$mine" | grep -v -x -e "$$" -e '')
  [ -z "$others" ] || die "another copy of this paste is running here (process $others); $1"
}
command -v pgrep > /dev/null || die "pgrep is not here, so this cannot tell whether another paste is running"
alone "nothing entered"
cd ~/git/jack-guy || die "there is no ~/git/jack-guy"
git switch -q main || die "cannot switch to main"
[ "$(gh api user --jq .login)" = gfrmin ] || die "gh is not signed in as gfrmin"
git pull -q --ff-only || die "main does not fast-forward"
[ -z "$(git status --porcelain)" ] || die "the tree is not clean"
mkdir -p "$X" || die "cannot make $X"

mainlog() { git show origin/main:log.jsonl > "$X/main.jsonl" 2> /dev/null && [ -s "$X/main.jsonl" ] && \
  python3 -c 'import json, sys; [json.loads(l) for l in open(sys.argv[1])]' "$X/main.jsonl" 2> /dev/null; }
fixed() {  # prints the seq of his fix naming the move, none, or unread
  git fetch -q origin main && mainlog || { echo unread; return; }
  MARK="$MARK" python3 -c '
import json, os, sys
es = [json.loads(l) for l in open(sys.argv[1])]
f = [e["seq"] for e in es if e["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "fix" and os.environ["MARK"] in str(e["body"].get("subject", ""))]
print(f[0] if f else "none")' "$X/main.jsonl"; }
open_now() {  # the forecasts open on main now: no resolution, resolves_by not passed; by proposer
  git fetch -q origin main && mainlog || { echo "(main's log could not be read)"; return; }
  python3 -c '
import collections, datetime, json, sys
es = [json.loads(l) for l in open(sys.argv[1])]
now = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
done = {e["body"]["forecast"] for e in es if e["type"] == "resolution"}
o = [e for e in es if e["type"] == "forecast" and e["seq"] not in done and e["body"]["resolves_by"] >= now]
by = collections.Counter(e["proposer"] for e in o)
print(len(o), "open at", now, "(" + ", ".join(f"{n} of {p}" for p, n in sorted(by.items())) + ")" if o else "")' "$X/main.jsonl"; }
quiet_round() {
  local n h s c t=0 prs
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
  for s in queued in_progress requested waiting pending; do
    c=$(gh api "repos/$RR/actions/runs?status=$s&per_page=100" --jq '[.workflow_runs[]|select(.name=="counsel")]|length') || return 1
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
# A merge under way, as the sitting reads it: 0 yes, 1 no, 2 unread (taken as still under way).
is_merging() {
  local n=$1 h ts c st e
  git fetch -q origin main && mainlog || return 2
  st=$(gh api "repos/$R/pulls/$n" --jq '.state + " " + (.draft | tostring) + " " + .head.sha') || return 2
  [ "${st%% *}" = open ] || return 1
  st=${st#* }; [ "${st%% *}" = false ] || return 1
  h=${st#* }
  git fetch -q origin "$h" 2> /dev/null || git fetch -q origin "+refs/pull/$n/head:refs/remotes/pr/$n" || return 2
  git show "$h:log.jsonl" > "$X/pr.jsonl" 2> /dev/null || return 1
  [ "$(stat -c %s "$X/pr.jsonl")" -gt "$(stat -c %s "$X/main.jsonl")" ] || return 1
  cmp -s <(head -c "$(stat -c %s "$X/main.jsonl")" "$X/pr.jsonl") "$X/main.jsonl" || return 1
  ts=$(tail -n 1 "$X/pr.jsonl" | python3 -c 'import json, sys; e = json.load(sys.stdin); print(e["ts"] if e["type"] == "merge" else "")') || return 2
  [ -n "$ts" ] || return 1
  e=$(date -d "$ts" +%s 2> /dev/null) || return 1
  [ $(( $(date +%s) - e )) -lt 7200 ] || return 1
  c=$(gh api "repos/$R/commits/$h/check-runs?per_page=100" --jq '[.check_runs[] | select(.conclusion != null and .conclusion != "success" and .conclusion != "neutral" and .conclusion != "skipped")] | length') || return 2
  [ "$c" = 0 ]
}
merging() {
  local n ns
  ns=$(gh api "repos/$R/pulls?state=open&per_page=100" --jq '.[].number') || return 0
  for n in $ns ; do
    is_merging "$n" && { echo "$n"; return 0; }
  done
  return 0
}
# A merge begun and landed, main moved; then three quiet rounds. Twelve hours at most.
after_merge() {
  local i n r L0 q why S0
  S0=$(date +%s)
  while :; do
    i=0; n=""
    while :; do
      [ $(( $(date +%s) - S0 )) -ge 43200 ] && die "no merge began and landed within 12 hours; nothing entered"
      n=$(merging) || n=""
      [ -n "$n" ] && break
      [ $((i % 5)) = 0 ] && echo "2. waiting for a merge to begin ($(date -u +%H:%MZ)). You may leave this."
      i=$((i+1)); sleep 60
    done
    L0=$(wc -l < "$X/main.jsonl")
    echo "2. a merge is under way: pull request #$n ($(date -u +%H:%MZ))"
    i=0
    while :; do
      [ $(( $(date +%s) - S0 )) -ge 43200 ] && die "pull request #$n had not ended within 12 hours; nothing entered"
      is_merging "$n"; r=$?
      [ "$r" = 1 ] && break
      [ $((i % 5)) = 0 ] && echo "2. waiting for #$n to end ($(date -u +%H:%MZ)). You may leave this."
      i=$((i+1)); sleep 60
    done
    if git fetch -q origin main && mainlog && [ "$(wc -l < "$X/main.jsonl")" -gt "$L0" ]; then
      echo "2. #$n has ended and main has moved ($(date -u +%H:%MZ))"; break
    fi
    echo "2. #$n has ended but main has not moved, or could not be read ($(date -u +%H:%MZ)); waiting for the next merge. You may leave this."
    sleep 60
  done
  q=0
  while :; do
    [ $(( $(date +%s) - S0 )) -ge 43200 ] && die "no quiet minute and a half within 12 hours; nothing entered"
    why=""
    quiet_round || why="a merge is in progress, a request of counsel's is in flight, or a resolution follows the last merge"
    if [ -z "$why" ]; then q=$((q+1)); else q=0; fi
    [ "$q" -ge 3 ] && return 0
    echo "2. waiting ($(date -u +%H:%MZ): ${why:-quiet round $q of 3}). You may leave this."
    sleep 30
  done
}

# His key signs with no prompt, or is put in an agent now while he is here (ADVISER 1246, X1).
KEY=${JACK_KEY:-$HOME/.ssh/id_ed25519}
ADDED=no; OWN=no
unload() {
  [ "$ADDED" = yes ] && ssh-add -d "$KEY.pub" > /dev/null 2>&1 && echo "   your key is out of the agent again"
  [ "$OWN" = yes ] && ssh-agent -k > /dev/null 2>&1
  ADDED=no; OWN=no
}
trial() {  # a signature with no terminal, as the verb will make it after the wait: 0 if it signs
  local r
  rm -f "$X/trial" "$X/trial.sig"; echo trial > "$X/trial" || return 1
  SSH_ASKPASS_REQUIRE=never setsid -w ssh-keygen -Y sign -f "$KEY" -n jack-trial "$X/trial" < /dev/null > /dev/null 2>&1; r=$?
  rm -f "$X/trial" "$X/trial.sig"
  return $r
}
keycheck() {
  command -v setsid > /dev/null || die "setsid is not here, so this cannot try your key; nothing entered"
  [ -r "$KEY" ] && [ -r "$KEY.pub" ] || die "your key $KEY, or its .pub, is not here; nothing entered"
  trial && { echo "1. your key signs with no prompt"; return 0; }
  [ -t 0 ] && [ -t 1 ] || die "your key $KEY needs its passphrase, and this paste has no terminal to ask for it; paste it in a terminal; nothing entered"
  if [ -z "${SSH_AUTH_SOCK:-}" ] || { ssh-add -l > /dev/null 2>&1; [ $? = 2 ]; }; then
    eval "$(ssh-agent -s)" > /dev/null || die "cannot start an agent for your key; nothing entered"
    OWN=yes
  fi
  echo "1. your key has a passphrase. It is asked for once now, and the key is kept in an agent until this paste ends (14 hours at most)."
  ssh-add -t 50400 "$KEY" || die "the key was not put in the agent; nothing entered"
  ADDED=yes
  trial || die "your key still does not sign with no prompt; nothing entered"
  echo "1. your key now signs with no prompt. You may leave this."
}
trap unload EXIT
keycheck

# 1. Not already entered; what is open now.
case "$(fixed)" in
  none) ;;
  unread) die "main's log could not be read; nothing entered";;
  *) die "main's log already holds a fix of his naming the move (seq $(fixed)); nothing entered";;
esac
echo "1. no fix of his on main names the move. Forecasts on main: $(open_now)"
echo "   The fix will read: $SUBJ$(LC_ALL=C date -u '+%-d %b %Y') (the date it is entered)"

# 2 and 3. After a merge and three quiet rounds, the fix; three tries if main moves under the verb.
k=0
while :; do
  k=$((k+1))
  after_merge
  alone "nothing entered"
  [ "$(git branch --show-current)" = main ] || die "the checkout is no longer on main; nothing entered"
  [ -z "$(git status --porcelain)" ] || die "the tree is no longer clean; nothing entered"
  git pull -q --ff-only || die "main does not fast-forward; nothing entered"
  [ "$(fixed)" = none ] || die "main's log now holds a fix of his naming the move, or could not be read; nothing entered"
  echo "3. forecasts on main now: $(open_now). Entering the fix (try $k of $TRIES): the verb signs, then runs the judge's self-check, which prints nothing for 15 to 25 minutes."
  if tools/jack decision fix "$SUBJ$(LC_ALL=C date -u '+%-d %b %Y')"; then break; fi
  git pull -q --ff-only || die "the verb refused, and main does not fast-forward"
  [ "$(fixed)" = none ] || break
  [ "$k" -ge "$TRIES" ] && die "the verb refused $TRIES times; nothing entered"
  echo "3. the verb refused, main having moved under it, as printed above; trying again after the next merge."
done

# 4. On main as entered.
git pull -q --ff-only || die "main does not fast-forward after the fix"
s=$(fixed)
case "$s" in none|unread) die "the fix is not on main as entered ($s)";; esac
echo "Done: his fix for the move of 25 December is on main at seq $s. Nothing more to do here."
exit 0
}
