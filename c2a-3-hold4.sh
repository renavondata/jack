#!/bin/bash
# The sovereign's diary hold for his grant of transcripts/C2a-3-TEST-FIX.md (ADVISER.md 461-463). His grant paste
# (c2a-3-grant.sh) waits for a quiet lane, and the lane has had none: each hour's resolution goes stale and is
# re-proposed into the next. This holds the court's `diary` workflow from now until his grant is on main's log, then
# releases it at once; it releases in any case three hours after it starts, and on any stop, Ctrl-C included.
# It enters nothing on jack, runs no verb, and acts on renavondata/opencode-runner only. Leave the grant paste running
# in its own window; run this in another.
set -u
J=renavondata/jack; R=renavondata/opencode-runner
T=a278579d00b938df21ff2c7c78db4d4aefdd644707c0cccd605a055ae2416ec1   # transcripts/C2a-3-TEST-FIX.md on main
LAST=$(( $(date -u +%s) + 3 * 3600 ))
held=0
release() { if [ "$held" = 1 ]; then gh workflow enable diary -R "$R" && echo "released: the diary is on again ($(date -u +%H:%MZ))" || echo "COULD NOT RE-ENABLE THE DIARY: run  gh workflow enable diary -R $R"; held=0; fi; }
trap 'release; exit' INT TERM
trap release EXIT
# 0: his grant for T is on main's log; 1: it is not; 2: the log could not be read
granted() { gh api -H 'Accept: application/vnd.github.raw' "repos/$J/contents/log.jsonl" 2> /dev/null | W="read transcripts/C2a-3-TEST-FIX.md at sha256 $T" python3 -c '
import json, os, sys
try:
    es = [json.loads(l) for l in sys.stdin if l.strip()]
    assert es and all("seq" in e and "type" in e for e in es)
    g = any(e["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "grant" and os.environ["W"] in str(e["body"].get("subject", "")) for e in es)
except Exception:
    sys.exit(2)
sys.exit(0 if g else 1)'; }
granted; case $? in
  0) echo "Done: his grant for this text is already on main's log; nothing held."; exit 0;;
  1) ;;
  *) echo "Stopped: main's log could not be read; nothing held."; exit 1;;
esac
[ "$(gh api "repos/$R/actions/workflows/diary.yml" --jq .state)" = active ] || { echo "Stopped: the diary is not active now; nothing was done."; exit 1; }
gh workflow disable diary -R "$R" || { echo "Stopped: could not disable the diary; nothing is held."; exit 1; }
held=1; echo "held: the diary is off until his grant is on main's log, or $(date -u -d @$LAST +%H:%MZ) at the latest ($(date -u +%H:%MZ))"
while :; do
  granted && { echo "Done: his grant is on main's log."; exit 0; }
  [ "$(date -u +%s)" -ge "$LAST" ] && { echo "Stopped: three hours passed without the grant. Send counsel this line."; exit 1; }
  sleep 60
done
