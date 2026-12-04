#!/bin/bash
# The sovereign's diary hold for C2a-3's opening, third copy (ADVISER.md 418-430; his "Let's do whatever is necessary to
# get the paste in already!!", 4 December). It holds the court's `diary` workflow from now until the opening push is on
# main's log, then releases it at once, so that no stream inside the window is skipped; it releases in any case at
# 2026-12-06T21:00Z, and on any stop, Ctrl-C included. It enters nothing on jack and acts on opencode-runner only.
set -u
J=renavondata/jack; R=renavondata/opencode-runner; LAST=$(date -u -d 2026-12-06T21:00:00Z +%s)
held=0
release() { if [ "$held" = 1 ]; then gh workflow enable diary -R "$R" && echo "released: the diary is on again ($(date -u +%H:%MZ))" || echo "COULD NOT RE-ENABLE THE DIARY: run  gh workflow enable diary -R $R"; held=0; fi; }
trap 'release; exit' INT TERM
trap release EXIT
opened() { gh api -H 'Accept: application/vnd.github.raw' "repos/$J/contents/log.jsonl" 2> /dev/null | python3 -c '
import json, sys
es = [json.loads(l) for l in sys.stdin if l.strip()]
sys.exit(0 if es and any(e["type"] == "push" and e["proposer"] == "guy" and e["ts"] > "2026-11-30T00:00:00Z" for e in es) else 1)'; }
if opened; then echo "Done: the opening push is already on main's log; nothing held."; exit 0; fi
gh workflow disable diary -R "$R" || { echo "Stopped: could not disable the diary; nothing is held."; exit 1; }
held=1; echo "held: the diary is off until the opening push is on main's log ($(date -u +%H:%MZ))"
until opened; do
  [ "$(date -u +%s)" -ge "$LAST" ] && { echo "Stopped: 2026-12-06T21:00Z passed without the opening. Send counsel this line."; exit 1; }
  sleep 60
done
echo "Done: C2a-3's opening push is on main's log."
