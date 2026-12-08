#!/bin/bash
# The sovereign's grants for several texts of counsel's, in order (A2.10: code is written to a text he has read). FS
# names the texts and TS the SHA-256 of the bytes he read of each, in the same order; they are the only lines to change
# for other texts. For each text in turn it enters one `decision grant` under his key, whose subject says he read F at
# T and approved it unchanged, and nothing else. It passes over a text whose grant is already on main, and enters
# nothing for a text unless F on main hashes to T; a stop at one text enters none of those after it.
#
# He pastes it once, whenever he is free, and may leave it (his "Yes", ADVISER.md 715, and his words of 716), even while
# the amendment's grant paste runs: it waits for that paste to end, and enters nothing unless his grant of the amendment
# is then on main. For each text it waits first for F to reach main, for at most 48 hours (the adviser's ask, 728).
# Before a grant it waits for a merge to begin and then to land, for at most 12 hours, printing a line every five
# minutes, unless one has landed in this paste's wait or it has just entered a grant, and the text was on main at its
# turn (the adviser's 754). Before each grant it
# waits, as the second copy of the re-cut's grant paste did (seq 10670, 7 December), for three quiet rounds: no open
# pull request whose live head ends in a merge entry, no request of counsel's running, and no resolution after the last merge (any sovereign entry
# drops the resolutions entered since the last merge; judge/status.py). Any session holding entries it has signed and
# not yet proposed loses them when main moves, by this grant or by any merge. The decision verb's self-check took about
# 25 minutes on his machine on 7 December and prints nothing while it runs (this says so before it starts); if main
# moves meanwhile, the verb's push is refused, it undoes itself, and nothing is entered: send counsel what it printed
# before pasting again. It is saved as ~/.cache/jack-grant-texts.sh.
{ # bash reads to the closing brace before it runs anything
set -u
R=renavondata/jack; RR=renavondata/opencode-runner
FS=(transcripts/L1A-20261208-herald.md transcripts/FIX-20261208-evidence-runner.md)
TS=(3bcd2a4f743ce25054f068228259e754d8d79ccdbbe8177588c2aa8cb555de74 074ad614e7e403667ab7b6341fbc32ee8f33efb3569f34906e27223df1613fd3)
AF=transcripts/RECUT-C2-AMEND-20261208.md   # his grant of the amendment comes first (L1a's text): this paste enters nothing before it
AT=8a3a5da2f3ca1289485f852751347e8e2b2ecf718dfece9b83ca5f565b1c459e
X=~/.cache/jack-grant-texts
[ "${#FS[@]}" = "${#TS[@]}" ] || { echo "Stopped: the paste names ${#FS[@]} texts and ${#TS[@]} hashes"; exit 1; }
die() { echo "Stopped: $*"; echo "Send counsel everything printed above before pasting anything again."; exit 1; }

command -v pgrep > /dev/null || die "pgrep is not here, so this cannot tell whether another paste is running"
if pgrep -f '/\.cache/jack-(paste(-read|-open|-replay)?|propose|promote2?)\.sh' > /dev/null; then die "another paste of counsel's is still running here"; fi
if pgrep -f '/\.cache/jack-grant2?\.sh' > /dev/null; then die "a grant paste for the re-cut is still running here"; fi
p=$(pgrep -f '/\.cache/jack-grant-texts\.sh')
others=$(printf '%s\n' "$p" | grep -v -x -e "$$" -e '')
[ -z "$others" ] || die "another copy of this paste is running here (process $others)"
# 0. The amendment's grant paste (saved as ~/.cache/jack-grant-text.sh) may be running here. While it runs, this paste
# touches no repository, so that its fetches cannot collide with that paste's verb; it waits for it to end, for at most
# 72 hours (that paste may itself run some 60), with a line every five minutes.
i=0; W0=$(date +%s)
while pgrep -f '/\.cache/jack-(fix-grant|grant-text)\.sh' > /dev/null; do
  [ $(( $(date +%s) - W0 )) -ge 259200 ] && die "the amendment's grant paste was still running after 72 hours; nothing entered"
  [ $((i % 5)) = 0 ] && echo "0. waiting for the amendment's grant paste, running here, to end ($(date -u +%H:%MZ)). You may leave this."
  i=$((i+1)); sleep 60
done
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
for k in 1 2 3 4 5 6 7 8 9 10; do   # his grant of the amendment must be on main before any grant here
  case "$(F=$AF T=$AT state)" in
    granted) echo "0. his grant of $AF is on main's log"; break;;
    none) die "his grant of $AF is not on main's log, and L1a's text is granted only after it; nothing entered";;
    *) [ "$k" = 10 ] && die "main's log could not be read; nothing entered"; sleep 30;;
  esac
done
MERGED=no      # yes once a merge has landed in this paste's wait (step 2), or once it has entered a grant
DONE=""        # the texts granted, as this paste found or entered them
for idx in "${!FS[@]}"; do
F=${FS[$idx]}; T=${TS[$idx]}
SUBJ="A2.10 for $F: before entering this I read $F at sha256 $T and approved it unchanged."
START=$(date +%s)
echo "Text $((idx+1)) of ${#FS[@]}: $F"

# 1. The text, before anything is entered. T is the text he read. If F is not on main yet, it waits for it, for at most
# 48 hours, with a line every five minutes; a failed fetch is tried again. Step 2's 12 hours begin once the text is there.
i=0
while :; do
  if git fetch -q origin main 2> /dev/null && git cat-file -e "origin/main:$F" 2> /dev/null; then break; fi
  git cat-file -e "origin/main:$F" 2> /dev/null || MERGED=no   # not on main at its turn: a merge wait again before its grant (the adviser's 721 and 754)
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
# It is skipped only when a merge has landed in this paste's wait, or it has just entered a grant, and this text was
# on main at its turn.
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
  if pgrep -f '/\.cache/jack-(paste(-read|-open|-replay)?|propose|promote2?)\.sh' > /dev/null; then die "another paste of counsel's is running here; nothing entered for $F or after it"; fi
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
echo "Done: his grants for${DONE} are on main's log. Send counsel this line."
exit 0
}
