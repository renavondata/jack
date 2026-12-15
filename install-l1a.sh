#!/bin/bash
# The sovereign's install of L1a, transcripts/L1A-20261208-herald.md (granted at seq 11362), as its lines 62-64 order:
# "copy tools/runner/workflows/herald.yml at the main that holds it to the runner's .github/workflows/herald.yml. He then
# enters a decision of kind fix stating it." Counsel's paste, drafted 15 December 2026 (ADVISER.md 788).
# Push ruleset 29485726 on renavondata/opencode-runner ("no push changes a file under .github") has no bypass, so it binds
# his push too. As its own paste says, an install pauses it, pushes, sets it active again, and checks counsel-requests.
#
# Run it as: bash ~/.cache/jack-install-l1a.sh   in a terminal, in the foreground. After its first checks it copies all it
# prints to ~/.cache/jack-install-l1a.log. He may leave it until it prints "Done" or "Stopped"; keep the machine awake.
# If another of counsel's pastes is running here (the hold, ~/.cache/jack-hold-l1a.sh, among them), it stops at once
# with nothing done. The signing key must sign without a prompt.
#  1. On jack's main (C, read once): his grant of L1a's text is on main and the text is there at that hash; the body,
#     helper and shell are there; transcripts/REVIEW-L1A-20261208-herald-code.md begins "VERDICT: PASS"; and no install
#     of his naming install-L1A-20261208 is on main yet. Otherwise it stops with nothing done. The shell's bytes at C
#     are kept, with their SHA-256, X.
#  2. On the runner: the ruleset must be active. If the runner's .github/workflows/herald.yml at its main is already X,
#     nothing is pushed (an earlier run pushed it; X is read from jack's main afresh each run). Otherwise, from a scratch
#     clone at the runner's main, it commits the shell's bytes as that file, prints that it is pausing the ruleset and the
#     command that sets it active, pauses it, pushes to the runner's main (never forced), sets the ruleset active again
#     at once whether or not the push went through, and reads it back, its rules and bypass list unchanged. The pause
#     takes seconds when GitHub answers, up to about five minutes when it is slow; if the ruleset cannot be set
#     active again it keeps trying for about ten minutes, then stops, saying so loudly (the command was printed at
#     the pause). It then reads what the runner's main serves, and on every stop after a pause it reports that,
#     whatever the push's exit said. It also checks whether counsel-requests' .github changed while the ruleset was
#     off, and lists every update of any of the runner's refs from the pause to the re-activation (to now, if GitHub's
#     time of the re-activation cannot be read), by GitHub's activity record, besides the install's own push. A stop after a pause and before that check makes it too.
#     If it shows anything, or cannot be read, or the ruleset is still paused, it stops before the fix and withholds
#     the advice to paste again: tell counsel first.
#  3. It enters his `fix` stating the install, at a quiet moment, within six hours: the decision verb, whose self-check
#     takes about 25 minutes and prints nothing; tried again if refused, three times at most.
# From the push on, the runner's herald runs the shell, which runs the body as it stands on jack's main (L1a, "What it
# costs"). Any forecast still open when the fix is entered scores zero (judge/status.py, the repairs of an open
# forecast). On any stop after a pause it sets the ruleset active first, and says if it could not. If it stops after the
# push and before the fix, paste it again: step 2 then pushes nothing, unless jack's shell has changed since, and step 3
# enters the fix. Ctrl-C stops it, after the GitHub call or push then running (up to two minutes); a verb running then
# undoes itself first. A verb still running after 60 minutes is stopped and counts as refused. `kill` on the paste's
# process waits for a running verb to end, then stops it. Send counsel what it printed.
# Saved as ~/.cache/jack-install-l1a.sh.
{ # bash reads to the closing brace before it runs anything
set -u
export SSH_ASKPASS_REQUIRE=force SSH_ASKPASS=/bin/false   # a key that would prompt fails at once instead
R=renavondata/jack; RR=renavondata/opencode-runner
F=transcripts/L1A-20261208-herald.md
T=70bb30f10e9800a6c918d31891861cd49711f60b207dbca532ad4123ed547ee4   # the text he read and granted (seq 11362)
SHELL_F=tools/runner/workflows/herald.yml; RUNNER_F=.github/workflows/herald.yml
TOK=install-L1A-20261208
IP="installed L1a's shell"   # the install's subject begins so, and names $TOK
NAME="no push changes a file under .github (ADVISER.md 762)"   # the ruleset, by its name
X=~/.cache/jack-install-l1a
OTHERS='/\.cache/jack-(grant2?|grant-texts?|grant-push-cap|fix-grant|hold-fix|hold-bundle(-amend-only)?|hold-l1a|paste(-read|-open|-replay)?|propose|promote2?|ruleset)\.sh'
CHANGED=no     # yes once the runner's file is the shell's bytes; unknown when a push may have landed but cannot be read
PAUSED=no      # yes while this paste may have left the ruleset paused
PAUSE_MADE=no  # yes once this paste has asked GitHub to pause the ruleset
G0=""; RS0=""   # counsel-requests' .github before the pause; the ruleset's target, rules, bypass and conditions
T0=""; T1=""    # the pause's and the re-activation's times, GitHub's when they can be read
CRBAD=no; CR_DONE=no   # the pause's check found something; the pause's check has been made
RSID=""; D=""; XS=""; C=""; R1=""
PUSHED=""; RAN=""; VERB=""; VARGS=()
QUIET3=busy    # a merge about to begin is not quiet
reactivate() {  # the ruleset active again, read back; tried for five minutes
  local k
  for k in 1 2 3 4 5 6 7 8 9 10; do
    timeout 60 gh api -X PUT "repos/$RR/rulesets/$RSID" -f enforcement=active > /dev/null 2>&1
    [ "$(timeout 60 gh api "repos/$RR/rulesets/$RSID" --jq .enforcement 2> /dev/null)" = active ] && { PAUSED=no; return 0; }
    sleep 30
  done
  return 1; }
die() {
  local k vr
  trap '' INT TERM
  echo "Stopped ($(date -u '+%F %H:%MZ')): $*"
  if [ "$PAUSED" = yes ]; then
    if reactivate; then echo "The ruleset is active again."
      tp=$(timeout 30 gh api "repos/$RR/rulesets/$RSID" --jq '.updated_at[0:19]' 2> /dev/null) && recent "$tp" && T1=$tp
    else echo "THE RULESET COULD NOT BE SET ACTIVE AGAIN. Set it now: gh api -X PUT repos/$RR/rulesets/$RSID -f enforcement=active"; fi
  fi
  [ -n "$D" ] && rm -rf "$D"
  if [ "$PAUSE_MADE" = yes ]; then
    if [ "$CR_DONE" = no ]; then cr_report || CRBAD=yes; CR_DONE=yes; fi
    if [ "$CHANGED" != yes ]; then
      k=$(runner_sha main)
      if [ -z "$k" ]; then CHANGED=unknown
      elif [ "$k" = "$XS" ]; then CHANGED=yes
      else CHANGED=no; fi
    fi
  fi
  if [ -n "$VERB" ]; then
    echo "Looking on main for the $VERB (up to about six minutes; Ctrl-C does nothing meanwhile)."
    vr=2; for k in 1 2 3; do "${VARGS[@]}" > /dev/null 2>&1; vr=$?; [ "$vr" != 2 ] && break; sleep 20; done
    if [ "$vr" = 1 ]; then sleep 30; "${VARGS[@]}" > /dev/null 2>&1; k=$?; [ "$k" = 0 ] && vr=0; [ "$k" = 2 ] && vr=2; fi
    case "$vr" in
      0) echo "The $VERB stating the install is on main.";;
      2) echo "A $VERB was being entered; whether it reached main is not known. Paste nothing until counsel has read main.";;
      *) echo "The $VERB stating the install is not on main.";;
    esac
  fi
  case "$CHANGED" in
    yes) if [ "$CRBAD" = yes ]; then echo "The runner's main serves the shell's bytes as $RUNNER_F, but see the finding above: paste nothing until counsel has read it."
         else echo "The runner's main serves the shell's bytes as $RUNNER_F: the install is made on the runner. If the fix is not on main and counsel agrees, paste this again to enter it."; fi;;
    unknown) echo "Whether the runner's main serves the shell's bytes could not be read. Paste nothing until counsel has read the runner.";;
    *) if [ "$PAUSE_MADE" = yes ]; then echo "The runner's main does not serve the shell's bytes: nothing is installed."
       else echo "This paste changed nothing on the runner."; fi;;
  esac
  if [ -n "$RAN" ] && git -C ~/git/jack-guy rev-parse -q --verify origin/main > /dev/null 2>&1; then
    if ! git -C ~/git/jack-guy merge-base --is-ancestor HEAD origin/main 2> /dev/null || [ -n "$(git -C ~/git/jack-guy status --porcelain)" ]; then
      echo "~/git/jack-guy holds a commit or a change not on GitHub's main (a verb may have been cut off). Push nothing from it."
    fi
  fi
  echo "Send counsel everything printed above before pasting anything again."; exit 1; }
