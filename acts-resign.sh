#!/bin/bash
# Re-sign the acts evidence on the same branch (ADVISER 520, 521). Run by hand at each scheduled check:
#   bash /home/claude/work/acts-resign.sh          -> checks the guard; if it holds, re-cuts if main moved, pushes (never
#                                                     forced), verifies the remote head, and files the sign request.
#   CHECK_ONLY=1 bash /home/claude/work/acts-resign.sh  -> prints the guard and stops.
set -u
B=counsel/c2a-3-acts-20261205T215900Z
WT=/home/claude/wt-c2a-3-acts-20261205T215900Z
RUN=/home/claude/opencode-runner
A=44a70e2e47d01ffdaa727553b7770e5236a21debf834ab6217c6638a4690a4d6
FILES="transcripts/evidence/acts-c2a3-20261205T215900Z-raw.csv transcripts/evidence/acts-c2a3-20261205T215900Z.csv transcripts/evidence/guy_acts3.sha256 transcripts/requests/c2a-3-acts-20261205T215900Z.jsonl "
TRAILERS=$'Model: anthropic/claude-opus-5-5\nProposer: counsel claude-opus-5-5 session_01VpB3Tknxi9JkERuANTGHDk\nCo-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>\nClaude-Session: https://claude.ai/code/session_01VpB3Tknxi9JkERuANTGHDk'
die() { echo "STOP: $*"; exit 1; }

# Optional: WATCH_PR=<n> waits (up to WATCH_MAX seconds, default 500) for pull request <n> to be merged before the guard.
if [ -n "${WATCH_PR:-}" ]; then
  end=$(( $(date -u +%s) + ${WATCH_MAX:-500} ))
  until [ "$(gh api "repos/renavondata/jack/pulls/$WATCH_PR" --jq '.merged_at // ""')" != "" ]; do
    [ "$(date -u +%s)" -ge "$end" ] && { echo "$(date -u +%H:%M:%SZ) #$WATCH_PR not merged yet; stop"; exit 9; }
    sleep 10
  done
  echo "$(date -u +%H:%M:%SZ) #$WATCH_PR merged"
fi
now=$(date -u +%s)

# The guard (ADVISER 520, as amended in 524): all five must hold.
git -C "$WT" fetch -q origin "+refs/heads/main:refs/remotes/origin/main" || die "fetch failed"
mainlog=$(mktemp); git -C "$WT" show origin/main:log.jsonl > "$mainlog"
live=""; stale=""
for n in $(gh api 'repos/renavondata/jack/pulls?state=open&per_page=50' --jq '.[].number') ; do
  case " 125 316 562 1877 " in *" $n "*) continue;; esac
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
[ "${W5_OFF:-0}" = 1 ] || { [ $m -lt 7 ] || [ $m -gt 25 ]; } || { echo " 5 fails: minute $m is inside 07-25"; ok=0; }
[ "$ok" = 1 ] || { echo "guard: not now"; exit 9; }
echo "guard: holds"
[ "${CHECK_ONLY:-0}" = 1 ] && exit 0

# The re-cut (ADVISER 521, condition 1): the branch's log must be main's at push time.
cd "$WT" || die "no worktree"
git status --porcelain | grep -q . && die "worktree not clean"
git fetch -q origin "+refs/heads/main:refs/remotes/origin/main" "+refs/heads/$B:refs/remotes/origin/$B" || die "fetch failed"
git merge-base --is-ancestor "origin/$B" HEAD || die "origin/$B is not an ancestor of the local head; nothing pushed"
if ! cmp -s <(git show origin/main:log.jsonl) <(git show HEAD:log.jsonl); then
  echo "main moved to $(git rev-parse --short=8 origin/main); merging it into the local head"
  git -c user.name=counsel -c user.email=counsel@jack.invalid merge -q --no-edit -m "Merge main into $B" -m "$TRAILERS" origin/main \
    || { git merge --abort; die "merging main conflicts; nothing pushed"; }
fi
check() {  # $1: the commit to check
  cmp -s <(git show origin/main:log.jsonl) <(git show "$1:log.jsonl") || die "$1: log.jsonl is not main's"
  f=$(git diff --name-only origin/main "$1" | LC_ALL=C sort | tr '\n' ' ')
  [ "$f" = "$FILES" ] || die "$1: diff vs main is [$f]"
  [ "$(git show "$1:transcripts/evidence/acts-c2a3-20261205T215900Z.csv" | sha256sum | cut -c1-64)" = "$A" ] || die "$1: the table's hash changed"
  git merge-base --is-ancestor origin/main "$1" || die "$1 does not contain main"
}
check HEAD
H=$(git rev-parse HEAD)
echo "local head $H checked: log == main's ($(git rev-parse --short=8 origin/main)); four files; table $A"

# The push (ADVISER 521, condition 2): never forced, no + refspec; the remote's answer recorded.
echo "push: git push origin HEAD:refs/heads/$B"
git push origin "HEAD:refs/heads/$B" 2>&1 | sed 's/^/  remote answer: /'
git fetch -q origin "+refs/heads/main:refs/remotes/origin/main" "+refs/heads/$B:refs/remotes/origin/$B"
[ "$(git rev-parse "origin/$B")" = "$H" ] || die "the remote head is $(git rev-parse "origin/$B"), not $H; no request filed"
check "origin/$B"
echo "remote head $H checked after the push, against main $(git rev-parse --short=8 origin/main)"

# The request.
cd "$RUN" || die "no opencode-runner checkout"
git fetch -q --depth 5 origin counsel-requests && git checkout -q -B counsel-requests FETCH_HEAD || die "counsel-requests unread"
STAMP=$(date -u +%Y%m%dT%H%M); ID="sign-$STAMP-sign-c2a-3-acts-20261205T215900Z"
printf '{"id":"%s","act":"sign","branch":"%s"}\n' "$ID" "$B" > "requests/$ID.json"
git add "requests/$ID.json" && git -c user.name=counsel -c user.email=counsel@jack.invalid commit -q -m "request: sign $B" -m "$TRAILERS"
[ "$(git ls-remote origin refs/heads/counsel-requests | cut -f1)" = "$(git rev-parse HEAD~1)" ] || die "counsel-requests moved; no request filed (the branch is pushed)"
git push -q origin HEAD:counsel-requests 2>&1 | grep -v '^remote'
echo "request $ID pushed at $(date -u +%H:%M:%SZ): $(git ls-remote origin refs/heads/counsel-requests | cut -f1) local $(git rev-parse HEAD)"
