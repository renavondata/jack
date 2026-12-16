#!/bin/bash
# The sovereign's grant of counsel's pace text, transcripts/BRIEF-PACE-20261216-draft.md (A2.10), and then, at once,
# his push of its parts 2 and 3: the text's §5 step 3 in one paste. The grant is one `decision grant` under his key, whose
# subject is the A2.10 sentence naming the text's hash. A grant is not a `fix`: it zeroes no forecast. The push is
# `tools/jack push counsel/push-pace-20261216-b --review <the accepting REVIEW-PACE-20261216-*.md on main>`, and its
# diff against main is exactly counsel's commit, which changes judge/judge.py and .github/workflows/tests.yml alone,
# checked byte for byte first.
#
# He pastes it once, whenever he is free, and may leave it. Keep the machine awake. Start no other paste of counsel's
# while it runs: this one refuses to start while another runs. Run it only after grant-push-cap2.sh has printed Done:
# this one will not start beside that one, but that one does not know this one's name and would start beside it.
#   1. It waits, for at most 48 hours, until main holds the text at T and a REVIEW-PACE-20261216-*.md that accepts,
#      whose Reviewed tree holds the text at T, which a party other than counsel proposed, and which names counsel's
#      commit C in full (the text's §2 and §5 step 2): push_read_gate's checks for a layer, run here since this push
#      opens none, and one more.
#   2. It checks counsel's commit C: one parent, the Proposer: trailer `counsel counsel-3`, the two files alone, from
#      the bytes main has (BJ, BW) to the text's (PJ, PW); builds the push branch; and runs the push verb's read gate.
#   3. Unless his grant is already on main, it waits for a merge to begin and then land, and then for three quiet
#      rounds, and enters the grant. The verb signs, then runs the judge's self-check, which prints nothing while it
#      runs (about 25 minutes today: the scan this push removes is in it).
#   4. Then, at once, it builds the push branch afresh, as origin/main with C on it, checks it again, and pushes. If
#      main moves under it, the verb refuses and undoes itself; the paste waits for the next merge to land and tries
#      again, three tries in all. Any other refusal stops it.
# It is saved as ~/.cache/jack-grant-push-pace.sh. It is grant-push-cap2.sh of 16 December with the names and hashes
# changed, the cap's checks replaced by judge/judge.py's, no layer opened, and the accepting read passed as --review.
{ # bash reads to the closing brace before it runs anything
set -u
R=renavondata/jack; RR=renavondata/opencode-runner
F=transcripts/BRIEF-PACE-20261216-draft.md
T=099fb4c10958245910227cf0a33e85749ef7cddc497545d3a9fa13e0fc5b270e
LAYER=PACE-20261216   # names the outside read's file only: judge/scope.json does not change, so the push opens no layer
B=counsel/push-pace-20261216-b
C=b0244cc7a424e2473a3af459cb774d27c3cca1b0   # counsel's commit: judge/judge.py and .github/workflows/tests.yml, Proposer: counsel counsel-3
BJ=b311a9de3d4dbbcf40cdcdc075ccc2647f105821acd16c8ed0ffe5eb61295f9e   # judge/judge.py on main before the push
PJ=9591277c79b9ffb18e189248bc22e71a4947ed428aabecd7e6c337ef13eeaa4f   # judge/judge.py after it
BW=edae388d9affbbedbde0963ebbe265b79f23f7a1d992424e7f5f8aff2c1d8c47   # .github/workflows/tests.yml before
PW=ed704b619964de7ea3064dbe642bbc00e7cfc1491f2827d47d5254403a0c2d1f   # .github/workflows/tests.yml after
TRIES=3
X=~/.cache/jack-grant-push-pace
SUBJ="A2.10 for $F: before entering this I read $F at sha256 $T and approved it unchanged."
die() { echo "Stopped: $*"; echo "Send counsel everything printed above before pasting anything again."; exit 1; }

OTHERS='/\.cache/jack-(paste(-read|-open|-replay)?|propose|promote2?|install-[a-z0-9]+|hold-l1a|hold-fix|hold-bundle(-amend-only)?|ruleset|grant2?|grant-texts|grant-push-cap|fix-grant|grant-text|grant-push-cap2)\.sh'
alone() {  # stops unless no other paste of counsel's, and no other copy of this one, is running here. Never call it in
  local p others   # $(...): a subshell of this script would count as another copy. The lone pgrep in $(...) is exec'd.
  pgrep -f "$OTHERS" > /dev/null && die "another paste of counsel's is running here; $1"
  p=$(pgrep -f '/\.cache/jack-grant-push-pace\.sh')
  others=$(printf '%s\n' "$p" | grep -v -x -e "$$" -e '')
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
# What main says: prints pushed (main's judge/judge.py is PJ), granted, none, or unread; jjudge<hash> if it is neither.
state() { git fetch -q origin main && mainlog || { echo unread; return; }
  local j; j=$(git show origin/main:judge/judge.py | sha256sum | cut -c1-64) || { echo unread; return; }
  [ "$j" = "$PJ" ] && { echo pushed; return; }
  [ "$j" = "$BJ" ] || { echo "judge$j"; return; }
  W="read $F at sha256 $T" python3 -c '
import json, os, sys
es = [json.loads(l) for l in open(sys.argv[1])]
g = [e for e in es if e["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "grant" and os.environ["W"] in str(e["body"].get("subject", ""))]
print("granted" if g else "none")' "$X/main.jsonl"; }
state_ok() {  # state, read again on a failed read; fails on a judge/judge.py that is neither BJ nor PJ
  local k s
  for k in 1 2 3 4 5 6 7 8 9 10; do
    s=$(state)
    case "$s" in pushed|granted|none) echo "$s"; return 0;; judge*) echo "$s"; return 1;; esac
    sleep 30
  done
  echo unread; return 1
}
# A commit against a base: 0 if only judge/judge.py and .github/workflows/tests.yml differ, from BJ and BW in the base
# to PJ and PW in the commit.
matches() {  # $1 the base, $2 the commit
  local d
  d=$(git diff --no-renames --name-only "$1" "$2") || return 1
  [ "$d" = "$(printf '.github/workflows/tests.yml\njudge/judge.py')" ] || return 1
  [ "$(git show "$1:judge/judge.py" | sha256sum | cut -c1-64)" = "$BJ" ] || return 1
  [ "$(git show "$2:judge/judge.py" | sha256sum | cut -c1-64)" = "$PJ" ] || return 1
  [ "$(git show "$1:.github/workflows/tests.yml" | sha256sum | cut -c1-64)" = "$BW" ] || return 1
  [ "$(git show "$2:.github/workflows/tests.yml" | sha256sum | cut -c1-64)" = "$PW" ] || return 1
  [ -z "$(git diff --summary "$1" "$2")" ]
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
# The checks made again just before an entry: alone, on main, clean, main pulled, the text still at T.
fresh() {
  alone "$1"
  [ "$(git branch --show-current)" = main ] || die "the checkout is no longer on main; $1"
  [ -z "$(git status --porcelain)" ] || die "the tree is no longer clean; $1"
  git pull -q --ff-only || die "main does not fast-forward; $1"
  [ "$(git show "origin/main:$F" | sha256sum | cut -c1-64)" = "$T" ] || die "$F on main is not the text this paste names; $1"
}

# The push branch, built afresh: origin/main with C cherry-picked on it, checked; sets H and the local branch B.
build() {  # $1: what stands, for a stop
  rm -rf "$X/wt"; git worktree prune
  git worktree add -q --detach "$X/wt" origin/main || die "cannot make the push's worktree; $1"
  git -C "$X/wt" cherry-pick "$C" > /dev/null 2>&1 || { git -C "$X/wt" cherry-pick --abort 2> /dev/null; git worktree remove --force "$X/wt"; die "counsel's commit does not apply to main; $1"; }
  H=$(git -C "$X/wt" rev-parse HEAD)
  git worktree remove --force "$X/wt"
  [ "$(git rev-parse "$H^")" = "$(git rev-parse origin/main)" ] || die "the branch is not one commit on main; $1"
  matches origin/main "$H" || die "the branch is not exactly counsel's change to judge/judge.py and the workflow on main; $1"
  [ "$(git log -1 --format='%(trailers:key=Proposer,valueonly)' "$H" | sed '/^$/d')" = "counsel counsel-3" ] || die "the branch's commit lost its trailer; $1"
  git branch -f "$B" "$H" || die "cannot set $B; $1"
}
gate() {  # the push verb's own read gate on B, as tools/jack defines it: prints its refusal, if any
  python3 - "$B" <<'PY'
import importlib.machinery, importlib.util, sys
l = importlib.machinery.SourceFileLoader('jackcli', 'tools/jack')
s = importlib.util.spec_from_loader('jackcli', l); m = importlib.util.module_from_spec(s); l.exec_module(m)
try:
    m.push_read_gate(sys.argv[1], None)
except m.Refused as x:
    print(x); sys.exit(1)
PY
}

# The outside read, as tools/jack's push_read_gate checks one for a layer, and more: an accepting
# REVIEW-$LAYER-*.md on main whose Reviewed tree is a commit on main with the text at T, added by a signed proposal of a
# party other than counsel and merged with the same blob, and whose text names counsel's commit C in full (the text,
# §2: the read covers the code). Prints the first such review's path; prints nothing if none.
review_gate() {
  python3 - "$LAYER" "$F" "$C" <<'PY'
import importlib.machinery, importlib.util, json, re, sys
l = importlib.machinery.SourceFileLoader('jackcli', 'tools/jack')
s = importlib.util.spec_from_loader('jackcli', l); m = importlib.util.module_from_spec(s); l.exec_module(m)
layer, brief, C = sys.argv[1:4]
g = lambda *a, **k: m.git(*a, cwd=m.ROOT, **k)
ancestor = lambda x, y: not m.fails("git", "merge-base", "--is-ancestor", x, y, cwd=m.ROOT)
current = m.tree_bytes(m.ROOT, "origin/main", brief)
if current is None:
    sys.exit(0)
reviews = [p for p in g("ls-tree", "-r", "--name-only", "origin/main", "--", "transcripts/").splitlines()
           if re.fullmatch(rf"transcripts/REVIEW-{re.escape(layer)}-.*\.md", p)]
lines = m.check.read_lines(m.tree_bytes(m.ROOT, "origin/main", "log.jsonl") or b"")
if not reviews or not lines or not m.check.check(lines)["ok"]:
    sys.exit(0)
entries = list(map(json.loads, lines))
proposals = [e for i, e in enumerate(entries) if e["type"] == "proposal" and
             m.principal_at(entries, i, m.signer_blob(e)) not in (None, "counsel")]
for review in reviews:
    raw = m.tree_bytes(m.ROOT, "origin/main", review).decode("utf-8", "replace")
    text = raw.split("\n")
    if text[0] not in ("VERDICT: ACCEPT", "VERDICT: ACCEPT WITH OBLIGATIONS") or C not in raw:
        continue
    header = next((x for x in text if x.startswith("Reviewed tree:")), "")
    tokens = re.findall(r"\b[0-9a-fA-F]{40}\b", header) or re.findall(r"\b[0-9a-fA-F]{12}\b", header)
    commit = g("rev-parse", "--verify", tokens[0] + "^{commit}", ok=False) if tokens else ""
    if not commit or not ancestor(commit, "origin/main") or m.tree_bytes(m.ROOT, commit, brief) != current:
        continue
    additions = g("log", "--diff-filter=A", "--format=%H", "origin/main", "--", review).splitlines()
    merged = g("log", "--first-parent", "-1", "--format=%H", "origin/main", "--", review)
    at_merge = m.check.read_lines(m.tree_bytes(m.ROOT, merged, "log.jsonl") or b"")
    blob = g("rev-parse", "origin/main:" + review)
    for proposal in proposals:
        if m.log.canonical(proposal) not in at_merge:
            continue
        head = proposal["body"]["commit"]
        if any(x == head or ancestor(x, head) and not ancestor(x, merged + "^1") for x in additions):
            if g("rev-parse", "--verify", head + ":" + review, ok=False) == blob:
                print(review)
                sys.exit(0)
PY
}

# 1. The text and its read on main. 48 hours at most; a line every five minutes; a failed fetch is tried again.
S1=$(date +%s); i=0; RV=""
while :; do
  if timeout 120 git fetch -q origin main 2> /dev/null && git cat-file -e "origin/main:$F" 2> /dev/null; then
    git merge -q --ff-only origin/main 2> /dev/null   # review_gate loads tools/jack from the checkout
    RV=$(review_gate 2> "$X/gate.err"); rc=$?
    [ "$rc" = 0 ] || echo "1. the read's gate itself failed (exit $rc, $(date -u +%H:%MZ)): $(tail -n 1 "$X/gate.err"). Send counsel this line; this keeps waiting."
    [ -n "$RV" ] && break
  fi
  [ $(( $(date +%s) - S1 )) -ge 172800 ] && die "the text and an accepting read of it were not both on main within 48 hours; nothing entered"
  [ $((i % 5)) = 0 ] && echo "1. waiting for $F and an accepting REVIEW-$LAYER-*.md on main that read counsel's commit, by a party not counsel ($(date -u +%H:%MZ)). You may leave this."
  i=$((i+1)); sleep 60
done
git pull -q --ff-only || die "main does not fast-forward; nothing entered"
[ "$(git show "origin/main:$F" | sha256sum | cut -c1-64)" = "$T" ] || die "$F on main is not the text this paste names; nothing entered"
echo "1. on main: $F at sha256 $T, and an accepting read of it and of counsel's commit ($RV)"

# 2. Counsel's commit.
git fetch -q origin "$B" || die "cannot fetch $B; nothing entered"
git cat-file -e "$C^{commit}" 2> /dev/null || die "counsel's commit $C is not here; nothing entered"
[ "$(git rev-list --parents -n 1 "$C" | wc -w)" = 2 ] || die "counsel's commit is a merge or a root; nothing entered"
[ "$(git log -1 --format='%(trailers:key=Proposer,valueonly)' "$C" | sed '/^$/d')" = "counsel counsel-3" ] || die "counsel's commit lacks the trailer Proposer: counsel counsel-3; nothing entered"
matches "$C^" "$C" || die "counsel's commit is not exactly the text's change to judge/judge.py and the workflow; nothing entered"
echo "2. counsel's commit ${C:0:12}: judge/judge.py and .github/workflows/tests.yml, as the text gives them"
[ "$(state_ok)" = pushed ] && { echo "Done: main's judge is already the pushed one; nothing entered. Send counsel this line."; exit 0; }
build "nothing entered"
g=$(gate) || die "the push's read gate refuses $B: $g; nothing entered"
echo "2. the push's read gate admits $B at ${H:0:12}"

# 3. The grant.
s=$(state_ok) || die "main's judge or log could not be read as expected ($s); nothing entered"
case "$s" in
  pushed) echo "Done: main's judge is already the pushed one; nothing entered. Send counsel this line."; exit 0;;
  granted) echo "3. his grant of the text is already on main's log; nothing entered for it"
           after_merge 3 "his grant stands; nothing pushed";;
  none) after_merge 3 "nothing entered"
        fresh "nothing entered"
        case "$(state_ok)" in
          none) echo "3. entering the grant ($(date -u +%H:%MZ)): the verb signs, then runs the judge's self-check, which prints nothing while it runs. Leave it."
                if ! tools/jack decision grant "$SUBJ"; then
                  s=$(state_ok)
                  [ "$s" = granted ] || { [ "$s" = none ] && die "the grant was refused, and main's log shows no grant of the text; nothing entered"; die "the grant verb failed, and main's log could not be read ($s): whether the grant is on main is not known"; }
                  echo "3. the verb reported a failure, but his grant of the text is on main's log; going on"
                else
                  [ "$(state_ok)" = granted ] || die "the grant is not on main as entered"
                  echo "3. entered: the grant ($(date -u +%H:%MZ))"
                fi;;
          granted) echo "3. his grant of the text is already on main's log; nothing entered for it";;
          *) die "main changed or could not be read while this waited; nothing entered";;
        esac;;
