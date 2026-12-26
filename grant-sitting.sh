#!/bin/bash
# His sitting of 26 December, in one paste. In order, each step only if the one before it held:
#   A. his grant of counsel's third cap brief, transcripts/BRIEF-CAP3-20261221-draft.md (A2.10), and then, at once, his
#      push that opens CAP3-20261221 (`tools/jack push counsel/push-cap3-20261221 --opens CAP3-20261221 --review none`),
#      whose diff against main is exactly the brief's three edits, checked byte for byte before it runs;
#   B. his grant of transcripts/BRIEF-MAINT2-20261221-draft.md;
#   C. his grant of transcripts/BRIEF-MAINT3-20261226-draft.md.
# Each grant is one `decision grant` under his key, whose subject is the A2.10 sentence naming the text's hash. A grant
# is not a `fix`: it zeroes no forecast. The host text's grant is not in this paste: it comes on its own, after its
# outside read, with its words to him first.
#
# He pastes it once, whenever he is free, and may leave it. Keep the machine awake. Start no other paste of counsel's
# while it runs: this one refuses to start, and to enter anything, while any other ~/.cache/jack-*.sh runs here.
#   1. It waits, for at most 48 hours, until main holds CAP3 at T and a REVIEW-CAP3-20261221-*.md whose first line
#      accepts, brought by a proposal that is not counsel's (the brief's step 2; runner #2223's read, proposed as #2712).
#   2. It checks counsel's commit C: one parent, the Proposer: trailer `counsel counsel-3`, and exactly the three edits;
#      builds the push branch; and runs the push's own read gate (tools/jack's push_read_gate) before entering anything.
#   3. Unless his grant of CAP3 is already on main, it waits for a merge to begin and then land, and then for three quiet
#      rounds, and enters the grant. The verb signs, then runs the judge's self-check, which prints nothing while it
#      runs (15 to 25 minutes before).
#   4. Then, at once, it builds the push branch afresh, as origin/main with C on it, checks it, and pushes. If main moves
#      under it, the verb undoes itself and the paste tries again after the next merge, three tries in all.
#   5. and 6. Then, at once, his grants of MAINT2 and of MAINT3, each checked against main's bytes just before it is
#      entered. Right after an entry of his, nothing can land, so they follow without a wait; if main has moved under
#      one, it waits for the next merge and tries again, three tries in all.
# It is saved as ~/.cache/jack-grant-sitting.sh. It is grant-push-cap2.sh of 16 December with the names, the hashes and
# the edits changed, the short text's check removed (it was CAP2's step 3 alone), and steps 5 and 6 added.
{ # bash reads to the closing brace before it runs anything
set -u
R=renavondata/jack; RR=renavondata/opencode-runner
F=transcripts/BRIEF-CAP3-20261221-draft.md
T=4fe77687deb7f39367e660ea85f694b531b31bc0320862c2e7450addf0cf5d14
LAYER=CAP3-20261221
B=counsel/push-cap3-20261221
C=3a60bfbbd6066628fcb6d7ce67f092b21c8018af   # counsel's commit: the three edits, Proposer: counsel counsel-3
F2=transcripts/BRIEF-MAINT2-20261221-draft.md
T2=ff9869285da41812af5d0cbf149ba61d3e523ca20bbb18505fba2b344a7b5b21
F3=transcripts/BRIEF-MAINT3-20261226-draft.md
T3=a43cfa745ee0f9d9233f092b6898d28d52ebfe4f42ad275f31a0c0538014f0bd
TRIES=3
X=~/.cache/jack-grant-sitting
SUBJ="A2.10 for $F: before entering this I read $F at sha256 $T and approved it unchanged."
die() { echo "Stopped: $*"; echo "Send counsel everything printed above before pasting anything again."; exit 1; }

alone() {  # stops unless no other paste of counsel's (any ~/.cache/jack-*.sh), and no other copy of this one, is
  local all mine x others  # running here. Never call it in $(...): a subshell of this script would count as another copy.
  all=$(pgrep -f '/\.cache/jack-[a-z0-9-]+\.sh')     # each lone pgrep in $(...) is exec'd, so it counts no subshell
  mine=$(pgrep -f '/\.cache/jack-grant-sitting\.sh')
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
# What main says: prints pushed (main's cap is 13010), granted, none, or unread.
state() { git fetch -q origin main && mainlog || { echo unread; return; }
  local cap; cap=$(git show origin/main:judge/scope.json | python3 -c 'import json, sys; print(json.load(sys.stdin)["cap"])' 2> /dev/null) || { echo unread; return; }
  [ "$cap" = 13010 ] && { echo pushed; return; }
  [ "$cap" = 10450 ] || { echo "cap$cap"; return; }
  W="read $F at sha256 $T" python3 -c '
import json, os, sys
es = [json.loads(l) for l in open(sys.argv[1])]
g = [e for e in es if e["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "grant" and os.environ["W"] in str(e["body"].get("subject", ""))]
print("granted" if g else "none")' "$X/main.jsonl"; }
state_ok() {  # state, read again on a failed read; dies on a cap that is neither 10450 nor 13010
  local k s
  for k in 1 2 3 4 5 6 7 8 9 10; do
    s=$(state)
    case "$s" in pushed|granted|none) echo "$s"; return 0;; cap*) echo "$s"; return 1;; esac
    sleep 30
  done
  echo unread; return 1
}
# The brief's three edits, applied to the bytes of a SPEC.md and a judge/scope.json given as files; prints the two
# results' sha256, SPEC.md's first. Fails unless each edit's site occurs exactly once.
edits() { python3 - "$1" "$2" <<'PY'
import hashlib, sys
spec, scope = open(sys.argv[1], 'rb').read(), open(sys.argv[2], 'rb').read()
a, b = b'"cap": 10450}', b'"cap": 13010}'
h = "pre-stated in transcripts/BRIEF-CAP2-20261216-draft.md;".encode()
c = (" raised to 13010 by the push that opens CAP3-20261221, for four L1 pieces and the rows its brief names; "
     "pre-stated in transcripts/BRIEF-CAP3-20261221-draft.md;").encode()
assert scope.count(a) == 1 and spec.count(a) == 1 and spec.count(h) == 1, 'an edit site is not there exactly once'
print(hashlib.sha256(spec.replace(a, b).replace(h, h + c)).hexdigest(), hashlib.sha256(scope.replace(a, b)).hexdigest())
PY
}
# A commit's two files against the three edits applied to another commit's: 0 if equal, and nothing else differs.
matches() {  # $1 the base, $2 the commit
  local d e g
  d=$(git diff --no-renames --name-only "$1" "$2") || return 1
  [ "$d" = "$(printf 'SPEC.md\njudge/scope.json')" ] || return 1
  git show "$1:SPEC.md" > "$X/spec" && git show "$1:judge/scope.json" > "$X/scope" || return 1
  e=$(edits "$X/spec" "$X/scope") || return 1
  g="$(git show "$2:SPEC.md" | sha256sum | cut -c1-64) $(git show "$2:judge/scope.json" | sha256sum | cut -c1-64)"
  [ "$e" = "$g" ] && [ -z "$(git diff --summary "$1" "$2")" ]
}
quiet_round() {
  local n h s c t=0 prs
  git fetch -q origin main || return 1
  mainlog || return 1
  prs=$(gh api "repos/$R/pulls?state=open&per_page=100" --jq '.[].number') || return 1   # unread: not quiet
  for n in $prs ; do                                                                   # a merge in progress: an open pull
    h=$(gh api "repos/$R/pulls/$n" --jq .head.sha) || return 1                         # request whose log has main's
    git fetch -q origin "$h" 2> /dev/null || git fetch -q origin "+refs/pull/$n/head:refs/remotes/pr/$n" || return 1
    git show "$h:log.jsonl" > "$X/pr.jsonl" 2> /dev/null || continue                    # log as a byte-prefix and
    [ "$(stat -c %s "$X/pr.jsonl")" -gt "$(stat -c %s "$X/main.jsonl")" ] || continue          # entries main lacks
    cmp -s <(head -c "$(stat -c %s "$X/main.jsonl")" "$X/pr.jsonl") "$X/main.jsonl" || continue   # (the herald's own test)
    [ "$(tail -n 1 "$X/pr.jsonl" | python3 -c 'import json, sys; print(json.load(sys.stdin)["type"])')" = merge ] && return 1  # whose last entry is a merge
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
# A merge under way, as grant-reversible.sh reads it: 0 yes, 1 no, 2 unread (taken as still under way).
is_merging() {
  local n=$1 h ts c st e
  git fetch -q origin main && mainlog || return 2
  st=$(gh api "repos/$R/pulls/$n" --jq '.state + " " + (.draft | tostring) + " " + .head.sha') || return 2
  [ "${st%% *}" = open ] || return 1
  st=${st#* }; [ "${st%% *}" = false ] || return 1   # a draft holds nothing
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
# A merge begun and landed, main moved; then three quiet rounds. $1: the step, for its lines. Twelve hours at most.
after_merge() {
  local i n r L0 q why S0
  S0=$(date +%s)
  while :; do
    i=0; n=""
    while :; do
      [ $(( $(date +%s) - S0 )) -ge 43200 ] && die "no merge began and landed within 12 hours; $2"
      n=$(merging) || n=""
      [ -n "$n" ] && break
      [ $((i % 5)) = 0 ] && echo "$1. waiting for a merge to begin ($(date -u +%H:%MZ)). You may leave this."
      i=$((i+1)); sleep 60
    done
    L0=$(wc -l < "$X/main.jsonl")
    echo "$1. a merge is under way: pull request #$n ($(date -u +%H:%MZ))"
    i=0
    while :; do
      [ $(( $(date +%s) - S0 )) -ge 43200 ] && die "pull request #$n had not ended within 12 hours; $2"
      is_merging "$n"; r=$?
      [ "$r" = 1 ] && break
      [ $((i % 5)) = 0 ] && echo "$1. waiting for #$n to end ($(date -u +%H:%MZ)). You may leave this."
      i=$((i+1)); sleep 60
    done
    if git fetch -q origin main && mainlog && [ "$(wc -l < "$X/main.jsonl")" -gt "$L0" ]; then
      echo "$1. #$n has ended and main has moved ($(date -u +%H:%MZ))"; break
    fi
    echo "$1. #$n has ended but main has not moved, or could not be read ($(date -u +%H:%MZ)); waiting for the next merge. You may leave this."
    sleep 60
  done
  q=0
  while :; do
    [ $(( $(date +%s) - S0 )) -ge 43200 ] && die "no quiet minute and a half within 12 hours; $2"
    why=""
    quiet_round || why="a merge is in progress, a request of counsel's is in flight, or a resolution follows the last merge"
    if [ -z "$why" ]; then q=$((q+1)); else q=0; fi
    [ "$q" -ge 3 ] && return 0
    echo "$1. waiting ($(date -u +%H:%MZ): ${why:-quiet round $q of 3}). You may leave this."
    sleep 30
  done
}
# The checks made again just before an entry: alone, on main, clean, main pulled, the brief still at T.
fresh() {
  alone "$1"
  [ "$(git branch --show-current)" = main ] || die "the checkout is no longer on main; $1"
  [ -z "$(git status --porcelain)" ] || die "the tree is no longer clean; $1"
  git pull -q --ff-only || die "main does not fast-forward; $1"
  [ "$(git show "origin/main:$F" | sha256sum | cut -c1-64)" = "$T" ] || die "$F on main is not the brief this paste names; $1"
}

# The push branch, built afresh: origin/main with C cherry-picked on it, checked; sets H and the local branch B.
build() {  # $1: what stands, for a stop
  rm -rf "$X/wt"; git worktree prune
  git worktree add -q --detach "$X/wt" origin/main || die "cannot make the push's worktree; $1"
  git -C "$X/wt" cherry-pick "$C" > /dev/null 2>&1 || { git -C "$X/wt" cherry-pick --abort 2> /dev/null; git worktree remove --force "$X/wt"; die "counsel's commit does not apply to main; $1"; }
  H=$(git -C "$X/wt" rev-parse HEAD)
  git worktree remove --force "$X/wt"
  [ "$(git rev-parse "$H^")" = "$(git rev-parse origin/main)" ] || die "the branch is not one commit on main; $1"
  matches origin/main "$H" || die "the branch is not exactly the three edits on main; $1"
  [ "$(git log -1 --format='%(trailers:key=Proposer,valueonly)' "$H" | sed '/^$/d')" = "counsel counsel-3" ] || die "the branch's commit lost its trailer; $1"
  git branch -f "$B" "$H" || die "cannot set $B; $1"
}
gate() {  # the push verb's own read gate on B, as tools/jack defines it: prints its refusal, if any
  python3 - "$B" "$LAYER" <<'PY'
import importlib.machinery, importlib.util, sys
l = importlib.machinery.SourceFileLoader('jackcli', 'tools/jack')
s = importlib.util.spec_from_loader('jackcli', l); m = importlib.util.module_from_spec(s); l.exec_module(m)
try:
    m.push_read_gate(sys.argv[1], sys.argv[2])
except m.Refused as x:
    print(x); sys.exit(1)
PY
}

# 1. The brief and its read on main. 48 hours at most; a line every five minutes; a failed fetch is tried again.
S1=$(date +%s); i=0
while :; do
  if timeout 120 git fetch -q origin main 2> /dev/null && git cat-file -e "origin/main:$F" 2> /dev/null; then
    rv=$(git ls-tree -r --name-only origin/main -- transcripts/ | grep -E "^transcripts/REVIEW-$LAYER-.*\.md$")
    ok=no
    for v in $rv; do
      case "$(git show "origin/main:$v" | head -n 1)" in "VERDICT: ACCEPT"|"VERDICT: ACCEPT WITH OBLIGATIONS") ok=yes;; esac
    done
    [ "$ok" = yes ] && break
  fi
  [ $(( $(date +%s) - S1 )) -ge 172800 ] && die "the brief and an accepting read of it were not both on main within 48 hours; nothing entered"
  [ $((i % 5)) = 0 ] && echo "1. waiting for $F and an accepting REVIEW-$LAYER-*.md on main ($(date -u +%H:%MZ)). You may leave this."
  i=$((i+1)); sleep 60
done
git pull -q --ff-only || die "main does not fast-forward; nothing entered"
[ "$(git show "origin/main:$F" | sha256sum | cut -c1-64)" = "$T" ] || die "$F on main is not the brief this paste names; nothing entered"
echo "1. on main: $F at sha256 $T, and an accepting read ($rv)"

# 2. Counsel's commit, unless the push is already on main.
PUSHED=no
[ "$(state_ok)" = pushed ] && PUSHED=yes
if [ "$PUSHED" = no ]; then
  git fetch -q origin "$B" || die "cannot fetch $B; nothing entered"
  git cat-file -e "$C^{commit}" 2> /dev/null || die "counsel's commit $C is not here; nothing entered"
  [ "$(git rev-list --parents -n 1 "$C" | wc -w)" = 2 ] || die "counsel's commit is a merge or a root; nothing entered"
  [ "$(git log -1 --format='%(trailers:key=Proposer,valueonly)' "$C" | sed '/^$/d')" = "counsel counsel-3" ] || die "counsel's commit lacks the trailer Proposer: counsel counsel-3; nothing entered"
  matches "$C^" "$C" || die "counsel's commit is not exactly the brief's three edits; nothing entered"
  echo "2. counsel's commit ${C:0:12}: exactly the three edits"
  build "nothing entered"
  g=$(gate) || die "the push's read gate refuses $B: $g; nothing entered"
  echo "2. the push's read gate admits $B at ${H:0:12}"
else
  echo "2. main's cap is already 13010: CAP3's grant and push are on main; going on to step 5"
fi

# 3. The grant of CAP3.
if [ "$PUSHED" = no ]; then
  s=$(state_ok) || die "main's cap or log could not be read ($s); nothing entered"
  case "$s" in
    pushed) PUSHED=yes; echo "3. main's cap is already 13010; going on to step 5";;
    granted) echo "3. his grant of CAP3 is already on main's log; nothing entered for it"
             after_merge 3 "his grant stands; nothing pushed";;
    none) after_merge 3 "nothing entered"
          fresh "nothing entered"
          case "$(state_ok)" in
            none) echo "3. entering the grant of CAP3 ($(date -u +%H:%MZ)): the verb signs, then runs the judge's self-check, which prints nothing while it runs. Leave it."
                  if ! tools/jack decision grant "$SUBJ"; then
                    s=$(state_ok)
                    [ "$s" = granted ] || { [ "$s" = none ] && die "the grant was refused, and main's log shows no grant of CAP3; nothing entered"; die "the grant verb failed, and main's log could not be read ($s): whether the grant is on main is not known"; }
                    echo "3. the verb reported a failure, but his grant of CAP3 is on main's log; going on"
                  else
                    [ "$(state_ok)" = granted ] || die "the grant is not on main as entered"
                    echo "3. entered: the grant of CAP3 ($(date -u +%H:%MZ))"
                  fi;;
            granted) echo "3. his grant of CAP3 is already on main's log; nothing entered for it";;
            *) die "main changed or could not be read while this waited; nothing entered";;
          esac;;
  esac
