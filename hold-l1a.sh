#!/bin/bash
# The sovereign's hold of the diary for L1a's code, and its lift: counsel's paste, drafted 15 December 2026 (ADVISER.md
# 786) and used only at his word, which WORD below names. The re-cut (transcripts/RECUT-C2-20261206.md line 61) plans holds
# for counsel's texts only, and lets L1's code land "as proposals do today". Today the lane merges about one pull request
# in two hours, and each merge closes every other open one as stale (ADVISER.md 786). L1a is not in until four merge:
# its code, its pins, the evidence tool (transcripts/FIX-20261208-evidence-runner.md) and the evidence session's proposal
# (transcripts/L1A-20261208-herald.md line 66). The hold stops the diary filing new sessions, so the lane drains to those.
#
# Two runs, the same file:
#   bash ~/.cache/jack-hold-l1a.sh hold   enters the hold now, and ends. The diary stays disabled after it.
#   bash ~/.cache/jack-hold-l1a.sh lift   lifts it, when counsel says L1a is in (or that the hold should end), and ends.
# Between the two his install of L1a (its own paste) and any other act of his may be made: they do not touch this hold.
# After its first checks, each run copies all it prints to ~/.cache/jack-hold-l1a.log (no "| tee" is needed). He pastes
# it in a terminal, in the foreground, and may leave it until it prints "Done" or "Stopped". Keep the machine awake during
# a run; between the two runs nothing need be kept up. If its terminal closes it goes on, writing to the log only. Paste nothing else in ~/git/jack-guy meanwhile. If another of
# counsel's pastes is running here (his install of L1a, ~/.cache/jack-install-l1a.sh, among them), it stops at once with
# nothing done. The signing key must sign without a prompt, as on 14 December. While it waits it prints a line every five
# minutes. The hold is the fix whose subject begins "held the diary of renavondata/opencode-runner" and names
# hold-L1A-20261208; the lift, the one beginning "lifted my hold of the diary of renavondata/opencode-runner" and naming
# it. No other fix of his, whatever it names, counts as either.
#
# hold:
#  1. It checks that neither the hold nor the lift is on main, that the diary is active, and that his key signs without
#     a prompt.
#  2. It waits, with the diary still on, for a quiet moment: three rounds, half a minute apart, with no merge in progress
#     or about to begin (a pull request whose checks have all passed) and no resolution after the last merge. If none
#     comes in six hours, it stops with nothing done.
#  3. If the diary is no longer active, it stops with nothing held. Otherwise it disables the diary workflow on renavondata/opencode-runner, cancels any diary run
#     not yet started (one already running finishes), and enters the first `fix`, the hold made, after three more quiet
#     rounds and a fresh test of the key. If the verb is refused (main moved meanwhile), it is tried again once the lane
#     is quiet, three times at most, and no attempt starts later than about ninety minutes after the disable. If the hold
#     cannot be entered, the diary is enabled again and nothing is held, with two exceptions, each stated when it stops:
#     if main cannot be read for twenty minutes after a verb ran, it stops with the diary disabled and says the hold's
#     state is not known; and if the diary cannot be enabled again for ten minutes, it says so and prints the command.
# lift:
#  1. It checks that the hold is on main and the lift is not. If both are (a lift run that stopped before enabling the
#     diary), it enables the diary and ends, but only if the diary is disabled_manually and this lift is the last fix of
#     his on main that holds or lifts the diary (its subject beginning "held the diary of" or "lifted my hold of the
#     diary of", whatever it names); otherwise it stops with nothing done.
#  2. It enters the second `fix`, the lift, at a quiet moment: a verb starts within six hours, waiting for the key if it
#     does not sign, and is tried again if refused, three times at most. Then it enables the diary.
#
# Each entry runs the decision verb, whose self-check takes about 25 minutes and prints nothing. The verb prints a "watch
# main's run" command at its end; that is not for him to run. A verb still running after 60 minutes is stopped, undoes
# itself, and counts as refused. Any forecast still open when a `fix` is entered scores zero (judge/status.py, the
# repairs of an open forecast). Ctrl-C stops it and leaves the diary as it then is; a verb running then undoes itself
# first. `kill` on the paste's process waits for a running verb to end, then stops it. On any stop it first looks on
# main, for up to about six minutes, for an entry it was making. If it stops, send counsel what it printed.
# Saved as ~/.cache/jack-hold-l1a.sh.
{ # bash reads to the closing brace before it runs anything
set -u
export SSH_ASKPASS_REQUIRE=force SSH_ASKPASS=/bin/false   # a key that would prompt fails at once instead
R=renavondata/jack; RR=renavondata/opencode-runner
WORD='@WORD@'   # counsel edits this line alone, before he pastes: the date of his word and its ADVISER.md entry; no ' or @
TOK=hold-L1A-20261208   # the hold and the lift name it
HP="held the diary of renavondata/opencode-runner"          # the hold's subject begins so
LP="lifted my hold of the diary of renavondata/opencode-runner"   # the lift's
X=~/.cache/jack-hold-l1a
OTHERS='/\.cache/jack-(grant2?|grant-texts?|fix-grant|hold-fix|hold-bundle(-amend-only)?|paste(-read|-open|-replay)?|propose|promote2?|install-[a-z0-9]+)\.sh'
MODE=${1:-}
HELD=no        # no; yes (the hold is on main); lifted (the lift is on main)
QUIET3=busy    # a merge about to begin is not quiet
DISABLED=no    # yes once this paste has disabled the diary
PUSHED=""      # the kind of the last entry whose verb reported a push
RAN=""         # the kind of the last entry whose verb ran at all, whatever its exit
VERB=""; VARGS=()   # while a verb runs, its kind and the test that finds its entry on main
UNKNOWN=no     # yes when a fix may or may not be on main: the hold's state is then not known
die() {
  local k vr
  trap '' INT TERM
  echo "Stopped ($(date -u '+%F %H:%MZ')): $*"
  if [ -n "$VERB" ]; then   # a verb was running, or one ran and failed: look for its entry, briefly
    echo "Looking on main for the $VERB (up to about six minutes; Ctrl-C does nothing meanwhile)."
    vr=2; for k in 1 2 3; do "${VARGS[@]}" > /dev/null 2>&1; vr=$?; [ "$vr" != 2 ] && break; sleep 20; done
    if [ "$vr" = 1 ] || [ "$vr" = 4 ]; then sleep 30; "${VARGS[@]}" > /dev/null 2>&1; k=$?; [ "$k" = 0 ] && vr=0; [ "$k" = 2 ] && vr=2; fi
    case "$vr" in
      0) echo "The $VERB that was being entered is on main."; UNKNOWN=no
         case "${VARGS[0]}" in held) HELD=yes;; lifted) HELD=lifted;; esac;;
      2) echo "A $VERB was being entered; whether it reached main is not known."; UNKNOWN=yes;;
      *) echo "The $VERB that was being entered is not on main."; UNKNOWN=no;;
    esac
  fi
  if [ "$UNKNOWN" = no ]; then
    case "$HELD" in
      yes) echo "His hold is on main and is not lifted.";;
      lifted) echo "His hold is lifted on main.";;
      no) [ "$DISABLED" = yes ] && echo "No hold of his named $TOK is on main$([ -n "$PUSHED" ] && echo ", unless the verb's reported push of the $PUSHED shows there later"); this paste disabled the diary, or tried to.";;
    esac
  fi
  echo "The diary is $(timeout 60 gh api "repos/$RR/actions/workflows/diary.yml" --jq .state 2> /dev/null | grep -E '^[a-z_]+$' || echo 'in a state that could not be read')."
  [ "$UNKNOWN" = no ] && [ "$HELD" != yes ] && [ "$DISABLED" = yes ] && { [ "$HELD" = lifted ] || [ -z "$PUSHED" ]; } && echo "If it is disabled_manually and no unlifted hold is on main, enable it with: gh workflow enable diary -R $RR"
  [ "$UNKNOWN" = yes ] && echo "Do not enable the diary until counsel has read main's log."
  if [ -n "$RAN" ] && git -C ~/git/jack-guy rev-parse -q --verify origin/main > /dev/null 2>&1; then
    if ! git -C ~/git/jack-guy merge-base --is-ancestor HEAD origin/main 2> /dev/null || [ -n "$(git -C ~/git/jack-guy status --porcelain)" ]; then
      echo "~/git/jack-guy holds a commit or a change not on GitHub's main (a verb may have been cut off). Push nothing from it."
    fi
  fi
  echo "Send counsel everything printed above before pasting anything again."; exit 1; }
