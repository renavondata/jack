#!/bin/bash
# The sovereign's diary hold for C2a-3's opening, second copy (ADVISER.md 399-408). The first copy never held: each
# hour's resolution went stale and was re-proposed into the next hour, so the lane was never quiet at :50.
# This copy holds the court's `diary` workflow for two hours, H and H+1, where H is 01, 04, 07, 10, 13, 16, 19 or 22 UTC
# (neither hour has a stream). Hour H lets the chain of re-proposals drain; in hour H+1 the opening paste takes its
# slot at about :11 and pushes about forty minutes later. It enters nothing on jack and runs no verb; it acts on
# renavondata/opencode-runner only.
#   - It disables the diary between :50 and :58 before hour H.
#   - It re-enables it at H+1:55, or as soon as the opening push is on main's log, whichever is first; and on any
#     stop, Ctrl-C included.
#   - It stops after the opening, or after two holds without one.
# Leave the opening paste running in its own window; run this in another.
set -u
J=renavondata/jack; R=renavondata/opencode-runner; MAX=2
held=0; holds=0
release() { if [ "$held" = 1 ]; then gh workflow enable diary -R "$R" && echo "released: the diary is on again ($(date -u +%H:%MZ))" || echo "COULD NOT RE-ENABLE THE DIARY: run  gh workflow enable diary -R $R"; held=0; fi; }
trap 'release; exit' INT TERM
trap release EXIT
opened() { gh api -H 'Accept: application/vnd.github.raw' "repos/$J/contents/log.jsonl" 2> /dev/null | python3 -c '
import json, sys
es = [json.loads(l) for l in sys.stdin if l.strip()]
sys.exit(0 if es and any(e["type"] == "push" and e["proposer"] == "guy" and e["ts"] > "2026-11-30T00:00:00Z" for e in es) else 1)'; }
[ "$(gh api "repos/$R/actions/workflows/diary.yml" --jq .state)" = active ] || { echo "Stopped: the diary is not active now; nothing was done."; exit 1; }
while :; do
  if opened; then echo "Done: C2a-3's opening push is on main's log; the diary is on. Send counsel this line."; exit 0; fi
  [ "$holds" -ge "$MAX" ] && { echo "Stopped: $MAX holds without the opening; the diary is on. Send counsel this line."; exit 1; }
  now=$(date -u +%s); m=$((10#$(date -u +%M))); nh=$(( (10#$(date -u +%H) + 1) % 24 ))
  if [ "$m" -ge 50 ] && [ "$m" -le 58 ] && [ $((nh % 3)) -eq 1 ]; then
    until_s=$(( now - now % 3600 + 3600 + 3600 + 55 * 60 ))
    gh workflow disable diary -R "$R" || { echo "Stopped: could not disable the diary; nothing is held."; exit 1; }
    held=1; holds=$((holds + 1))
    echo "held: the diary is off for hours $(printf %02d $nh) and $(printf %02d $(( (nh + 1) % 24 ))) UTC, until $(date -u -d @$until_s +%H:%MZ) (hold $holds of $MAX)"
    until opened || [ "$(date -u +%s)" -ge "$until_s" ]; do sleep 120; done
    release
    continue
  fi
  echo "$(date -u +%H:%MZ): waiting for :50 before 01, 04, 07, 10, 13, 16, 19 or 22 UTC. You may leave this."
  sleep 300
done
