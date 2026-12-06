#!/bin/bash
# Counsel's sign guard for counsel/hands-under-the-law-20261206, the folded proposal (after sign-guard-note.sh at agent/guards cc35fefb).
#   RECUT, RULING, REVNOTE, REVRECUT, CASES, OPEN and REQ must be set, each to the sha256 an ADVISER.md entry gives for that file; without all seven it stops before any call.
#   Every one of the eight files is pinned by hash, so if main moves one of them the guard stops before the push. A merge of main that it made by then stays as a local commit, unpushed.
#   CHECK_ONLY tests the lane's conditions and not the pins; the pins are tested by the full run, before the push and after it.
#   CHECK_ONLY=1 bash sign-guard-fold.sh  -> prints the guard and stops.
#   bash sign-guard-fold.sh               -> if the guard holds: brings the branch up to main, checks it, pushes (never forced), files the sign request.
set -u
NAME=hands-under-the-law-20261206
B=counsel/$NAME
WT=/home/claude/wt-fold
RUN=/home/claude/wt-requests
NOTE=0db0f3983ad2e88753fcbb1942b81c657eff342fd1193967632bb72b2b54ddc2
RECUT=${RECUT:?set RECUT to the sha256 of the re-cut as read}
RULING=${RULING:?set RULING to the sha256 of the ruling as read}
REVNOTE=${REVNOTE:?set REVNOTE to the sha256 of the review file of the note, as given in ADVISER.md}
REVRECUT=${REVRECUT:?set REVRECUT to the sha256 of the review file of the re-cut, as given in ADVISER.md}
CASES=${CASES:?set CASES to the sha256 of transcripts/CASES.md, as given in ADVISER.md}
OPEN=${OPEN:?set OPEN to the sha256 of transcripts/COUNSEL-OPEN.md, as given in ADVISER.md}
REQ=${REQ:?set REQ to the sha256 of the request file of the proposal, as given in ADVISER.md}
FILES="transcripts/CASES.md transcripts/COUNSEL-OPEN.md transcripts/NOTE-20261206-hands-under-the-law.md transcripts/RECUT-C2-20261206.md transcripts/REVIEW-NOTE-20261206-hands-under-the-law.md transcripts/REVIEW-RECUT-C2-20261206.md transcripts/RULING-20261206-pieces.md transcripts/requests/$NAME.jsonl "
TRAILERS=$'Model: anthropic/claude-fable-5-2\nProposer: counsel claude-fable-5-2 session_01VpB3TmgGAZzmgFKiUvgrcY\nCo-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>\nClaude-Session: https://claude.ai/code/session_01VpB3TmgGAZzmgFKiUvgrcY'
die() { echo "STOP: $*"; exit 1; }
echo "hashes the branch must carry: note $NOTE; re-cut $RECUT; ruling $RULING; review of the note $REVNOTE; review of the re-cut $REVRECUT; cases $CASES; COUNSEL-OPEN $OPEN; request $REQ"
now=$(date -u +%s)
git -C "$WT" fetch -q origin "+refs/heads/main:refs/remotes/origin/main" || die "fetch failed"
mainlog=$(mktemp -p /home/claude/work); git -C "$WT" show origin/main:log.jsonl > "$mainlog"
live=""; stale=""
for n in $(gh api 'repos/renavondata/jack/pulls?state=open&per_page=50' --jq '.[].number') ; do
  case " 125 316 562 " in *" $n "*) continue;; esac
  h=$(gh api "repos/renavondata/jack/pulls/$n" --jq .head.sha) || die "pull $n unread"
  git -C "$WT" fetch -q origin "$h" 2>/dev/null || git -C "$WT" fetch -q origin "+refs/pull/$n/head:refs/remotes/pr/$n" || die "head of #$n unread"
  if cmp -s <(git -C "$WT" show "$h:log.jsonl" | head -c "$(stat -c %s "$mainlog")") "$mainlog"; then live="$live $n"; else stale="$stale $n"; fi