trap 'die "interrupted (Ctrl-C)"' INT
trap 'die "ended by a signal"' TERM
trap '' HUP PIPE   # a closed terminal does not stop it, nor a lost log; its verbs inherit this
case "$(trap -p INT)" in *die*) ;; *) echo "Stopped: Ctrl-C cannot reach this paste (it was started with interrupts ignored); paste it in a terminal, in the foreground; nothing done"; exit 1;; esac
case "$MODE" in hold|lift) ;; *) die "run it as: bash ~/.cache/jack-hold-l1a.sh hold   (or lift); nothing done";; esac
case "$WORD" in ''|*@*) die "counsel has not yet written his word into this paste; nothing done";; esac

command -v pgrep > /dev/null || die "pgrep is not here, so this cannot tell whether another paste is running; nothing done"
MYPG=$(ps -o pgid= -p $$ | tr -d ' ')
[ -n "$MYPG" ] || die "this paste's own process group could not be read, so it cannot tell another paste from itself; nothing done"
procs() {  # bash processes whose command line matches $1, outside this paste's own process group
  local q
  for q in $(pgrep -f "$1"); do
    [ "$(ps -o pgid= -p "$q" 2> /dev/null | tr -d ' ')" = "$MYPG" ] && continue
    [ "$(ps -o comm= -p "$q" 2> /dev/null)" = bash ] && echo "$q"
  done; return 0; }