trap 'die "interrupted (Ctrl-C)"' INT
trap 'die "ended by a signal"' TERM
trap '' HUP PIPE
case "$(trap -p INT)" in *die*) ;; *) echo "Stopped: Ctrl-C cannot reach this paste (it was started with interrupts ignored); paste it in a terminal, in the foreground; nothing done"; exit 1;; esac

command -v pgrep > /dev/null || die "pgrep is not here, so this cannot tell whether another paste is running; nothing done"
MYPG=$(ps -o pgid= -p $$ | tr -d ' ')
[ -n "$MYPG" ] || die "this paste's own process group could not be read; nothing done"
procs() {  # bash processes whose command line matches $1, outside this paste's own process group
  local q
  for q in $(pgrep -f "$1"); do
    [ "$(ps -o pgid= -p "$q" 2> /dev/null | tr -d ' ')" = "$MYPG" ] && continue
    [ "$(ps -o comm= -p "$q" 2> /dev/null)" = bash ] && echo "$q"
  done; return 0; }
others=$(procs '/\.cache/jack-install-l1a\.sh'); others=$(echo $others)
[ -z "$others" ] || die "another copy of this paste is running here (process $others); nothing done"
[ -n "$(procs "$OTHERS")" ] && die "another paste of counsel's is running here; let it end or Ctrl-C it, then paste this again; nothing done"
[ "$(gh api user --jq .login)" = gfrmin ] || die "gh is not signed in as gfrmin; nothing done"
git -C ~/git/jack-guy rev-parse --git-dir > /dev/null 2>&1 || die "there is no ~/git/jack-guy; nothing done"
exec > >(trap '' INT HUP TERM; exec tee -p -a ~/.cache/jack-install-l1a.log) 2>&1
keytest() {  # 0 when the key the verb uses signs now, without a prompt
  local d r
  d=$(mktemp -d) || return 1
  echo key-test > "$d/t"
  timeout 30 setsid -w ssh-keygen -Y sign -f "${JACK_KEY:-$HOME/.ssh/id_ed25519}" -n core-entry "$d/t" < /dev/null > /dev/null 2>&1; r=$?
  rm -rf "$d"; return "$r"; }