done
rm -f "$mainlog"
signs=$(gh api 'repos/renavondata/opencode-runner/actions/workflows/counsel-sign.yml/runs?per_page=10' --jq '[.workflow_runs[] | select(.status!="completed")] | length') || die "runs unread"
old_rp=$(gh api 'repos/renavondata/opencode-runner/actions/workflows/repropose.yml/runs?per_page=10' --jq '[.workflow_runs[] | select(.status!="completed") | select((now - (.created_at|fromdateiso8601)) > 300)] | length') || die "runs unread"
runs=$(gh api 'repos/renavondata/opencode-runner/actions/runs?status=in_progress&per_page=20' --jq '.workflow_runs[] | select(.name=="opencode" or .name=="repropose") | .id') || die "runs unread"
busy2=0; oldest_other=0; detail=""
for r in $runs; do
  read -r nm rn st < <(gh api "repos/renavondata/opencode-runner/actions/runs/$r/jobs" --jq '.jobs[0] | "\(.name) \(.runner_name) \(.started_at)"')
  [ "$st" = null ] && continue
  age=$(( (now - $(date -u -d "$st" +%s)) / 60 ))
  detail="$detail $r($nm)@$rn:${age}m"
  if [ "$rn" = steel-opencode-2 ]; then busy2=1; elif [ "$nm" = run ] && [ "$age" -gt "$oldest_other" ]; then oldest_other=$age; fi
