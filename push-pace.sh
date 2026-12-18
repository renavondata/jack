#!/bin/bash
# The sovereign's push of the pace text's parts 2 and 3 (transcripts/BRIEF-PACE-20261216-draft.md, granted at seq 11643):
# its second paste, pinned to bytes (the text's §2, "His push"). It pushes PACE-20261216-push, built as main with the
# builder's commits cherry-picked onto it (an earlier read's commit, left in place by the mend, is not pushed), with
# the last code read's review file as the push's review.
#
# It pushes only these bytes:
#   the builder's head   ad19b3d606a9339b24eab838cf2341d00f1a1d74 (runners #2009 and #2014, gpt-6.1-sol)
#   its base on main     b8a084ab58892f4f185d0f292d4ac551534e5b34
#   judge/judge.py               sha256 9f7e2ca2882538c0ef8bad3d62bd4d8dad4fba832b1c5fb72a5b50f77b467d81
#   .github/workflows/tests.yml  sha256 32f184b7a124dbcbe572cae7a11dab18f33ebb00a5535ce44ad5de15fbd231e2
#   tests/test_promotion_scan.py sha256 e194ac2030b8568f562104b1a1758b3bc89bdcafbc01d1e6c3a75301c27be3f4
#   the review commit    9ba0ab011479d872af2d0ae805abbcb201393d6a (the code read, a family not the builder's)
#
# He pastes it once and may leave it: it waits for the next merge to land and three quiet rounds, checks everything
# afresh, and pushes; on main moving under it, again after the next merge, three tries in all. Keep the machine awake.
# Start no other paste of counsel's while it runs. It is saved as ~/.cache/jack-push-pace.sh.
{ # bash reads to the closing brace before it runs anything
set -u
R=renavondata/jack; RR=renavondata/opencode-runner
BR=PACE-20261216-push
RVF=transcripts/REVIEW-PACE-20261216-code.md
LH=ad19b3d606a9339b24eab838cf2341d00f1a1d74
B0=b8a084ab58892f4f185d0f292d4ac551534e5b34
RC=9ba0ab011479d872af2d0ae805abbcb201393d6a
SJ=9f7e2ca2882538c0ef8bad3d62bd4d8dad4fba832b1c5fb72a5b50f77b467d81
SW=32f184b7a124dbcbe572cae7a11dab18f33ebb00a5535ce44ad5de15fbd231e2
ST=e194ac2030b8568f562104b1a1758b3bc89bdcafbc01d1e6c3a75301c27be3f4
BJ=b311a9de3d4dbbcf40cdcdc075ccc2647f105821acd16c8ed0ffe5eb61295f9e   # judge/judge.py on main before the push
BW=edae388d9affbbedbde0963ebbe265b79f23f7a1d992424e7f5f8aff2c1d8c47   # .github/workflows/tests.yml before
TRIES=3
X=~/.cache/jack-push-pace
die() { echo "Stopped: $*"; echo "Send counsel everything printed above before pasting anything again."; exit 1; }

OTHERS='/\.cache/jack-(paste(-read|-open|-replay)?|propose|promote2?|install-[a-z0-9]+|hold-l1a|hold-fix|hold-bundle(-amend-only)?|ruleset|grant2?|grant-texts|grant-push-cap|fix-grant|grant-text|grant-push-cap2|grant-pace|grant-push-pace)\.sh'
alone() {  # stops unless no other paste of counsel's, and no other copy of this one, is running here.
  local p others
  pgrep -f "$OTHERS" > /dev/null && die "another paste of counsel's is running here; $1"
  p=$(pgrep -f '/\.cache/jack-push-pace\.sh')
  others=$(printf '%s\n' "$p" | grep -v -x -e "$$" -e '')
  [ -z "$others" ] || die "another copy of this paste is running here (process $others); $1"
}
command -v pgrep > /dev/null || die "pgrep is not here, so this cannot tell whether another paste is running"
alone "nothing pushed"
cd ~/git/jack-guy || die "there is no ~/git/jack-guy"
git switch -q main || die "cannot switch to main"
[ "$(gh api user --jq .login)" = gfrmin ] || die "gh is not signed in as gfrmin"
git pull -q --ff-only || die "main does not fast-forward"
[ -z "$(git status --porcelain)" ] || die "the tree is not clean"
mkdir -p "$X" || die "cannot make $X"

mainlog() { git show origin/main:log.jsonl > "$X/main.jsonl" 2> /dev/null && [ -s "$X/main.jsonl" ] && \
  python3 -c 'import json, sys; [json.loads(l) for l in open(sys.argv[1])]' "$X/main.jsonl" 2> /dev/null; }
# What main says: pushed (the code's review is on main), ready (main's two files are the base's, no scan tests), moved, unread.
state() { git fetch -q origin main && mainlog || { echo unread; return; }
  git cat-file -e "origin/main:$RVF" 2> /dev/null && { echo pushed; return; }
  git cat-file -e origin/main:tests/test_promotion_scan.py 2> /dev/null && { echo moved; return; }
  local j w; j=$(git show origin/main:judge/judge.py | sha256sum | cut -c1-64) || { echo unread; return; }
  w=$(git show origin/main:.github/workflows/tests.yml | sha256sum | cut -c1-64) || { echo unread; return; }
  [ "$j" = "$BJ" ] && [ "$w" = "$BW" ] && echo ready || echo moved; }
state_ok() { local k s; for k in 1 2 3 4 5 6 7 8 9 10; do s=$(state); case "$s" in pushed|ready) echo "$s"; return 0;; moved) echo "$s"; return 1;; esac; sleep 30; done; echo unread; return 1; }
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
fresh() {
  alone "$1"
  [ "$(git branch --show-current)" = main ] || die "the checkout is no longer on main; $1"
  [ -z "$(git status --porcelain)" ] || die "the tree is no longer clean; $1"
  git pull -q --ff-only || die "main does not fast-forward; $1"
}
# The push branch, fetched afresh, against the pins. Prints nothing on success, the first failure otherwise.
pins_ok() {
  git fetch -q origin "+refs/heads/$BR:refs/remotes/origin/$BR" 2> /dev/null || { echo "cannot fetch $BR"; return; }
  python3 - "$BR" "$RVF" "$LH" "$B0" "$RC" "$SJ" "$SW" "$ST" <<'PY'
import hashlib, re, subprocess, sys
br, rvf, lh, b0, rc, sj, sw, st = sys.argv[1:9]
def git(*a):
    r = subprocess.run(["git", *a], capture_output=True)
    if r.returncode: print("git " + " ".join(a) + " failed"); sys.exit(0)
    return r.stdout
def no(why): print(why); sys.exit(0)
head = git("rev-parse", f"origin/{br}").decode().strip()
if head != rc: no(f"{br} is at {head}, not the named review commit {rc}")
ps = git("rev-list", "--parents", "-n", "1", rc).decode().split()[1:]
if ps != [lh]: no(f"the review commit's parent is {ps}, not the named builder's head {lh}")
if git("diff", "--name-only", "--no-renames", lh, rc).decode().split() != [rvf]: no("the review commit changes more than the review file")
for path, want in (("judge/judge.py", sj), (".github/workflows/tests.yml", sw), ("tests/test_promotion_scan.py", st)):
    if hashlib.sha256(git("show", f"{lh}:{path}")).hexdigest() != want: no(f"{path} at the builder's head is not the named bytes")
text = git("show", f"{rc}:{rvf}").decode("utf-8", "replace").split("\n")
if text[0] not in ("VERDICT: ACCEPT", "VERDICT: ACCEPT WITH OBLIGATIONS"): no("the review does not accept")
tree = next((x for x in text if x.startswith("Reviewed tree:")), "")
if re.findall(r"\b[0-9a-f]{40}\b", tree)[:1] != [lh]: no("the review's Reviewed tree is not the builder's head")
reader = next((x for x in text if x.startswith("Reader:")), "")
m = re.search(r"model ([a-z0-9.-]+)/", reader)
if not m or "reviewer" not in reader: no("the review has no reviewer's Reader line")
every = git("rev-list", "--reverse", f"{b0}..{lh}").decode().split()
providers, builders, files = set(), [], set()
for c in every:
    if len(git("rev-list", "--parents", "-n", "1", c).decode().split()) != 2: no(f"commit {c[:12]} is not a single-parent commit")
    t = git("log", "-1", "--format=%(trailers:key=Proposer,valueonly)", c).decode().strip()
    changed = git("diff-tree", "--no-commit-id", "--name-only", "--no-renames", "-r", c).decode().split()
    if changed == [rvf] and re.fullmatch(r"reviewer [a-z0-9.-]+/[a-z0-9.-]+ \S+", t):
        continue   # an earlier read's commit, left in place by the mend (pace-build.md step 7): not pushed
    k = re.fullmatch(r"builder ([a-z0-9.-]+)/[a-z0-9.-]+ \S+", t)
    if not k: no(f"commit {c[:12]} is neither a builder's nor an earlier read's")
    providers.add(k.group(1)); builders.append(c); files.update(changed)
if not builders: no("no builder commits between the base and the head")
if m.group(1) in providers: no("the reader is of a builder's family")
if sorted(files) != [".github/workflows/tests.yml", "judge/judge.py", "tests/test_promotion_scan.py"]: no("the builder's commits do not change exactly the three files")
if " ".join(builders) != " ".join(git("log", "--reverse", "--format=%H", "--invert-grep", "--grep=^Proposer: reviewer ", f"{b0}..{lh}").decode().split()): no("the builder's commits could not be listed alone")
PY
}
# The push, built afresh: origin/main with the builder's commits (B0..LH) cherry-picked onto it; its three files must be
# the named bytes, it must count within the cap; sets H and the local branch $BR, and writes the review file to $X/.
build() {
  rm -rf "$X/wt"; git worktree prune
  git worktree add -q --detach "$X/wt" origin/main || die "cannot make the push's worktree; $1"
  BC=$(git log --reverse --format=%H --invert-grep --grep='^Proposer: reviewer ' "$B0..$LH")   # the builder's commits, as pins_ok checked them
  [ -n "$BC" ] || die "no builder commits to push; $1"
  git -C "$X/wt" cherry-pick $BC > /dev/null 2>&1 || { git -C "$X/wt" cherry-pick --abort 2> /dev/null; git worktree remove --force "$X/wt"; die "the builder's commits do not apply to main; $1"; }
  H=$(git -C "$X/wt" rev-parse HEAD)
  git worktree remove --force "$X/wt"
  [ "$(git diff --no-renames --name-only origin/main "$H" | sort | tr '\n' ' ')" = ".github/workflows/tests.yml judge/judge.py tests/test_promotion_scan.py " ] || die "the push is not exactly the three files on main; $1"
  for pv in "judge/judge.py $SJ" ".github/workflows/tests.yml $SW" "tests/test_promotion_scan.py $ST"; do
    [ "$(git show "$H:${pv%% *}" | sha256sum | cut -c1-64)" = "${pv##* }" ] || die "${pv%% *} in the push is not the named bytes; $1"
  done
  python3 - "$H" <<'PY' || die "the push counts over the cap (above); $1"
import json, subprocess, sys
sys.path.insert(0, ".")
from judge import judge as j
scope = json.loads(subprocess.run(["git", "show", sys.argv[1] + ":judge/scope.json"], capture_output=True, check=True).stdout)
n = j.counted_lines(".", sys.argv[1], scope["counted"])
print(f"   the push counts {n} lines against the cap {scope['cap']}")
sys.exit(0 if n <= scope["cap"] else 1)
PY
  git show "$RC:$RVF" > "$X/REVIEW-PACE-20261216-code.md" || die "cannot read the code's review; $1"
  git branch -f "$BR" "$H" || die "cannot set $BR; $1"
}

