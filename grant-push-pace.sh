#!/bin/bash
# The sovereign's grant of counsel's pace text, transcripts/BRIEF-PACE-20261216-draft.md (A2.10), and then, once a builder
# has written its parts 2 and 3 on the push branch PACE-20261216-push and a reader of another family has accepted that
# code there, his push of them: the text's §5 step 3 in one paste. The grant is one `decision grant` under his key, whose
# subject is the A2.10 sentence naming the text's hash; a grant is not a `fix`: it zeroes no forecast. The push is
# `tools/jack push PACE-20261216-push --review <the branch's transcripts/REVIEW-PACE-20261216-code.md>`, built as main
# with the builder's commits cherry-picked onto it, checked, and checked again just before it runs.
#
# He pastes it once, whenever he is free, and may leave it: it waits for hours by design. Keep the machine awake.
# Run it only after grant-push-cap2.sh has printed Done: this one will not start beside that one, but that one does not
# know this one's name and would start beside it. Start no other paste of counsel's while it runs.
#   1. It waits, for at most 48 hours, until main holds the text at T and an accepting REVIEW-PACE-20261216-*.md of the
#      text (not the code's), whose Reviewed tree holds the text at T, proposed by a party other than counsel and merged
#      with the same blob: push_read_gate's checks for a layer, run here since this push opens none.
#   2. Unless his grant is already on main, it waits for a merge to land and three quiet rounds, and enters the grant.
#   3. It waits, for at most 48 hours, until the branch's last commit adds transcripts/REVIEW-PACE-20261216-code.md alone,
#      accepting, with Reviewed tree the commit before it, by a reader whose model's provider is not the builder's; the
#      builder's commits trailered, changing exactly judge/judge.py and .github/workflows/tests.yml from main's bytes.
#      Counsel files the build and the read through the courier once the grant is on main (the text, §5 step 4).
#   4. After the next merge lands and three quiet rounds, it checks the branch again, fetched afresh, builds the push as
#      main with the builder's commits on it, and pushes; on main moving under it, again after the next merge, three
#      tries in all.
# It is saved as ~/.cache/jack-grant-push-pace.sh.
{ # bash reads to the closing brace before it runs anything
set -u
R=renavondata/jack; RR=renavondata/opencode-runner
F=transcripts/BRIEF-PACE-20261216-draft.md
T=821fbebd6aeb2521ec02ea342401ebc8ea35acb16722b7d2deededcdae191817
LAYER=PACE-20261216
BR=PACE-20261216-push   # the push branch, on renavondata/jack and as the local branch the push names
RVF=transcripts/REVIEW-PACE-20261216-code.md
BJ=b311a9de3d4dbbcf40cdcdc075ccc2647f105821acd16c8ed0ffe5eb61295f9e   # judge/judge.py on main before the push
BW=edae388d9affbbedbde0963ebbe265b79f23f7a1d992424e7f5f8aff2c1d8c47   # .github/workflows/tests.yml before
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
# What main says: pushed (the code's review is on main), granted, none, unread; moved if main's two files are not BJ, BW.
state() { git fetch -q origin main && mainlog || { echo unread; return; }
  git cat-file -e "origin/main:$RVF" 2> /dev/null && { echo pushed; return; }
  local j w; j=$(git show origin/main:judge/judge.py | sha256sum | cut -c1-64) || { echo unread; return; }
  w=$(git show origin/main:.github/workflows/tests.yml | sha256sum | cut -c1-64) || { echo unread; return; }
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

# The push branch, built afresh: origin/main with C cherry-picked on it, checked; sets H and the local branch B.
# The push branch as fetched now: prints "L B" (its last commit, the base the builder started from) if it holds an accepting
# code read of the builder's commits as the text's §2 gives it, and nothing otherwise.
branch_ok() {
  git fetch -q origin "+refs/heads/$BR:refs/remotes/origin/$BR" 2> /dev/null || return 0
  python3 - "$BR" "$RVF" "$BJ" "$BW" <<'PY'
import hashlib, re, subprocess, sys
br, rvf, bj, bw = sys.argv[1:5]
def git(*a):
    r = subprocess.run(["git", *a], capture_output=True)
    if r.returncode: raise SystemExit(0)
    return r.stdout
L = git("rev-parse", f"origin/{br}").decode().strip()
ps = git("rev-list", "--parents", "-n", "1", L).decode().split()[1:]
if len(ps) != 1: sys.exit(0)
P = ps[0]
if git("diff", "--name-only", "--no-renames", P, L).decode().split() != [rvf]: sys.exit(0)
text = git("show", f"{L}:{rvf}").decode("utf-8", "replace").split("\n")
if text[0] not in ("VERDICT: ACCEPT", "VERDICT: ACCEPT WITH OBLIGATIONS"): sys.exit(0)
tree = next((x for x in text if x.startswith("Reviewed tree:")), "")
if re.findall(r"\b[0-9a-f]{40}\b", tree)[:1] != [P]: sys.exit(0)
reader = next((x for x in text if x.startswith("Reader:")), "")
m = re.search(r"model ([a-z0-9.-]+)/", reader)
if not m or "reviewer" not in reader: sys.exit(0)
if "Proposer: reviewer" not in git("log", "-1", "--format=%B", L).decode(): sys.exit(0)
B = git("merge-base", "origin/main", P).decode().strip()
commits = git("rev-list", "--reverse", f"{B}..{P}").decode().split()
if not commits: sys.exit(0)
providers = set()
for c in commits:
    if len(git("rev-list", "--parents", "-n", "1", c).decode().split()) != 2: sys.exit(0)
    t = git("log", "-1", "--format=%(trailers:key=Proposer,valueonly)", c).decode().strip()
    k = re.fullmatch(r"builder ([a-z0-9.-]+)/[a-z0-9.-]+ \S+", t)
    if not k: sys.exit(0)
    providers.add(k.group(1))
if len(providers) != 1 or m.group(1) in providers: sys.exit(0)
if sorted(git("diff", "--name-only", "--no-renames", B, P).decode().split()) != [".github/workflows/tests.yml", "judge/judge.py"]: sys.exit(0)
if git("rev-parse", f"{P}:judge/judge.py").decode().strip() == "c65aee96497393b1244fc38a4c42692e92aa9c07": sys.exit(0)   # the prototype, copied
if git("rev-parse", f"{P}:.github/workflows/tests.yml").decode().strip() == "82b8d9a1233efe314ff7e438610d458cefb2b87d": sys.exit(0)
for rev in (B, "origin/main"):
    if hashlib.sha256(git("show", f"{rev}:judge/judge.py")).hexdigest() != bj: sys.exit(0)
    if hashlib.sha256(git("show", f"{rev}:.github/workflows/tests.yml")).hexdigest() != bw: sys.exit(0)
print(L, B)
PY
}
# The push, built afresh: origin/main with the builder's commits (B..L^) cherry-picked onto it; its two files must be
# the builder's bytes; sets H and the local branch $BR, and writes the review file to $X/. $1 L, $2 B, $3 for a stop.
build() {
  rm -rf "$X/wt"; git worktree prune
  git worktree add -q --detach "$X/wt" origin/main || die "cannot make the push's worktree; $3"
  git -C "$X/wt" cherry-pick "$2..$1^" > /dev/null 2>&1 || { git -C "$X/wt" cherry-pick --abort 2> /dev/null; git worktree remove --force "$X/wt"; die "the builder's commits do not apply to main; $3"; }
  H=$(git -C "$X/wt" rev-parse HEAD)
  git worktree remove --force "$X/wt"
  [ "$(git diff --no-renames --name-only origin/main "$H" | sort | tr '\n' ' ')" = ".github/workflows/tests.yml judge/judge.py " ] || die "the push is not exactly the two files on main; $3"
  [ "$(git rev-parse "$H:judge/judge.py")" = "$(git rev-parse "$1^:judge/judge.py")" ] && [ "$(git rev-parse "$H:.github/workflows/tests.yml")" = "$(git rev-parse "$1^:.github/workflows/tests.yml")" ] || die "the push's two files are not the builder's bytes; $3"
  git show "$1:$RVF" > "$X/REVIEW-PACE-20261216-code.md" || die "cannot read the code's review; $3"
  git branch -f "$BR" "$H" || die "cannot set $BR; $3"
}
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


# 3. The builder's code and its read on the push branch. 48 hours at most; a line every ten minutes.
S3=$(date +%s); i=0
while :; do
  LB=$(branch_ok) && [ -n "$LB" ] && break
  [ $(( $(date +%s) - S3 )) -ge 172800 ] && die "the push branch did not carry an accepted code read within 48 hours; his grant stands; nothing pushed"
  [ $((i % 10)) = 0 ] && echo "3. waiting for $BR to carry the builder's code and an accepting read of it by another family ($(date -u +%H:%MZ)). You may leave this."
  i=$((i+1)); sleep 60
done
echo "3. $BR at ${LB%% *}: the builder's code, read and accepted by another family"

# 4. The push, after the next merge lands; checked again just before it runs; again after the next merge if main moved.
try=1
while :; do
  after_merge 4 "his grant stands; nothing pushed"
  fresh "his grant stands; nothing pushed"
  case "$(state_ok)" in
    pushed) echo "Done: the code's review is already on main. Send counsel this line."; exit 0;;
    granted) ;;
    *) die "his grant is not on main's log, main's two files moved, or the log could not be read; nothing pushed";;
  esac
  LB2=$(branch_ok)
  [ -n "$LB2" ] || die "the push branch no longer carries an accepted code read as checked; his grant stands; nothing pushed"
  [ "$LB2" = "$LB" ] || die "the push branch changed after it was read ($LB, now $LB2); his grant stands; nothing pushed"
  build "${LB%% *}" "${LB##* }" "his grant stands; nothing pushed"
  echo "4. try $try of $TRIES: pushing $BR at ${H:0:12} ($(date -u +%H:%MZ)): the verb runs the tests and pins, then the self-check. Leave it."
  tools/jack push "$BR" --review "$X/REVIEW-PACE-20261216-code.md" 2>&1 | tee "$X/push.out"; rc=${PIPESTATUS[0]}
  s=$(state_ok)
  if [ "$s" = pushed ]; then
    [ "$rc" = 0 ] || echo "4. the verb reported a failure, but the code's review is on main: the push is on main"
    echo "Done: his grant of the text and his push of its parts 2 and 3 are on main ($(date -u +%H:%MZ)). Send counsel this line."
    exit 0
  fi
  [ "$rc" = 0 ] && die "the verb reported success but the code's review is not on main ($s); his grant stands"
  [ "$s" = granted ] || die "the push verb failed, and main could not be read as expected ($s): whether the push is on main is not known; his grant stands"
  grep -q -e 'rejected (not a fast-forward' -e 'main is not up to date' "$X/push.out" || die "the push was refused for a reason other than main moving (above); his grant stands; nothing pushed"
  [ "$try" -ge "$TRIES" ] && die "the push was refused $TRIES times as main moved; his grant stands; nothing pushed"
  echo "4. main moved under the push ($(date -u +%H:%MZ)); the verb undid itself."
  try=$((try+1))
done
}