others=$(procs '/\.cache/jack-hold-l1a\.sh'); others=$(echo $others)
[ -z "$others" ] || die "another copy of this paste is running here (process $others); nothing done"
[ -n "$(procs "$OTHERS")" ] && die "another paste of counsel's is running here; Ctrl-C it, then paste this again; nothing done"
[ "$(gh api user --jq .login)" = gfrmin ] || die "gh is not signed in as gfrmin; nothing done"
git -C ~/git/jack-guy rev-parse --git-dir > /dev/null 2>&1 || die "there is no ~/git/jack-guy; nothing done"
exec > >(trap '' INT HUP TERM; exec tee -p -a ~/.cache/jack-hold-l1a.log) 2>&1
keytest() {  # 0 when the key the verb uses signs now, without a prompt
  local d r
  d=$(mktemp -d) || return 1
  echo key-test > "$d/t"
  timeout 30 setsid -w ssh-keygen -Y sign -f "${JACK_KEY:-$HOME/.ssh/id_ed25519}" -n core-entry "$d/t" < /dev/null > /dev/null 2>&1; r=$?
  rm -rf "$d"; return "$r"; }
keytest || die "the signing key (${JACK_KEY:-$HOME/.ssh/id_ed25519}) did not sign without a prompt; load it into ssh-agent with no time limit and paste this again; nothing done"
timeout 60 git -C ~/git/jack-guy ls-remote -q origin main > /dev/null 2>&1 || die "git cannot reach GitHub from ~/git/jack-guy without a prompt; nothing done"
echo "Started $MODE $(date -u '+%F %H:%MZ'). Paste nothing else in ~/git/jack-guy until this prints Done or Stopped."

cd ~/git/jack-guy || die "there is no ~/git/jack-guy; nothing done"
git switch -q main || die "cannot switch to main; nothing done"
timeout 120 git pull -q --ff-only || die "main could not be pulled (it may not fast-forward); nothing done"
[ -z "$(git status --porcelain)" ] || die "the tree is not clean; nothing done"
mkdir -p "$X" || die "cannot make $X; nothing done"

mainlog() { git show origin/main:log.jsonl > "$X/main.jsonl" 2> /dev/null && [ -s "$X/main.jsonl" ] && \
  python3 -c 'import json, sys; [json.loads(l) for l in open(sys.argv[1])]' "$X/main.jsonl" 2> /dev/null; }