keytest || die "the signing key (${JACK_KEY:-$HOME/.ssh/id_ed25519}) did not sign without a prompt; load it into ssh-agent with no time limit and paste this again; nothing done"
timeout 60 git -C ~/git/jack-guy ls-remote -q origin main > /dev/null 2>&1 || die "git cannot reach GitHub from ~/git/jack-guy without a prompt; nothing done"
echo "Started $(date -u '+%F %H:%MZ'). Paste nothing else in ~/git/jack-guy until this prints Done or Stopped."

cd ~/git/jack-guy || die "there is no ~/git/jack-guy; nothing done"
git switch -q main || die "cannot switch to main; nothing done"
timeout 120 git pull -q --ff-only || die "main could not be pulled (it may not fast-forward); nothing done"
[ -z "$(git status --porcelain)" ] || die "the tree is not clean; nothing done"
mkdir -p "$X" || die "cannot make $X; nothing done"
mainlog() { git show origin/main:log.jsonl > "$X/main.jsonl" 2> /dev/null && [ -s "$X/main.jsonl" ] && \
  python3 -c 'import json, sys; [json.loads(l) for l in open(sys.argv[1])]' "$X/main.jsonl" 2> /dev/null; }
# A merge under way, as counsel's pastes test it: pull request $1 is open and not a draft, its live head's log
# holds main's as a byte prefix and ends in a merge entry main lacks, made within 120 minutes, and its checks have not
# failed. 0: under way; 3: about to be, by the herald's own test (base main, its log ending in a proposal, its judge
# and tests runs both success, the later of them within the last 30 minutes), so the herald may merge it within ten
# minutes; 1: neither; 2: unread (callers take it as under way). main.jsonl must be fresh.
ends_in_merge() {
  local st h ts e c ty
  st=$(timeout 60 gh api "repos/$R/pulls/$1" --jq '.state + " " + (.draft | tostring) + " " + .base.ref + " " + .head.sha') || return 2
  [ "${st%% *}" = open ] || return 1
  st=${st#* }; [ "${st%% *}" = false ] || return 1
  st=${st#* }; [ "${st%% *}" = main ] || return 1
  h=${st#* }
  timeout 60 git fetch -q origin "$h" 2> /dev/null || timeout 60 git fetch -q origin "+refs/pull/$1/head:refs/remotes/pr/$1" 2> /dev/null
  git cat-file -e "$h^{commit}" 2> /dev/null || return 2
  git show "$h:log.jsonl" > "$X/pr.jsonl" 2> /dev/null || return 1
  [ "$(stat -c %s "$X/pr.jsonl")" -gt "$(stat -c %s "$X/main.jsonl")" ] || return 1
  cmp -s <(head -c "$(stat -c %s "$X/main.jsonl")" "$X/pr.jsonl" 2> /dev/null) "$X/main.jsonl" || return 1
  ty=$(tail -n 1 "$X/pr.jsonl" | python3 -c 'import json, sys; e = json.load(sys.stdin); print(e["type"], e["ts"])') || return 2
  if [ "${ty%% *}" = proposal ]; then
    c=$(timeout 60 gh api "repos/$R/actions/runs?head_sha=$h&per_page=10" --jq '[.workflow_runs[] | select(.name=="judge" or .name=="tests")] | ([.[].conclusion] | sort | join(",")) + " " + ([.[].updated_at] | max // "")') || return 2
    [ "${c%% *}" = success,success ] || return 1
    e=$(date -d "${c#* }" +%s 2> /dev/null) || return 1
    [ $(( $(date +%s) - e )) -lt 1800 ] && return 3
    return 1
  fi
  [ "${ty%% *}" = merge ] || return 1
  ts=${ty#* }
  e=$(date -d "$ts" +%s 2> /dev/null) || return 1
  [ $(( $(date +%s) - e )) -lt 7200 ] || return 1
  c=$(timeout 60 gh api "repos/$R/commits/$h/check-runs?per_page=100" --jq '[.check_runs[] | select(.conclusion != null and .conclusion != "success" and .conclusion != "neutral" and .conclusion != "skipped")] | length') || return 2
  [ "$c" = 0 ]; }
quiet_round() {  # no merge in progress or about to begin, and no resolution after the last merge; a failed read is not quiet
  local n prs
  timeout 60 git fetch -q origin main 2> /dev/null || return 1
  mainlog || return 1
  prs=$(timeout 60 gh api "repos/$R/pulls?state=open&per_page=100" --jq '.[].number') || return 1
  for n in $prs ; do
    ends_in_merge "$n"
    case $? in 0|2) return 1;; 3) [ "$QUIET3" = busy ] && return 1;; esac
  done
  python3 -c '
import json, sys
es = [json.loads(l) for l in open(sys.argv[1])]
last = max((i for i, e in enumerate(es) if e["type"] == "merge"), default=-1)
sys.exit(1 if any(e["type"] == "resolution" for e in es[last + 1:]) else 0)' "$X/main.jsonl"
}
# enter KIND SUBJECT DEADLINE TEST [ARGS]: one decision of his, entered at a quiet moment (no merge in progress and no
# resolution after the last merge), by the epoch DEADLINE.
# TEST ARGS returns 0 once the entry is on main, 1 while it is not and may be entered, 4 if it cannot be entered,
# 2 when main cannot be read. enter returns 0: on main, seen; 3: the verb pushed it but main could not be read to see
# it; 4: it cannot be entered; 1: not entered (the reason is printed); 5: no quiet lane by the deadline.
# Only 0 and 3 can follow a verb that reported a push (PUSHED names the kind then).
enter() {
  local kind=$1 subj=$2 dl=$3 q t=0 i r k why kw=0; shift 3
  while :; do
    q=0; i=0
    while :; do
      why=""
      quiet_round || why="a merge is in progress or about to begin, a resolution follows the last merge, or main could not be read"
      if [ -z "$why" ]; then q=$((q+1)); else q=0; fi
      [ "$q" -ge 3 ] && break
      [ "$(date +%s)" -ge "$dl" ] && { echo "   no quiet lane for the $kind by its deadline (${why:-quiet round $q of 3, or main could not be pulled or read just before the verb})"; return 5; }
      [ $((i % 10)) = 0 ] && echo "   waiting before the $kind ($(date -u +%H:%MZ): ${why:-quiet round $q of 3}). You may leave this."
      i=$((i+1)); sleep 30
    done
    [ -n "$(procs "$OTHERS")" ] && { echo "   another paste of counsel's is running here"; return 1; }
    [ "$(git branch --show-current)" = main ] || { echo "   the checkout is no longer on main"; return 1; }
    [ -z "$(git status --porcelain)" ] || { echo "   the tree is no longer clean"; return 1; }
    "$@"; r=$?
    [ "$r" = 0 ] && { VERB=""; echo "   the $kind is already on main"; return 0; }
    [ "$r" = 2 ] || VERB=""
    [ "$r" = 4 ] && return 4
    [ "$r" = 2 ] && { sleep 30; continue; }
    quiet_round || continue
    [ $(( dl - $(date +%s) )) -lt 1800 ] && { echo "   less than 30 minutes left before the $kind's deadline; no verb is started"; return 5; }
    timeout 120 git pull -q --ff-only || { echo "   main could not be pulled ($(date -u +%H:%MZ)); waiting again"; sleep 30; continue; }
    if ! keytest; then
      [ "$CHANGED" = no ] && { echo "   the signing key no longer signs without a prompt; no verb is started"; return 1; }
      [ $(( dl - $(date +%s) )) -lt 1800 ] && { echo "   the signing key did not sign without a prompt before the $kind's last half hour"; return 5; }
      [ $((kw % 3)) = 0 ] && echo "   the signing key does not sign without a prompt ($(date -u +%H:%MZ)); load it with: ssh-add ${JACK_KEY:-~/.ssh/id_ed25519}   This waits."
      kw=$((kw+1)); sleep 30; continue
    fi
    echo "   entering the $kind ($(date -u +%H:%MZ)): the verb signs, then runs the judge's self-check, about 25 minutes, printing nothing. Leave it."
    VERB=$kind; VARGS=("$@"); RAN=$kind
    if timeout --foreground -s INT 60m bash -c 'trap "" HUP; exec tools/jack decision "$1" "$2"' _ "$kind" "$subj"; then
      PUSHED=$kind
      for k in 1 2 3 4 5 6 7 8 9 10; do "$@"; r=$?; [ "$r" = 0 ] && { VERB=""; return 0; }; sleep 30; done
      VERB=""; echo "   the verb pushed the $kind, but main could not be read to see it"; return 3
    fi
    t=$((t+1))
    if [ "$t" -ge 3 ]; then
      sleep 30; "$@"; r=$?; [ "$r" = 0 ] && { VERB=""; echo "   the $kind is on main after all"; return 0; }
      [ "$r" = 2 ] || VERB=""
      echo "   the $kind was refused three times"; return 1
    fi
    echo "   the $kind was refused (above); it is tried again once the lane is quiet"
  done
}
installs() {  # his fixes on main whose subject begins $IP and names $TOK; or unread
  local c
  timeout 60 git fetch -q origin main 2> /dev/null && mainlog || { echo unread; return; }
  c=$(TOK="$TOK" IP="$IP" python3 -c '
import json, os, sys
es = [json.loads(l) for l in open(sys.argv[1])]
print(sum(1 for e in es if e["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "fix" and str(e["body"].get("subject", "")).startswith(os.environ["IP"]) and os.environ["TOK"] in str(e["body"].get("subject", ""))))' "$X/main.jsonl" 2> /dev/null)
  case "$c" in ''|*[!0-9]*) echo unread;; *) echo "$c";; esac; }
installs_read() { local k c; for k in 1 2 3 4 5 6 7 8 9 10; do c=$(installs); [ "$c" != unread ] && break; sleep 30; done; echo "$c"; }
installed() { local c; c=$(installs); [ "$c" = unread ] && return 2; [ "$c" -ge 1 ] && return 0; return 1; }
seqs() {  # the log positions (seq) of his fixes whose subject begins $IP and names $TOK
  git show origin/main:log.jsonl 2> /dev/null | TOK="$TOK" IP="$IP" python3 -c '
import json, os, sys
print(" ".join(str(i) for i, l in enumerate(sys.stdin) if (e := json.loads(l))["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "fix" and str(e["body"].get("subject", "")).startswith(os.environ["IP"]) and os.environ["TOK"] in str(e["body"].get("subject", ""))))' 2> /dev/null; }
runner_sha() {  # the SHA-256 of the runner's $RUNNER_F at ref $1; nothing if unread
  local f s
  f=$(mktemp) || return 1
  timeout 60 gh api -H 'Accept: application/vnd.github.raw' "repos/$RR/contents/$RUNNER_F?ref=$1" > "$f" 2> /dev/null && s=$(sha256sum < "$f" | cut -c1-64)
  rm -f "$f"; [ -n "${s:-}" ] && echo "$s"; }
cr_github() {  # the tree id of .github on counsel-requests, read up to three times; nothing if unread
  local t g k
  for k in 1 2 3; do
    t=$(timeout 60 gh api "repos/$RR/commits/counsel-requests" --jq .commit.tree.sha 2> /dev/null) && \
      g=$(timeout 60 gh api "repos/$RR/git/trees/$t" --jq '.tree[] | select(.path == ".github") | .sha' 2> /dev/null) && \
      [ -n "$g" ] && { echo "$g"; return 0; }
    sleep 10
  done
  return 1; }
recent() {  # 0 when the GitHub time $1 (YYYY-MM-DDTHH:MM:SS) lies within ten minutes of this machine's clock
  local e
  e=$(date -u -d "${1}Z" +%s 2> /dev/null) || return 1
  [ $(( $(date +%s) - e )) -le 600 ] && [ $(( e - $(date +%s) )) -le 600 ]; }
cr_report() {  # after a pause: 0 when counsel-requests' .github is as before, no ref of the runner was updated from T0 to T1
  local g a t1 # but by the install's own push (refs/heads/main to R1), and the ruleset is active; prints what it found
  t1=${T1:-9999-12-31T23:59:59}   # without GitHub's time of the re-activation, the window is left open: noise, never a miss
  sleep 45   # the activity record may lag a push by some seconds
  g=$(cr_github) || g=""
  a=$(timeout 60 gh api "repos/$RR/activity?per_page=100&time_period=day" --jq "[.[] | select(.timestamp[0:19] >= \"$T0\" and .timestamp[0:19] <= \"$t1\" and ((.ref == \"refs/heads/main\" and .after == \"$R1\") | not)) | \"\(.activity_type) \(.ref) by \(.actor.login) at \(.timestamp)\"] | join(\"; \")" 2> /dev/null) || a="(unread)"
  if [ -z "$G0" ] || [ -z "$g" ]; then echo "   COUNSEL-REQUESTS' .github COULD NOT BE READ before or after the pause; tell counsel before anything else"; return 1; fi
  if [ "$G0" != "$g" ]; then echo "   COUNSEL-REQUESTS' .github CHANGED WHILE THE RULESET WAS PAUSED ($G0 to $g); tell counsel before anything else"; return 1; fi
  if [ "$a" = "(unread)" ]; then echo "   THE RUNNER'S REF UPDATES SINCE THE PAUSE COULD NOT BE READ; tell counsel before anything else"; return 1; fi
  if [ -n "$a" ]; then echo "   REFS OF THE RUNNER UPDATED SINCE THE PAUSE, BESIDES THE INSTALL'S PUSH: $a; tell counsel before anything else"; return 1; fi
  if [ "$PAUSED" = yes ]; then echo "   counsel-requests' .github is unchanged and no other ref was updated so far, but THE RULESET IS STILL PAUSED; tell counsel before anything else"; return 1; fi
  echo "   counsel-requests' .github is unchanged, and no ref of the runner was updated during the pause but by the install's push"; return 0; }

# 1. jack's main.
mainlog || die "main's log could not be read; nothing done"
C=$(git rev-parse origin/main) || die "main's commit could not be read; nothing done"
W="read $F at sha256 $T" python3 -c '
import json, os, sys
es = [json.loads(l) for l in open(sys.argv[1])]
sys.exit(0 if any(e["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "grant" and os.environ["W"] in str(e["body"].get("subject", "")) for e in es) else 1)' "$X/main.jsonl" \
  || die "his grant of $F at $T is not on main's log; nothing done"
[ "$(git show "$C:$F" 2> /dev/null | sha256sum | cut -c1-64)" = "$T" ] || die "$F on main is not the text he granted; nothing done"
for p in tools/runner/herald.sh tools/runner/gh-as-app "$SHELL_F"; do
  git cat-file -e "$C:$p" 2> /dev/null || die "$p is not on main at ${C:0:8}: the body has not merged; nothing done"
done
[ "$(git show "$C:transcripts/REVIEW-L1A-20261208-herald-code.md" 2> /dev/null | head -c 13)" = "VERDICT: PASS" ] \
  || die "transcripts/REVIEW-L1A-20261208-herald-code.md on main does not begin VERDICT: PASS; nothing done"
case "$(installs_read)" in
  0) ;;
  unread) die "main's log could not be read; nothing done";;
  *) die "main's log already holds his install naming $TOK (seq $(seqs)); nothing done";;
esac
git show "$C:$SHELL_F" > "$X/herald.yml" || die "the shell could not be read at ${C:0:8}; nothing done"
XS=$(sha256sum < "$X/herald.yml" | cut -c1-64)
echo "1. jack main ${C:0:8}: his grant is there, the body is there; the shell's SHA-256 is $XS, last changed by $(git log -1 --format='%h %an: %s' "$C" -- "$SHELL_F" | cut -c1-100)"

# 2. The runner.
RSID=$(timeout 60 gh api "repos/$RR/rulesets?per_page=100&targets=push" --jq "[.[] | select(.source_type == \"Repository\" and .name == \"$NAME\" and .target == \"push\") | .id] | first // \"\"" 2> /dev/null)
case "$RSID" in ''|*[!0-9]*) die "the runner's push ruleset could not be found; nothing done";; esac
en=$(timeout 60 gh api "repos/$RR/rulesets/$RSID" --jq .enforcement 2> /dev/null) || en="unread"
[ "$en" = active ] || die "ruleset $RSID is not active now ($en); counsel must look before any install; nothing done"
RS0=$(timeout 60 gh api "repos/$RR/rulesets/$RSID" --jq '[.target, .rules, (.bypass_actors // []), .conditions] | tojson' 2> /dev/null) || RS0=""
[ -n "$RS0" ] || die "ruleset $RSID could not be read whole; nothing done"
R0=$(timeout 60 gh api "repos/$RR/git/ref/heads/main" --jq .object.sha 2> /dev/null) || die "the runner's main could not be read; nothing done"
now=$(runner_sha "$R0")
[ -n "$now" ] || die "the runner's $RUNNER_F could not be read at ${R0:0:8}; nothing done"
if [ "$now" = "$XS" ]; then
  CHANGED=yes; R1=$R0
  echo "2. the runner's $RUNNER_F at ${R0:0:8} is already the shell's bytes; nothing pushed"
else
  G0=$(cr_github) || die "counsel-requests' .github could not be read before the pause; nothing done"
  D=$(mktemp -d) || die "no scratch directory; nothing done"
  gh repo clone "$RR" "$D/r" -- -q --depth 1 || die "the scratch clone of the runner failed; nothing done"
  cd "$D/r" || die "the scratch clone is missing; nothing done"
  git config core.hooksPath /dev/null
  [ "$(git rev-parse HEAD)" = "$R0" ] || die "the runner's main moved while it was cloned; paste this again; nothing done"
  cp "$X/herald.yml" "$RUNNER_F" || die "the shell could not be copied into the clone; nothing done"
  git add "$RUNNER_F" && git -c commit.gpgsign=false commit -q --no-verify -m "Install L1a's shell: $SHELL_F at jack main $C (sha256 $XS), under $F (granted, seq 11362)" \
    || die "the install commit could not be made; nothing done"
  R1=$(git rev-parse HEAD)
  T0=$(date -u -d '-900 seconds' +%FT%T)   # wide, for a clock that runs fast; GitHub's own time of the pause replaces it once read
  echo "2. pausing ruleset $RSID ($(date -u +%H:%M:%SZ)). If \"set active again\" does not follow, run at once: gh api -X PUT repos/$RR/rulesets/$RSID -f enforcement=active"
  PAUSED=yes; PAUSE_MADE=yes
  timeout 60 gh api -X PUT "repos/$RR/rulesets/$RSID" -f enforcement=disabled > /dev/null || die "the ruleset could not be paused, or GitHub did not answer; nothing pushed"
  tp=$(timeout 30 gh api "repos/$RR/rulesets/$RSID" --jq '.updated_at[0:19]' 2> /dev/null) && recent "$tp" && T0=$tp
  timeout 120 git -c push.gpgSign=false push -q --no-verify origin HEAD:main; pr=$?
  reactivate || die "the push exited $pr, and the ruleset could not be set active again"
  tp=$(timeout 30 gh api "repos/$RR/rulesets/$RSID" --jq '.updated_at[0:19]' 2> /dev/null) && recent "$tp" && T1=$tp
  rs=$(timeout 60 gh api "repos/$RR/rulesets/$RSID" --jq '[.target, .rules, (.bypass_actors // []), .conditions] | tojson' 2> /dev/null) || rs=""
  echo "2. ruleset $RSID set active again ($(date -u +%H:%MZ))"
  [ "$rs" = "$RS0" ] || die "ruleset $RSID reads back with other rules, bypass or conditions than before the pause (${rs:-unread})"
  cd ~/git/jack-guy || die "there is no ~/git/jack-guy"
  rm -rf "$D"; D=""
  for k in 1 2 3 4 5 6; do now=$(runner_sha main); [ "$now" = "$XS" ] && break; sleep 20; done
  if [ "$now" = "$XS" ]; then CHANGED=yes
  elif [ -z "$now" ]; then CHANGED=unknown; die "the push exited $pr, and what the runner's main serves could not be read"
  else die "the push exited $pr, and the runner's main does not serve the shell's bytes"; fi
  [ "$pr" = 0 ] || echo "   note: the push exited $pr, yet the runner's main serves the shell's bytes"
  RM=$(timeout 60 gh api "repos/$RR/git/ref/heads/main" --jq .object.sha 2> /dev/null) || RM=""
  [ "$RM" = "$R1" ] || die "the runner's main is at ${RM:-(unread)}, not the install commit $R1; the fix is not entered"
  if cr_report; then CR_DONE=yes; else CR_DONE=yes; CRBAD=yes; die "something changed on the runner while the ruleset was paused, or could not be read (above); the fix is not entered"; fi
  echo "2. pushed: runner main ${R1:0:8} serves the shell's bytes"
fi

# 3. His fix stating the install.
IS="$IP ($TOK): copied $SHELL_F at jack main $C (sha256 $XS) to $RUNNER_F of $RR at its commit $R1, as $F lines 62-64 order (granted, seq 11362)"
enter fix "$IS" $(( $(date +%s) + 21600 )) installed; r=$?
if [ "$r" != 0 ] && [ "$r" != 3 ]; then
  case "$(installs_read)" in
    unread) [ -n "$VERB" ] && die "whether the fix reached main is not known: main's log could not be read"
            die "the fix could not be entered";;
    0) die "the fix could not be entered";;
  esac
fi
VERB=""
echo "Done ($(date -u '+%F %H:%MZ')): the shell is installed (runner ${R1:0:8}, sha256 ${XS:0:12}) and his fix stating it is seq $(seqs). Send counsel this line."
exit 0
}
