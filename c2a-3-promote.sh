#!/bin/bash
# The sovereign's promotion of C2a at C2a-3 (BRIEF-C2a-3; the opening note's part 3), 5 December 2026. It enters one
# `decision promote C2a` under his key, with the acts evidence committed on main, and nothing else. The verb itself
# reads the status at main's head, with the tests run verified at that head, and refuses unless it reads
# "promote C2a: lawful". It waits for: the acts evidence on main; a tests run at main's head completed green; a quiet
# lane. Only the herald merges into main, and `tools/jack merge` first pushes a merge entry to the pull request and then
# waits for its checks (about half an hour) before GitHub merges it. So while no open pull request's head ends in a
# merge entry, main cannot move during the verb's few minutes. Open proposals and re-proposals do not move main (6 Dec:
# waiting for none to be open could hold this for hours); what merges after the promotion is staled and re-proposed by
# the herald as usual. This copy is saved as jack-promote2.sh and refuses while the first copy (jack-promote.sh) runs.
set -u
R=renavondata/jack; RR=renavondata/opencode-runner
ACTS=transcripts/evidence/acts-c2a3-20261205T215900Z.csv
A=44a70e2e47d01ffdaa727553b7770e5236a21debf834ab6217c6638a4690a4d6
X=~/.cache/jack-c2a-3-promote
die() { echo "Stopped: $*"; echo "Send counsel everything printed above before pasting anything again."; exit 1; }

command -v pgrep > /dev/null || die "pgrep is not here, so this cannot tell whether another paste is running"
if pgrep -f '/\.cache/jack-(paste(-read|-open|-replay)?|grant|propose)\.sh' > /dev/null; then die "another paste of counsel's is still running here"; fi
p=$(pgrep -f '/\.cache/jack-promote2?\.sh')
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
# What the log says of the window: prints open, promoted, closed, unopened or unread.
state() { git fetch -q origin main && mainlog || { echo unread; return; }; python3 -c '
import json, sys
es = [json.loads(l) for l in open(sys.argv[1])]
o = [e for e in es if e["type"] == "push" and e["ts"] > "2026-11-30T00:00:00Z"]
if not o: print("unopened"); sys.exit()
p = [e for e in es if e["type"] == "decision" and e["body"].get("kind") in ("promote", "veto") and e["seq"] > o[0]["seq"]]
print("promoted" if any(e["body"]["kind"] == "promote" for e in p) else "closed" if p else "open")' "$X/main.jsonl"; }
# A tests run at main's head, pushed on main, completed with success: 0 yes, 1 not yet.
green() { local h; h=$(git rev-parse origin/main) && \
  [ "$(gh api "repos/$R/actions/workflows/tests.yml/runs?head_sha=$h&event=push&branch=main&per_page=5" --jq '[.workflow_runs[] | select(.status == "completed" and .conclusion == "success")] | length')" -ge 1 ]; }

quiet_round() {
  local n h s c t=0
  git fetch -q origin main || return 1
  mainlog || return 1
  for n in $(gh api "repos/$R/pulls?state=open&per_page=100" --jq '.[].number') ; do   # a merge in progress: a live head
    h=$(gh api "repos/$R/pulls/$n" --jq .head.sha) || return 1                         # (main's log a byte-prefix of
    git fetch -q origin "$h" 2> /dev/null || git fetch -q origin "+refs/pull/$n/head:refs/remotes/pr/$n" || return 1
    git show "$h:log.jsonl" > "$X/pr.jsonl" 2> /dev/null || continue                    # its log, the herald's own test)
    [ "$(stat -c %s "$X/pr.jsonl")" -gt "$(stat -c %s "$X/main.jsonl")" ] || continue          # with entries main lacks)
    cmp -s <(head -c "$(stat -c %s "$X/main.jsonl")" "$X/pr.jsonl") "$X/main.jsonl" || continue   # whose last entry
    [ "$(tail -n 1 "$X/pr.jsonl" | python3 -c 'import json, sys; print(json.load(sys.stdin)["type"])')" = merge ] && return 1  # is a merge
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
# 1. The acts evidence on main, and the window open.
LAST=$(date -u -d 2026-12-06T22:00:00Z +%s)
until git fetch -q origin main && git cat-file -e "origin/main:$ACTS" 2> /dev/null; do
  [ "$(date -u +%s)" -ge "$LAST" ] && die "the acts evidence was not on main by 2026-12-06T22:00Z; nothing entered"
  echo "1. waiting ($(date -u +%H:%MZ): the acts evidence is not on main yet). You may leave this."
  sleep 120
done
[ "$(git show "origin/main:$ACTS" | sha256sum | cut -c1-64)" = "$A" ] || die "$ACTS on main is not the file this paste names"
case "$(state)" in
  promoted) echo "Done: C2a is already promoted at C2a-3; nothing entered. Send counsel this line."; exit 0;;
  closed) die "C2a-3 is already closed by a veto; nothing entered";;
  unopened) die "C2a-3's opening push is not on main's log; nothing entered";;
  open) ;;
  *) die "main's log could not be read; nothing entered";;
esac
echo "1. the acts evidence: $ACTS at sha256 $A, on main; C2a-3 open"

# 2. The wait: a green tests run at main's head, and three quiet rounds running.
q=0
while :; do
  [ "$(date -u +%s)" -ge "$LAST" ] && die "no quiet slot by 2026-12-06T22:00Z; nothing entered"
  why=""
  git fetch -q origin main
  if ! green; then why="the tests run at main's head is not complete and green yet"
  elif ! quiet_round; then why="a merge is in progress, or a resolution follows the last merge"
  fi
  if [ -z "$why" ]; then q=$((q+1)); else q=0; fi
  [ "$q" -ge 3 ] && break
  echo "2. waiting ($(date -u +%H:%MZ): ${why:-quiet round $q of 3}). You may leave this."
  sleep 30
done

# 3. The promotion. The verb reads the status itself and refuses unless it is lawful; it then places the run, the runs
# and the acts as evidence and enters the decision.
git pull -q --ff-only || die "main does not fast-forward; nothing entered"
[ "$(state)" = open ] || die "the log changed while this waited ($(state)); nothing entered"
green || die "the tests run at main's head is not green after the wait; nothing entered. Paste again."
quiet_round || die "the lane was no longer quiet at the promotion; nothing entered. Paste again."
echo "3. promoting; the verb reads the status first (several minutes)."
tools/jack decision promote C2a --acts "$ACTS" || die "the promotion was refused"
git pull -q --ff-only || die "main does not fast-forward after the promotion"
[ "$(state)" = promoted ] || die "the promotion is not on main as entered"
echo "Done: C2a is promoted at C2a-3. Send counsel this line."
