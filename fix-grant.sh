#!/bin/bash
# The sovereign's grant for transcripts/FIX-20261207-proposal-check.md (A2.10: code is written to a text he has read),
# counsel's text that takes the proposal verb's own run of the tests, pins and kernel count out of tools/jack. A reader
# of each of two other families passed it cold (runner issues #1690 and #1691, after four earlier reads; the review is
# transcripts/REVIEW-FIX-20261207-proposal-check.md). The builder's fix session (transcripts/sessions/fix.md) looks for
# this grant on main before it writes a line. It enters one `decision grant` under his key, and nothing else.
#
# It waits as the second copy of the re-cut's grant paste did, which entered at seq 10670 on 7 December. While no open
# pull request's live head ends in a merge entry, no merge is under way. A grant is no repair (judge/status.py,
# item_process), but any sovereign entry drops the resolutions entered since the last merge, so it also waits for a log
# with no resolution after its last merge, and while a request of counsel's runs. Any session holding entries it has
# signed and not yet proposed loses them when main moves, by this grant or by any merge. The decision verb's self-check
# took about 25 minutes on his machine on 7 December and prints nothing while it runs; if main moves meanwhile, the verb's
# push is refused, it undoes itself, and nothing is entered: send counsel what it printed before pasting again. It is saved as jack-fix-grant.sh.
set -u
R=renavondata/jack; RR=renavondata/opencode-runner
T=fb30ba69039bbf07643600699ddcd8d418e2711120421cf69283bdc781084ccb   # transcripts/FIX-20261207-proposal-check.md on main
X=~/.cache/jack-fix-grant
SUBJ="A2.10 for transcripts/FIX-20261207-proposal-check.md: before entering this I read transcripts/FIX-20261207-proposal-check.md at sha256 $T and approved it unchanged."
die() { echo "Stopped: $*"; echo "Send counsel everything printed above before pasting anything again."; exit 1; }

command -v pgrep > /dev/null || die "pgrep is not here, so this cannot tell whether another paste is running"
if pgrep -f '/\.cache/jack-(paste(-read|-open|-replay)?|propose|promote2?)\.sh' > /dev/null; then die "another paste of counsel's is still running here"; fi
if pgrep -f '/\.cache/jack-grant2?\.sh' > /dev/null; then die "a grant paste for the re-cut is still running here"; fi
p=$(pgrep -f '/\.cache/jack-fix-grant\.sh')
others=$(printf '%s\n' "$p" | grep -v -x -e "$$" -e '')
[ -z "$others" ] || die "another copy of this paste is running here (process $others)"
cd ~/git/jack-guy || die "there is no ~/git/jack-guy"
git switch -q main || die "cannot switch to main"
[ "$(gh api user --jq .login)" = gfrmin ] || die "gh is not signed in as gfrmin"
git pull -q --ff-only || die "main does not fast-forward"
[ -z "$(git status --porcelain)" ] || die "the tree is not clean"
mkdir -p "$X" || die "cannot make $X"

mainlog() { git show origin/main:log.jsonl > "$X/main.jsonl" 2> /dev/null && [ -s "$X/main.jsonl" ] && \
  python3 -c 'import json, sys; [json.loads(l) for l in open(sys.argv[1])]' "$X/main.jsonl" 2> /dev/null; }
# What the log says of this grant: prints granted, none or unread.
state() { git fetch -q origin main && mainlog || { echo unread; return; }; W="read transcripts/FIX-20261207-proposal-check.md at sha256 $T" python3 -c '
import json, os, sys
es = [json.loads(l) for l in open(sys.argv[1])]
g = [e for e in es if e["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "grant" and os.environ["W"] in str(e["body"].get("subject", ""))]
print("granted" if g else "none")' "$X/main.jsonl"; }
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
# 1. The text, before anything is entered. T is the text he read.
git fetch -q origin main || die "main could not be fetched; nothing entered"
git cat-file -e origin/main:transcripts/FIX-20261207-proposal-check.md 2> /dev/null || die "transcripts/FIX-20261207-proposal-check.md is not on main yet; nothing entered"
[ "$(git show origin/main:transcripts/FIX-20261207-proposal-check.md 2> /dev/null | sha256sum | cut -c1-64)" = "$T" ] || die "transcripts/FIX-20261207-proposal-check.md on main is not the text this paste names"
case "$(state)" in
  granted) echo "Done: his grant for this text is already on main's log; nothing entered. Send counsel this line."; exit 0;;
  none) ;;
  *) die "main's log could not be read; nothing entered";;
esac
echo "1. the text: transcripts/FIX-20261207-proposal-check.md at sha256 $T, on main"

# 2. The wait: three quiet rounds running. It has no last hour.
q=0
while :; do
  why=""
  quiet_round || why="a merge is in progress, a request of counsel's is in flight, or a resolution follows the last merge"
  if [ -z "$why" ]; then q=$((q+1)); else q=0; fi
  [ "$q" -ge 3 ] && break
  echo "2. waiting ($(date -u +%H:%MZ): ${why:-quiet round $q of 3}). You may leave this."
  sleep 30
done

# 3. The grant.
git pull -q --ff-only || die "main does not fast-forward; nothing entered"
[ "$(git show origin/main:transcripts/FIX-20261207-proposal-check.md | sha256sum | cut -c1-64)" = "$T" ] || die "the text changed on main while this waited; nothing entered"
[ "$(state)" = none ] || die "the log changed while this waited ($(state)); nothing entered"
quiet_round || { echo "Stopped: a merge began as this was about to enter the grant; nothing entered. You may paste this again."; exit 0; }
echo "3. entering the grant: the verb signs, then runs the judge's self-check, which can take half an hour and prints nothing"
tools/jack decision grant "$SUBJ" || die "the grant was refused"
git pull -q --ff-only || die "main does not fast-forward after the grant"
[ "$(state)" = granted ] || die "the grant is not on main as entered"
echo "4. entered: the grant"
echo "Done: his grant for transcripts/FIX-20261207-proposal-check.md is on main's log. Send counsel this line."
