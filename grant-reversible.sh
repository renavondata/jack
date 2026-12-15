#!/bin/bash
# The sovereign's grant of counsel's short text, transcripts/RECUT-C2-reversible-20261215.md (A2.10: code is written to
# a text he has read), whose subject is the sentence the text's last line gives him to type: that he read it at T and
# approved it unchanged, and that by its section 5 he replaces what that section lists. It enters that one `decision
# grant` under his key and nothing else. A grant is not a `fix`: it zeroes no forecast (judge/status.py counts only
# a `fix` among his decisions as a repair). It stops at once if that grant is already on main, and enters nothing
# unless the text on main hashes to T. Adapted from agent/pastes grant-texts.sh at 6015d475, which ran on 14 December.
# Keep the machine awake while it waits. Paste no other paste of counsel's meanwhile: each refuses while another runs.
#
# He pastes it once, whenever he is free, and may leave it. 1. If the text is not on main yet, it waits for it, for at
# most 48 hours, a line every five minutes. 2. If it sees the text reach main by a merge that has just
# landed, it goes straight on (for that one case this reverses the merge wait of ADVISER.md 754); otherwise it first
# waits for a merge to begin and then to land, for at most 12 hours. 3. Then it waits for three quiet rounds: no open pull request whose live head ends in a
# merge entry, no request of counsel's running, and no resolution after the last merge (any sovereign entry drops the
# resolutions entered since the last merge; judge/status.py). Any session holding entries it has signed and not yet
# proposed loses them when main moves, by this grant or by any merge. The decision verb's self-check takes about 25
# minutes and prints nothing while it runs (this says so before it starts); if main moves meanwhile, the verb's push is
# refused, it undoes itself, and nothing is entered: send counsel what it printed before pasting again. It is saved as
# ~/.cache/jack-grant-texts.sh.
{ # bash reads to the closing brace before it runs anything
set -u
R=renavondata/jack; RR=renavondata/opencode-runner
FS=(transcripts/RECUT-C2-reversible-20261215.md)
TS=(09061f92f92568b1a3637a84cf6885fd5943efd1daadee9d7f95ddc8bbf53b33)
X=~/.cache/jack-grant-texts
[ "${#FS[@]}" = "${#TS[@]}" ] || { echo "Stopped: the paste names ${#FS[@]} texts and ${#TS[@]} hashes"; exit 1; }
die() { echo "Stopped: $*"; echo "Send counsel everything printed above before pasting anything again."; exit 1; }

command -v pgrep > /dev/null || die "pgrep is not here, so this cannot tell whether another paste is running"
if pgrep -f '/\.cache/jack-(paste(-read|-open|-replay)?|propose|promote2?|install-[a-z0-9]+|hold-l1a|hold-fix|hold-bundle(-amend-only)?|ruleset)\.sh' > /dev/null; then die "another paste of counsel's is still running here"; fi
if pgrep -f '/\.cache/jack-grant2?\.sh' > /dev/null; then die "a grant paste for the re-cut is still running here"; fi
p=$(pgrep -f '/\.cache/jack-grant-texts\.sh')
others=$(printf '%s\n' "$p" | grep -v -x -e "$$" -e '')
[ -z "$others" ] || die "another copy of this paste is running here (process $others)"
pgrep -f '/\.cache/jack-(fix-grant|grant-text)\.sh' > /dev/null && die "a single-text grant paste is running here; nothing entered"
cd ~/git/jack-guy || die "there is no ~/git/jack-guy"
git switch -q main || die "cannot switch to main"
[ "$(gh api user --jq .login)" = gfrmin ] || die "gh is not signed in as gfrmin"
git pull -q --ff-only || die "main does not fast-forward"
[ -z "$(git status --porcelain)" ] || die "the tree is not clean"
mkdir -p "$X" || die "cannot make $X"

mainlog() { git show origin/main:log.jsonl > "$X/main.jsonl" 2> /dev/null && [ -s "$X/main.jsonl" ] && \
  python3 -c 'import json, sys; [json.loads(l) for l in open(sys.argv[1])]' "$X/main.jsonl" 2> /dev/null; }
# What the log says of this grant: prints granted, none or unread.
state() { git fetch -q origin main && mainlog || { echo unread; return; }; W="read $F at sha256 $T" python3 -c '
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
# A merge under way: an open pull request whose live head's log has main's as a byte prefix, ends in a merge entry main
# lacks, made within 120 minutes, and whose checks have not failed (the amendment's L1a). is_merging tests one: 0 yes,
# 1 no, 2 unread (taken as still under way). merging prints the first such pull request's number, or nothing.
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
late() { [ $(( $(date +%s) - START )) -ge 43200 ]; }
granted_now() { [ "$(state)" = granted ]; }   # 0: this text's grant is on main
MERGED=no      # yes once a merge has landed in this paste's wait (step 1 or 2), or once it has entered a grant
DONE=""        # the texts granted, as this paste found or entered them
for idx in "${!FS[@]}"; do
F=${FS[$idx]}; T=${TS[$idx]}
SUBJ="A2.10 for $F: before entering this I read $F at sha256 $T and approved it unchanged. By its section 5 I replace what that section lists."
START=$(date +%s)
echo "Text $((idx+1)) of ${#FS[@]}: $F"

# 1. The text, before anything is entered. T is the text he read. If F is not on main yet, it waits for it, for at most
# 48 hours, with a line every five minutes; a failed fetch is tried again. If it arrives during the wait by a merge that
# has just landed (seen within ten minutes of it), step 2 is skipped. Step 2's 12 hours begin once the text is there.
i=0; ABSENT=no
while :; do
  if timeout 120 git fetch -q origin main 2> /dev/null; then
    if git cat-file -e "origin/main:$F" 2> /dev/null; then
      # Its arrival counts as a merge just landed only if it was seen absent at a good fetch, main's head is a merge
      # committed within the last ten minutes, and main's log ends in a merge entry; otherwise step 2 waits for one.
      if [ "$ABSENT" = yes ] && [ $(( $(date +%s) - $(git log -1 --format=%ct origin/main) )) -le 600 ] && mainlog && \
         [ "$(tail -n 1 "$X/main.jsonl" | python3 -c 'import json, sys; print(json.load(sys.stdin)["type"])' 2> /dev/null)" = merge ]; then
        MERGED=yes; echo "1. $F has just reached main by a merge that has just landed ($(date -u +%H:%MZ))"
      fi
      break
    fi
    ABSENT=yes   # seen absent at a good fetch
  fi
  [ $(( $(date +%s) - START )) -ge 172800 ] && die "$F did not reach main within 48 hours; nothing entered for $F or after it"
  [ $((i % 5)) = 0 ] && echo "1. waiting for $F to reach main ($(date -u +%H:%MZ)). You may leave this."
  i=$((i+1)); sleep 60
done
START=$(date +%s)
[ "$(git show "origin/main:$F" 2> /dev/null | sha256sum | cut -c1-64)" = "$T" ] || die "$F on main is not the text this paste names; nothing entered for $F or after it"
for k in 1 2 3 4 5 6 7 8 9 10; do
  case "$(state)" in
    granted) echo "1. his grant for $F is already on main's log; nothing entered for it"; DONE="$DONE $F"; continue 2;;
    none) break;;
    *) [ "$k" = 10 ] && die "main's log could not be read; nothing entered for $F or after it"; sleep 30;;
  esac