done
queued=$(gh api 'repos/renavondata/opencode-runner/actions/runs?status=queued&per_page=20' --jq '[.workflow_runs[] | select(.created_at > "2026-12-01") | select(.name=="opencode" or .name=="repropose" or .name=="counsel-sign")] | length') || die "runs unread"
m=$((10#$(date -u +%M)))
echo "$(date -u +%H:%M:%SZ) live_prs=[${live# }] stale_prs=[${stale# }] sign_inflight=$signs repropose_older_than_5min=$old_rp jobs:${detail:- none} build_runner_busy=$busy2 queued=$queued minute=$m"
ok=1
[ -z "$live" ] || { echo " 1 fails: a live pull request is open:$live"; ok=0; }
[ "$signs" = 0 ] && [ "$old_rp" = 0 ] || { echo " 2 fails: a counsel-sign run, or a repropose older than 5 minutes, in flight"; ok=0; }
[ "$busy2" = 0 ] && [ "$queued" = 0 ] || { echo " 3 fails: steel-opencode-2 busy or a job queued"; ok=0; }
[ "$oldest_other" -le 25 ] || { echo " 4 fails: a session on the other runner started ${oldest_other} min ago"; ok=0; }
dstate=$(gh api repos/renavondata/opencode-runner/actions/workflows/diary.yml --jq .state) || die "diary state unread"
echo " diary workflow state: $dstate"
{ [ "$dstate" != active ] || [ $m -lt 7 ] || [ $m -gt 25 ]; } || { echo " 5 fails: minute $m is inside 07-25 and the diary is active"; ok=0; }
[ "$ok" = 1 ] || { echo "guard: not now"; exit 9; }
echo "guard: holds"
[ "${CHECK_ONLY:-0}" = 1 ] && exit 0

cd "$WT" || die "no worktree"
git status --porcelain | grep -q . && die "worktree not clean"
git fetch -q origin "+refs/heads/main:refs/remotes/origin/main" || die "fetch failed"
if git ls-remote --exit-code origin "refs/heads/$B" >/dev/null 2>&1; then
  git fetch -q origin "+refs/heads/$B:refs/remotes/origin/$B" || die "fetch of the branch failed"
  git merge-base --is-ancestor "origin/$B" HEAD || die "origin/$B is not an ancestor of the local head; nothing pushed"
fi
if ! cmp -s <(git show origin/main:log.jsonl) <(git show HEAD:log.jsonl); then
  echo "main moved to $(git rev-parse --short=8 origin/main); merging it into the local head"
  git -c user.name=counsel -c user.email=counsel@jack.invalid merge -q --no-edit -m "Merge main into $B" -m "$TRAILERS" origin/main \
    || { git merge --abort; die "merging main conflicts; nothing pushed"; }
fi
check() {
  cmp -s <(git show origin/main:log.jsonl) <(git show "$1:log.jsonl") || die "$1: log.jsonl is not main's"
  f=$(git diff --name-only origin/main "$1" | LC_ALL=C sort | tr '\n' ' ')
  [ "$f" = "$FILES" ] || die "$1: diff vs main is [$f]"
  [ "$(git show "$1:transcripts/NOTE-20261206-hands-under-the-law.md" | sha256sum | cut -c1-64)" = "$NOTE" ] || die "$1: the note's hash changed"
  [ "$(git show "$1:transcripts/RECUT-C2-20261206.md" | sha256sum | cut -c1-64)" = "$RECUT" ] || die "$1: the re-cut's hash changed"
  [ "$(git show "$1:transcripts/RULING-20261206-pieces.md" | sha256sum | cut -c1-64)" = "$RULING" ] || die "$1: the ruling's hash changed"
  [ "$(git show "$1:transcripts/REVIEW-NOTE-20261206-hands-under-the-law.md" | sha256sum | cut -c1-64)" = "$REVNOTE" ] || die "$1: the hash of the note's review file changed"
  [ "$(git show "$1:transcripts/REVIEW-RECUT-C2-20261206.md" | sha256sum | cut -c1-64)" = "$REVRECUT" ] || die "$1: the hash of the re-cut's review file changed"
  [ "$(git show "$1:transcripts/CASES.md" | sha256sum | cut -c1-64)" = "$CASES" ] || die "$1: the hash of CASES.md changed"
  [ "$(git show "$1:transcripts/COUNSEL-OPEN.md" | sha256sum | cut -c1-64)" = "$OPEN" ] || die "$1: the hash of COUNSEL-OPEN.md changed"
  [ "$(git show "$1:transcripts/requests/$NAME.jsonl" | sha256sum | cut -c1-64)" = "$REQ" ] || die "$1: the hash of the request file changed"
  [ "$(git show "$1:transcripts/COUNSEL-OPEN.md" | grep -c '^| 75 |')" = 1 ] || die "$1: row 75 is not there once"
  git merge-base --is-ancestor origin/main "$1" || die "$1 does not contain main"
}
check HEAD
H=$(git rev-parse HEAD)
echo "local head $H checked: log == main's ($(git rev-parse --short=8 origin/main)); eight files"
echo "push: git push origin HEAD:refs/heads/$B"
git push origin "HEAD:refs/heads/$B" 2>&1 | sed 's/^/  remote answer: /'
git fetch -q origin "+refs/heads/main:refs/remotes/origin/main" "+refs/heads/$B:refs/remotes/origin/$B"
[ "$(git rev-parse "origin/$B")" = "$H" ] || die "the remote head is $(git rev-parse "origin/$B"), not $H; no request filed"
check "origin/$B"
echo "remote head $H checked after the push, against main $(git rev-parse --short=8 origin/main)"

cd "$RUN" || die "no requests worktree"
git status --porcelain | grep -q . && die "requests worktree not clean"
git fetch -q --depth 5 origin counsel-requests && git merge -q --ff-only FETCH_HEAD || die "counsel-requests not fast-forwardable"
STAMP=$(date -u +%Y%m%dT%H%M); ID="sign-$STAMP-sign-$NAME"
printf '{"id":"%s","act":"sign","branch":"%s"}\n' "$ID" "$B" > "requests/$ID.json"
git add "requests/$ID.json" && git -c user.name=counsel -c user.email=counsel@jack.invalid commit -q -m "request: sign $B" -m "$TRAILERS" || die "commit of the request failed"
[ "$(git ls-remote origin refs/heads/counsel-requests | cut -f1)" = "$(git rev-parse HEAD~1)" ] || die "counsel-requests moved; request committed locally, not pushed"
git push origin HEAD:counsel-requests 2>&1 | sed 's/^/  remote answer: /'
echo "request $ID pushed at $(date -u +%H:%M:%SZ): remote $(git ls-remote origin refs/heads/counsel-requests | cut -f1) local $(git rev-parse HEAD)"