fixes() {  # "H L": his fixes naming $TOK whose subject begins $HP (the hold) and $LP (the lift); or unread
  local c
  timeout 60 git fetch -q origin main 2> /dev/null && mainlog || { echo unread; return; }
  c=$(TOK="$TOK" HP="$HP" LP="$LP" python3 -c '
import json, os, sys
es = [json.loads(l) for l in open(sys.argv[1])]
ss = [str(e["body"].get("subject", "")) for e in es if e["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "fix" and os.environ["TOK"] in str(e["body"].get("subject", ""))]
print(sum(s.startswith(os.environ["HP"]) for s in ss), sum(s.startswith(os.environ["LP"]) for s in ss))' "$X/main.jsonl" 2> /dev/null)
  case "$c" in [0-9]*' '[0-9]*) echo "$c";; *) echo unread;; esac; }
fixes_read() { local k c; for k in 1 2 3 4 5 6 7 8 9 10; do c=$(fixes); [ "$c" != unread ] && break; sleep 30; done; echo "$c"; }
held() { local c; c=$(fixes); [ "$c" = unread ] && return 2; [ "${c% *}" -ge 1 ] && return 0; return 1; }     # the hold is on main
lifted() { local c; c=$(fixes); [ "$c" = unread ] && return 2; [ "${c#* }" -ge 1 ] && return 0; return 1; }  # the lift is on main
last_hl() {  # the subject of his last fix on main that holds or lifts the diary, whatever it names; nothing if unread
  git show origin/main:log.jsonl 2> /dev/null | python3 -c '
import json, sys
ss = [str(e["body"].get("subject", "")) for l in sys.stdin if (e := json.loads(l))["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "fix" and str(e["body"].get("subject", "")).startswith(("held the diary of", "lifted my hold of the diary of"))]
print(ss[-1] if ss else "(none)")' 2> /dev/null; }
seqs() {  # the log positions (seq) of his fixes naming $TOK whose subject begins $1
  git show origin/main:log.jsonl 2> /dev/null | TOK="$TOK" W="$1" python3 -c '
import json, os, sys
print(" ".join(str(i) for i, l in enumerate(sys.stdin) if (e := json.loads(l))["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "fix" and str(e["body"].get("subject", "")).startswith(os.environ["W"]) and os.environ["TOK"] in str(e["body"].get("subject", ""))))' 2> /dev/null; }
diary_state() {  # the diary's state, read up to five times; "unread" if it never could be
  local k v
  for k in 1 2 3 4 5; do v=$(timeout 60 gh api "repos/$RR/actions/workflows/diary.yml" --jq .state 2> /dev/null | grep -E '^[a-z_]+$') && { echo "$v"; return; }; sleep 20; done
  echo unread; }
# A merge under way, as counsel's hold pastes test it: pull request $1 is open and not a draft, its live head's log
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
      [ "$HELD" = no ] && { echo "   the signing key no longer signs without a prompt; no verb is started"; return 1; }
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

if [ "$MODE" = hold ]; then
  case "$(fixes_read)" in
    "0 0") ;;
    unread) die "main's log could not be read; nothing done";;
    *) die "main's log already holds the hold or the lift naming $TOK; nothing done";;
  esac
  st=$(diary_state)
  [ "$st" = active ] || die "the diary is not active now ($st); nothing done"

  # 2. A quiet moment with the diary on.
  i=0; q=0; E2=$(date +%s)
  while :; do
    if quiet_round; then q=$((q+1)); else q=0; fi
    [ "$q" -ge 3 ] && break
    [ $(( $(date +%s) - E2 )) -ge 21600 ] && die "no quiet moment within six hours; nothing held, and the diary left on"
    [ $((i % 10)) = 0 ] && echo "2. waiting, with the diary on, for a quiet moment ($(date -u +%H:%MZ): quiet round $q of 3). You may leave this."
    i=$((i+1)); sleep 30
  done
  [ -n "$(procs "$OTHERS")" ] && die "another paste of counsel's started here meanwhile; nothing held, and the diary left on"
  keytest || die "the signing key no longer signs without a prompt; nothing held, and the diary left on"

  # 3. The diary disabled, then the hold entered.
  st=$(diary_state)
  [ "$st" = active ] || die "the diary is not active now ($st), so it was changed or cannot be read; nothing held"
  DISABLED=yes
  if ! timeout 60 gh workflow disable diary -R "$RR"; then
    [ "$(diary_state)" = disabled_manually ] || { [ "$(diary_state)" = active ] && DISABLED=no; die "the diary could not be disabled; nothing else done"; }
  fi
  T0=$(date -u +%FT%TZ)
  echo "3. diary disabled at $T0; the hold is entered next (a diary run already running finishes)"
  for s in queued requested waiting pending; do
    for id in $(timeout 60 gh api "repos/$RR/actions/runs?status=$s&per_page=100" --jq '.workflow_runs[]|select(.name=="diary")|.id' 2> /dev/null | grep -E '^[0-9]+$'); do
      timeout 60 gh run cancel "$id" -R "$RR" > /dev/null && echo "   diary run $id ($s) cancelled"
    done
  done
  undo() {  # no hold on main: the diary enabled again (tried for ten minutes), then stop
    local k
    VERB=""
    for k in 1 2 3 4 5 6 7 8 9 10; do
      if timeout 60 gh workflow enable diary -R "$RR" || [ "$(diary_state)" = active ]; then DISABLED=no; die "$1; the diary is enabled again and nothing is held"; fi
      sleep 60
    done
    die "$1; nothing is held, but the diary could not be enabled"; }
  HS="held the diary of renavondata/opencode-runner (gh workflow disable diary) from ${T0:11:5}Z on $(LC_ALL=C date -u -d "$T0" '+%-d %b %Y'), as $TOK, at my word of $WORD, until L1a (transcripts/L1A-20261208-herald.md) is in or counsel advises an end, and my lift naming $TOK is entered"
  enter fix "$HS" $(( $(date +%s) + 7200 )) held; r=$?
  if [ "$r" != 0 ] && [ "$r" != 3 ]; then
    [ -z "$RAN" ] && undo "the hold could not be entered"
    [ -z "$VERB" ] && undo "the hold could not be entered (main showed none after the last verb)"
    sleep 30; c=unread
    for k in $(seq 20); do c=$(fixes); [ "$c" != unread ] && break; sleep 60; done
    case "$c" in
      "0 "*) undo "the hold could not be entered";;
      unread) UNKNOWN=yes; die "whether the hold reached main is not known: main's log could not be read for twenty minutes";;
    esac
  fi
  HELD=yes; VERB=""
  c=$(fixes_read)
  [ "$c" = "1 0" ] || [ "$c" = unread ] || die "after the hold, main's log holds holds and lifts naming $TOK in the counts ($c), not one hold and no lift"
  echo "Done ($(date -u '+%F %H:%MZ')): the hold is on main, seq $(seqs "$HP"). The diary stays disabled until you run: bash ~/.cache/jack-hold-l1a.sh lift   (counsel says when). Send counsel this line."
  exit 0
fi

# lift
enable_diary() {  # the diary enabled, tried for ten minutes
  local k
  for k in $(seq 10); do
    timeout 60 gh workflow enable diary -R "$RR" && return 0
    [ "$(diary_state)" = active ] && return 0
    [ "$k" = 10 ] && die "the diary could not be enabled for ten minutes; enable it with: gh workflow enable diary -R $RR"
    sleep 60
  done; }
c=$(fixes_read)
case "$c" in
  "1 0") HELD=yes;;
  "1 1") HELD=lifted; st=$(diary_state)
         [ "$st" = disabled_manually ] || die "the hold is already lifted on main, and the diary is $st; nothing done"
         lh=$(last_hl)
         case "$lh" in "$LP"*"$TOK"*) ;; *) die "the hold is already lifted on main, and a later fix of his holds or lifts the diary (${lh:-main could not be read}); this paste does not enable it; nothing done";; esac
         DISABLED=yes; enable_diary; DISABLED=no
         echo "Done ($(date -u '+%F %H:%MZ')): the hold was already lifted (seq $(seqs "$LP")); the diary is enabled now. Send counsel this line."
         exit 0;;
  "0 0") die "main's log holds no hold of his naming $TOK, so there is nothing to lift; nothing done";;
  unread) die "main's log could not be read; nothing done";;
  *) die "main's log holds holds and lifts naming $TOK in the counts ($c); counsel must read it; nothing done";;