esac

# 4. The push, at once; again after the next merge if main moved under it.
try=1
while :; do
  fresh "his grant stands; nothing pushed"
  case "$(state_ok)" in
    pushed) echo "Done: main's judge is already the pushed one. Send counsel this line."; exit 0;;
    granted) ;;
    *) die "his grant is not on main's log, or the log could not be read; nothing pushed";;
  esac
  build "his grant stands; nothing pushed"
  echo "4. try $try of $TRIES: pushing $B at ${H:0:12} ($(date -u +%H:%MZ)): the verb runs the tests and pins, then the self-check. Leave it."
  tools/jack push "$B" --review "$RV" 2>&1 | tee "$X/push.out"; rc=${PIPESTATUS[0]}
  s=$(state_ok)
  if [ "$s" = pushed ]; then
    [ "$rc" = 0 ] || echo "4. the verb reported a failure, but main's judge is the pushed one: the push is on main"
    echo "Done: his grant of the text and his push of its parts 2 and 3 are on main ($(date -u +%H:%MZ)). Send counsel this line."
    exit 0
  fi
  [ "$rc" = 0 ] && die "the verb reported success but main's judge is not the pushed one ($s); his grant stands"
  [ "$s" = granted ] || die "the push verb failed, and main's log or judge could not be read as expected ($s): whether the push is on main is not known; his grant stands"
  grep -q -e 'rejected (not a fast-forward' -e 'main is not up to date' "$X/push.out" || die "the push was refused for a reason other than main moving (above); his grant stands; nothing pushed"
  [ "$try" -ge "$TRIES" ] && die "the push was refused $TRIES times as main moved; his grant stands; nothing pushed"
  echo "4. main moved under the push ($(date -u +%H:%MZ)); the verb undid itself. Waiting for the next merge to land."
  try=$((try+1))
  after_merge 4 "his grant stands; nothing pushed"
done
}