fi

# 4. The push, at once; again after the next merge if main moved under it.
try=1
while [ "$PUSHED" = no ]; do
  fresh "his grant of CAP3 stands; nothing pushed"
  case "$(state_ok)" in
    pushed) PUSHED=yes; break;;
    granted) ;;
    *) die "his grant of CAP3 is not on main's log, or the log could not be read; nothing pushed";;
  esac
  build "his grant of CAP3 stands; nothing pushed"
  echo "4. try $try of $TRIES: pushing $B at ${H:0:12} ($(date -u +%H:%MZ)): the verb runs the tests and pins, then the self-check. Leave it."
  tools/jack push "$B" --opens "$LAYER" --review none 2>&1 | tee "$X/push.out"; rc=${PIPESTATUS[0]}
  s=$(state_ok)
  if [ "$s" = pushed ]; then
    [ "$rc" = 0 ] || echo "4. the verb reported a failure, but main's cap is 13010: the push is on main"
    echo "4. on main: his grant of CAP3 and his push that opens $LAYER ($(date -u +%H:%MZ))"
    PUSHED=yes; break
  fi
  [ "$rc" = 0 ] && die "the verb reported success but main's cap is not 13010 ($s); his grant stands"
  [ "$s" = granted ] || die "the push verb failed, and main's log or cap could not be read as expected ($s): whether the push is on main is not known; his grant stands"
  grep -q -e 'rejected (not a fast-forward' -e 'main is not up to date' "$X/push.out" || die "the push was refused for a reason other than main moving (above); his grant stands; nothing pushed"
  [ "$try" -ge "$TRIES" ] && die "the push was refused $TRIES times as main moved; his grant stands; nothing pushed"
  echo "4. main moved under the push ($(date -u +%H:%MZ)); the verb undid itself. Waiting for the next merge to land."
  try=$((try+1))
  after_merge 4 "his grant stands; nothing pushed"