done
if granted_now; then echo "1. his grant for $F is already on main's log; nothing entered for it"; DONE="$DONE $F"; continue; fi
echo "1. the text: $F at sha256 $T, on main"

# 2. The wait for a merge to begin, then to end with main moved. Twelve hours at most; a line every five minutes.
# A merge that ends with main unmoved (its checks failed, or its 120 minutes passed) is not the moment: wait for the next.
# It is skipped when the text reached main during step 1's wait.
while [ "$MERGED" = no ]; do
  i=0; n=""
  while :; do
    late && die "no merge began and landed within 12 hours; nothing entered for $F or after it"
    n=$(merging) || n=""
    [ -n "$n" ] && break
    [ $((i % 5)) = 0 ] && echo "2. waiting for a merge to begin ($(date -u +%H:%MZ)). You may leave this."
    i=$((i+1)); sleep 60
  done
  L0=$(wc -l < "$X/main.jsonl")   # main's log as merging last read it
  echo "2. a merge is under way: pull request #$n ($(date -u +%H:%MZ))"
  i=0
  while :; do
    late && die "pull request #$n had not ended within 12 hours; nothing entered for $F or after it"
    is_merging "$n"; r=$?
    [ "$r" = 1 ] && break   # merged, closed, its checks failed, or its 120 minutes passed
    [ $((i % 5)) = 0 ] && echo "2. waiting for #$n to end ($(date -u +%H:%MZ)). You may leave this."
    i=$((i+1)); sleep 60
  done
  if git fetch -q origin main && mainlog && [ "$(wc -l < "$X/main.jsonl")" -gt "$L0" ]; then
    echo "2. #$n has ended and main has moved ($(date -u +%H:%MZ))"; MERGED=yes; break
  fi
  echo "2. #$n has ended but main has not moved, or could not be read ($(date -u +%H:%MZ)); waiting for the next merge. You may leave this."
  sleep 60
