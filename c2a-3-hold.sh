#!/bin/bash
# The sovereign's diary hold for C2a-3's opening (ADVISER.md entries 399–404; his yes of 3 December). It holds the
# court's `diary` workflow for one hour at a time, so that the opening paste finds its 45 quiet minutes, and lets it
# go again by itself. It enters nothing on jack and runs no verb. It acts on renavondata/opencode-runner only.
#   - It holds only in an hour not divisible by three (no stream is skipped), and only if, between :50 and :58 of the
#     hour before, the lane is quiet: no pull request on jack but #125, #316, #562, no session filed in the last day
#     still open, no re-proposal or session run in flight. So the paste can take its slot at about :11.
#   - It releases the diary at :55 of the held hour, or as soon as the opening push is on main's log, whichever is
#     first; and on any stop, Ctrl-C included.
#   - It stops after the opening, or after three holds without one.
# Leave the opening paste running in its own window; run this in another.
set -u
J=renavondata/jack; R=renavondata/opencode-runner; MAX=3
held=0; holds=0
release() { if [ "$held" = 1 ]; then gh workflow enable diary -R "$R" && echo "released: the diary is on again ($(date -u +%H:%MZ))" || echo "COULD NOT RE-ENABLE THE DIARY: run  gh workflow enable diary -R $R"; held=0; fi; }
trap 'release; exit' INT TERM
trap release EXIT
opened() { gh api -H 'Accept: application/vnd.github.raw' "repos/$J/contents/log.jsonl" 2> /dev/null | python3 -c '
import json, sys
es = [json.loads(l) for l in sys.stdin if l.strip()]
sys.exit(0 if es and any(e["type"] == "push" and e["proposer"] == "guy" and e["ts"] > "2026-11-30T00:00:00Z" for e in es) else 1)'; }
lane_clear() {
  [ "$(gh api "repos/$J/pulls?state=open&per_page=50" --jq '[.[].number]|sort|map(tostring)|join(",")' 2> /dev/null)" = "125,316,562" ] || return 1
  [ "$(gh api "repos/$R/issues?state=open&labels=run&per_page=50" --jq '[.[]|select(.pull_request|not)|select((.created_at|fromdate) > (now-86400))]|length' 2> /dev/null)" = 0 ] || return 1
  for s in queued in_progress; do
    [ "$(gh api "repos/$R/actions/runs?status=$s&per_page=50" --jq '[.workflow_runs[]|select(.name=="repropose" or .name=="opencode" or .name=="counsel-sign" or .name=="counsel")]|length' 2> /dev/null)" = 0 ] || return 1
  done
}
[ "$(gh api "repos/$R/actions/workflows/diary.yml" --jq .state)" = active ] || { echo "Stopped: the diary is not active now; nothing was done."; exit 1; }
while :; do
  if opened; then echo "Done: C2a-3's opening push is on main's log; the diary is on. Send counsel this line."; exit 0; fi
  [ "$holds" -ge "$MAX" ] && { echo "Stopped: $MAX holds without the opening; the diary is on. Send counsel this line."; exit 1; }
  m=$((10#$(date -u +%M))); h=$((10#$(date -u +%H))); nh=$(( (h + 1) % 24 ))
  if [ "$m" -ge 50 ] && [ "$m" -le 58 ] && [ $((nh % 3)) -ne 0 ]; then
    if lane_clear; then
      gh workflow disable diary -R "$R" || { echo "Stopped: could not disable the diary; nothing is held."; exit 1; }
      held=1; holds=$((holds + 1)); echo "held: the diary is off for hour $(printf %02d $nh) UTC (hold $holds of $MAX)"
      until opened || [ "$(date -u +%H)" = "$(printf %02d $nh)" -a "$((10#$(date -u +%M)))" -ge 55 ]; do sleep 60; done
      release
      continue
    fi
    echo "$(date -u +%H:%MZ): the lane is not quiet before hour $(printf %02d $nh); trying the next"
    sleep 600; continue
  fi
  echo "$(date -u +%H:%MZ): waiting for :50 before an hour not divisible by three. You may leave this."
  sleep 60
done