done

# 5. and 6. The grants of MAINT2 and MAINT3, at once; each again after the next merge if main moved under it.
granted_of() {  # $1 the text, $2 its hash: prints granted, none or unread
  git fetch -q origin main && mainlog || { echo unread; return; }
  W="read $1 at sha256 $2" python3 -c '
import json, os, sys
es = [json.loads(l) for l in open(sys.argv[1])]
print("granted" if any(e["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "grant" and os.environ["W"] in str(e["body"].get("subject", "")) for e in es) else "none")' "$X/main.jsonl"; }
grant_text() {  # $1 the step, $2 the text, $3 its hash, $4 what stands
  local k s try=1
  while :; do
    s=unread; for k in 1 2 3 4 5 6 7 8 9 10; do s=$(granted_of "$2" "$3"); [ "$s" = unread ] || break; sleep 30; done
    case "$s" in
      granted) echo "$1. his grant of $2 is on main's log"; return 0;;
      none) ;;
      *) die "main's log could not be read; $4";;
    esac
    alone "$4"
    [ "$(git branch --show-current)" = main ] || die "the checkout is no longer on main; $4"
    [ -z "$(git status --porcelain)" ] || die "the tree is no longer clean; $4"
    git pull -q --ff-only || die "main does not fast-forward; $4"
    [ "$(git show "origin/main:$2" | sha256sum | cut -c1-64)" = "$3" ] || die "$2 on main is not the text this paste names; $4"
    echo "$1. try $try of $TRIES: entering the grant of $2 ($(date -u +%H:%MZ)). Leave it."
    tools/jack decision grant "A2.10 for $2: before entering this I read $2 at sha256 $3 and approved it unchanged." 2>&1 | tee "$X/grant.out"; rc=${PIPESTATUS[0]}
    s=unread; for k in 1 2 3 4 5 6 7 8 9 10; do s=$(granted_of "$2" "$3"); [ "$s" = unread ] || break; sleep 30; done
    [ "$s" = granted ] && { echo "$1. entered: the grant of $2 ($(date -u +%H:%MZ))"; return 0; }
    [ "$rc" = 0 ] && die "the verb reported success but the grant of $2 is not on main ($s); $4"
    [ "$s" = none ] || die "the grant verb failed, and main's log could not be read: whether the grant of $2 is on main is not known; $4"
    grep -q -e 'rejected (not a fast-forward' -e 'main is not up to date' "$X/grant.out" || die "the grant of $2 was refused for a reason other than main moving (above); $4"
    [ "$try" -ge "$TRIES" ] && die "the grant of $2 was refused $TRIES times as main moved; $4"
    echo "$1. main moved under the grant ($(date -u +%H:%MZ)). Waiting for the next merge to land."
    try=$((try+1))
    after_merge "$1" "$4"
  done
}
grant_text 5 "$F2" "$T2" "CAP3's grant and push stand; MAINT2 and MAINT3 are not granted"
grant_text 6 "$F3" "$T3" "CAP3's grant and push and MAINT2's grant stand; MAINT3 is not granted"
echo "Done: on main, his grant of CAP3, his push that opens $LAYER, and his grants of MAINT2 and MAINT3 ($(date -u +%H:%MZ)). Nothing more is needed of you."
}
