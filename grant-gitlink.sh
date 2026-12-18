#!/bin/bash
# The sovereign's grant of counsel's closing text, transcripts/BRIEF-GITLINK-20261218-draft.md (A2.10), and nothing more:
# the text's §4 step 3. The grant is one `decision grant` under his key, whose subject is the A2.10 sentence naming the
# text's hash; a grant is not a `fix`: it zeroes no forecast. His push of the code is a second paste, cut once the
# builder's code and its read by another family are on the push branch, pinned to them, and passed by the adviser.
#
# He pastes it once, after push-pace.sh has printed Done, and may leave it. Keep the machine awake. Start no other paste
# of counsel's while it runs: this one will not start beside one.
#   1. It waits, for at most 48 hours, until main holds the text at T and an accepting REVIEW-GITLINK-20261218-*.md of it,
#      whose Reviewed tree holds the text at T, proposed by a party other than counsel and merged with the same blob:
#      push_read_gate's checks for a layer, which the push verb does not run for a push that opens none. The read is
#      filed only once his pace push is on main (the text's §4 step 2).
#   2. Unless his grant is already on main, it waits for a merge to land and three quiet rounds, checks the text and
#      that read again, and enters the grant.
# It is saved as ~/.cache/jack-grant-gitlink.sh.
{ # bash reads to the closing brace before it runs anything
set -u
R=renavondata/jack; RR=renavondata/opencode-runner
F=transcripts/BRIEF-GITLINK-20261218-draft.md
T=0bfec9a7585bd2570ad0ebe3f806e8a97ca9eafedf59200b848ea9710532f86b
LAYER=GITLINK-20261218
BR=GITLINK-20261218-push   # the push branch, on renavondata/jack and as the local branch the push names
RVF=transcripts/REVIEW-GITLINK-20261218-code.md
BJ=9f7e2ca2882538c0ef8bad3d62bd4d8dad4fba832b1c5fb72a5b50f77b467d81   # judge/judge.py on main after his pace push, before this push
BW=e194ac2030b8568f562104b1a1758b3bc89bdcafbc01d1e6c3a75301c27be3f4   # tests/test_promotion_scan.py, likewise
TRIES=3
X=~/.cache/jack-grant-gitlink
SUBJ="A2.10 for $F: before entering this I read $F at sha256 $T and approved it unchanged."
die() { echo "Stopped: $*"; echo "Send counsel everything printed above before pasting anything again."; exit 1; }

OTHERS='/\.cache/jack-(paste(-read|-open|-replay)?|propose|promote2?|install-[a-z0-9]+|hold-l1a|hold-fix|hold-bundle(-amend-only)?|ruleset|grant2?|grant-texts|grant-push-cap|fix-grant|grant-text|grant-push-cap2|grant-pace|push-pace)\.sh'
alone() {  # stops unless no other paste of counsel's, and no other copy of this one, is running here. Never call it in
  local p others   # $(...): a subshell of this script would count as another copy. The lone pgrep in $(...) is exec'd.
  pgrep -f "$OTHERS" > /dev/null && die "another paste of counsel's is running here; $1"
  p=$(pgrep -f '/\.cache/jack-grant-gitlink\.sh')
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
# What main says: pushed (the code's review is on main), granted, none, unread; moved if main's two files are not BJ, BW.
state() { git fetch -q origin main && mainlog || { echo unread; return; }
  git cat-file -e "origin/main:$RVF" 2> /dev/null && { echo pushed; return; }
  local j w; j=$(git show origin/main:judge/judge.py | sha256sum | cut -c1-64) || { echo unread; return; }
  w=$(git show origin/main:tests/test_promotion_scan.py | sha256sum | cut -c1-64) || { echo unread; return; }
  [ "$j" = "$BJ" ] && [ "$w" = "$BW" ] || { echo moved; return; }
  W="read $F at sha256 $T" python3 -c '
import json, os, sys
es = [json.loads(l) for l in open(sys.argv[1])]
g = [e for e in es if e["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "grant" and os.environ["W"] in str(e["body"].get("subject", ""))]
print("granted" if g else "none")' "$X/main.jsonl"; }
state_ok() {  # state, read again on a failed read; fails on moved
  local k s
  for k in 1 2 3 4 5 6 7 8 9 10; do
    s=$(state)
    case "$s" in pushed|granted|none) echo "$s"; return 0;; moved) echo "$s"; return 1;; esac
    sleep 30
  done
  echo unread; return 1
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

# The outside read of the text, as tools/jack's push_read_gate checks one for a layer: an accepting
# REVIEW-GITLINK-20261218-*.md (not the code's) whose Reviewed tree holds the text at T, proposed by a party other than
# counsel and merged with the same blob. Prints its path; nothing if none.
review_gate() {
  python3 - "$LAYER" "$F" <<'PY'
import importlib.machinery, importlib.util, json, re, sys
l = importlib.machinery.SourceFileLoader('jackcli', 'tools/jack')
s = importlib.util.spec_from_loader('jackcli', l); m = importlib.util.module_from_spec(s); l.exec_module(m)
layer, brief = sys.argv[1:3]
g = lambda *a, **k: m.git(*a, cwd=m.ROOT, **k)
ancestor = lambda x, y: not m.fails("git", "merge-base", "--is-ancestor", x, y, cwd=m.ROOT)
current = m.tree_bytes(m.ROOT, "origin/main", brief)
if current is None:
    sys.exit(0)
reviews = [p for p in g("ls-tree", "-r", "--name-only", "origin/main", "--", "transcripts/").splitlines()
           if re.fullmatch(rf"transcripts/REVIEW-{re.escape(layer)}-.*\.md", p) and not p.endswith("-code.md")]
lines = m.check.read_lines(m.tree_bytes(m.ROOT, "origin/main", "log.jsonl") or b"")
if not reviews or not lines or not m.check.check(lines)["ok"]:
    sys.exit(0)
entries = list(map(json.loads, lines))
proposals = [e for i, e in enumerate(entries) if e["type"] == "proposal" and
             m.principal_at(entries, i, m.signer_blob(e)) not in (None, "counsel")]
for review in reviews:
    raw = m.tree_bytes(m.ROOT, "origin/main", review).decode("utf-8", "replace")
    text = raw.split("\n")
    if text[0] not in ("VERDICT: ACCEPT", "VERDICT: ACCEPT WITH OBLIGATIONS"):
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
  [ $((i % 5)) = 0 ] && echo "1. waiting for $F and an accepting read of it on main, by a party not counsel ($(date -u +%H:%MZ)). You may leave this."
  i=$((i+1)); sleep 60
done
git pull -q --ff-only || die "main does not fast-forward; nothing entered"
[ "$(git show "origin/main:$F" | sha256sum | cut -c1-64)" = "$T" ] || die "$F on main is not the text this paste names; nothing entered"
echo "1. on main: $F at sha256 $T, and an accepting read of it ($RV)"

# 2. The grant.
s=$(state_ok) || die "main's two files moved, or its log could not be read ($s); nothing entered"
case "$s" in
  pushed) echo "Done: the code's review is already on main; nothing entered. Send counsel this line."; exit 0;;
  granted) echo "2. his grant of the text is already on main's log; nothing entered for it";;
  none) after_merge 2 "nothing entered"
        fresh "nothing entered"
        RV2=$(review_gate 2> "$X/gate.err") || die "the read's gate itself failed just before the grant: $(tail -n 1 "$X/gate.err"); nothing entered"
        [ -n "$RV2" ] || die "no accepting read of the text stands on main just before the grant; nothing entered"
        echo "2. checked again just before the grant: the text at sha256 $T and an accepting read of it ($RV2)"
        case "$(state_ok)" in
          none) echo "2. entering the grant ($(date -u +%H:%MZ)): the verb signs, then runs the judge's self-check, which prints nothing while it runs. Leave it."
                if ! tools/jack decision grant "$SUBJ"; then
                  s=$(state_ok)
                  [ "$s" = granted ] || { [ "$s" = none ] && die "the grant was refused, and main's log shows no grant of the text; nothing entered"; die "the grant verb failed, and main's log could not be read ($s): whether the grant is on main is not known"; }
                  echo "2. the verb reported a failure, but his grant of the text is on main's log; going on"
                else
                  [ "$(state_ok)" = granted ] || die "the grant is not on main as entered"
                  echo "2. entered: the grant ($(date -u +%H:%MZ))"
                fi;;
          granted) echo "2. his grant of the text is already on main's log; nothing entered for it";;
          *) die "main changed or could not be read while this waited; nothing entered";;
        esac;;
esac


echo "Done: his grant of the text is on main ($(date -u +%H:%MZ)). Send counsel this line."
exit 0
}