esac
st=$(diary_state)
[ "$st" = disabled_manually ] || echo "   note: the diary is not disabled_manually now ($st); the lift is entered all the same"
DISABLED=yes
enter fix "$LP ($TOK); the diary is enabled again straight after this entry" $(( $(date +%s) + 21600 )) lifted; r=$?
if [ "$r" != 0 ] && [ "$r" != 3 ]; then
  [ -z "$RAN" ] && die "the hold could not be lifted"
  case "$(fixes_read)" in
    "1 0") die "the hold could not be lifted";;
    *" 0") die "the hold could not be lifted, and main's log holds more than one hold naming $TOK; counsel must read it";;
    unread) [ -z "$VERB" ] && die "the hold could not be lifted (main showed no lift after the last verb)"
            UNKNOWN=yes; die "whether the lift reached main is not known: main's log could not be read";;
  esac
fi
HELD=lifted; VERB=""
enable_diary
DISABLED=no
c=$(fixes_read)
[ "$c" = "1 1" ] || echo "   note: main's log shows holds and lifts naming $TOK in the counts ($c), not one of each"
echo "Done ($(date -u '+%F %H:%MZ')): the hold is lifted and the diary enabled; the hold is seq $(seqs "$HP") and the lift seq $(seqs "$LP"). Send counsel this line."
exit 0
}