done
if granted_now; then echo "2. his grant for $F is already on main's log; nothing entered for it"; DONE="$DONE $F"; continue; fi

# 2b and 3. Three quiet rounds running, as before; then the start's checks again, since he may have been away for hours.
# A failed read, or a lane no longer quiet at the last look, sends it back to wait, within the 12 hours.
while :; do
  q=0
  while :; do
    late && die "no quiet minute and a half within 12 hours; nothing entered for $F or after it"
    why=""
    quiet_round || why="a merge is in progress, a request of counsel's is in flight, or a resolution follows the last merge"
    if [ -z "$why" ]; then q=$((q+1)); else q=0; fi
    [ "$q" -ge 3 ] && break
    echo "2b. waiting ($(date -u +%H:%MZ): ${why:-quiet round $q of 3}). You may leave this."
    sleep 30
  done
  if pgrep -f '/\.cache/jack-(paste(-read|-open|-replay)?|propose|promote2?|install-[a-z0-9]+|hold-l1a|hold-fix|hold-bundle(-amend-only)?|ruleset)\.sh' > /dev/null; then die "another paste of counsel's is running here; nothing entered for $F or after it"; fi
  if pgrep -f '/\.cache/jack-grant2?\.sh' > /dev/null; then die "a grant paste for the re-cut is running here; nothing entered for $F or after it"; fi
  pgrep -f '/\.cache/jack-(fix-grant|grant-text)\.sh' > /dev/null && die "a single-text grant paste is running here; nothing entered for $F or after it"
  p=$(pgrep -f '/\.cache/jack-grant-texts\.sh')
  others=$(printf '%s\n' "$p" | grep -v -x -e "$$" -e '')
  [ -z "$others" ] || die "another copy of this paste is running here (process $others); nothing entered for $F or after it"
  [ "$(git branch --show-current)" = main ] || die "the checkout is no longer on main; nothing entered for $F or after it"
  [ -z "$(git status --porcelain)" ] || die "the tree is no longer clean; nothing entered for $F or after it"
  git pull -q --ff-only || { echo "3. main could not be pulled ($(date -u +%H:%MZ)); waiting again. You may leave this."; continue; }
  [ "$(git show "origin/main:$F" | sha256sum | cut -c1-64)" = "$T" ] || die "$F changed on main while this waited; nothing entered for it or after it"
  case "$(state)" in
    granted) echo "3. his grant for $F is already on main's log; nothing entered for it"; DONE="$DONE $F"; continue 2;;
    none) ;;
    *) echo "3. main's log could not be read ($(date -u +%H:%MZ)); waiting again. You may leave this."; continue;;
  esac
  quiet_round && break
  echo "3. the lane was not quiet at the last look ($(date -u +%H:%MZ)); waiting again. You may leave this."
done
if granted_now; then echo "3. his grant for $F is already on main's log; nothing entered for it"; DONE="$DONE $F"; continue; fi
echo "3. entering the grant for $F ($(date -u +%H:%MZ)): the verb signs, then runs the judge's self-check, which took about 25 minutes on 7 December and prints nothing while it runs. Leave it."
tools/jack decision grant "$SUBJ" || die "the grant for $F was refused; nothing entered for it or after it"
for k in 1 2 3 4 5 6 7 8 9 10; do   # confirm it on main; a failed read is tried again
  case "$(state)" in
    granted) break;;
    none) die "the grant for $F is not on main as entered";;
    *) [ "$k" = 10 ] && die "main could not be read to confirm the grant for $F"; sleep 30;;
  esac
done
echo "4. entered: the grant for $F"
MERGED=yes; DONE="$DONE $F"
done
echo "Done: his grant for${DONE} is on main's log. Send counsel this line."
exit 0
}