s=$(state_ok) || die "main's judge or workflow moved, or main already has the scan tests, or its log could not be read ($s); nothing pushed"
[ "$s" = pushed ] && { echo "Done: the code's review is already on main; nothing pushed. Send counsel this line."; exit 0; }
why=$(pins_ok); [ -z "$why" ] || die "$why; nothing pushed"
echo "1. $BR is at the named review commit, on the named builder's head, with the named bytes"
build "nothing pushed"
echo "1. the push builds on main as it stands: ${H:0:12}; it is built again just before it is pushed"
try=1
while :; do
  after_merge 2 "nothing pushed"
  fresh "nothing pushed"
  case "$(state_ok)" in
    pushed) echo "Done: the code's review is already on main. Send counsel this line."; exit 0;;
    ready) ;;
    *) die "main's judge or workflow moved, or its log could not be read; nothing pushed";;
  esac
  why=$(pins_ok); [ -z "$why" ] || die "$why; nothing pushed"
  build "nothing pushed"
  MB=$(git rev-parse HEAD)   # his main as fresh pulled it: the main this push is built for (ADVISER.md 998, F3)
  echo "2. try $try of $TRIES: pushing $BR at ${H:0:12} ($(date -u +%H:%MZ)): the verb runs the tests and pins, then the self-check. Leave it."
  tools/jack push "$BR" --review "$X/REVIEW-PACE-20261216-code.md" 2>&1 | tee "$X/push.out"; rc=${PIPESTATUS[0]}
  s=$(state_ok)
  if [ "$s" = pushed ]; then
    [ "$rc" = 0 ] || echo "2. the verb reported a failure, but the code's review is on main: the push is on main"
    echo "Done: his push of the pace text's parts 2 and 3 is on main ($(date -u +%H:%MZ)). Send counsel this line."
    exit 0
  fi
  [ "$rc" = 0 ] && die "the verb reported success but the code's review is not on main ($s)"
  [ "$s" = ready ] || die "the push verb failed, and main could not be read as expected ($s): whether the push is on main is not known"
  grep -q -e 'rejected (not a fast-forward' -e 'main is not up to date' "$X/push.out" || die "the push was refused for a reason other than main moving (above); nothing pushed"
  git fetch -q origin main || die "the push was refused, and main could not be fetched to see whether it moved; nothing pushed"
  [ "$(git rev-parse origin/main)" != "$MB" ] || die "the push was refused, but main has not moved since it was built: the network, the sign-in or a rule refused it (above); nothing pushed"
  [ "$try" -ge "$TRIES" ] && die "the push was refused $TRIES times as main moved; nothing pushed"
  echo "2. main moved under the push ($(date -u +%H:%MZ)); the verb undid itself."
  try=$((try+1))
done
}
