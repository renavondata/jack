#!/bin/bash
# The sovereign's diary hold for his grant of transcripts/C2a-3-TEST-FIX.md (ADVISER.md 461-463). His grant paste
# (c2a-3-grant.sh) waits for a quiet lane, and the lane has had none: each hour's resolution goes stale and is
# re-proposed into the next. This holds the court's `diary` workflow from now until his grant is on main's log, then
# releases it at once. It releases in any case at END, on any stop (Ctrl-C included), and when his grant paste is no
# longer running here. END is 19:05Z on 4 December: the six writs due at 21:00Z are not yet resolved in any proposal,
# and the 19:10Z session must be free to resolve them (adviser 463). It will not start with under 100 minutes to END,
# which is about what the lane needs to drain; a later hold is another copy, with its own END.
# It enters nothing on jack, runs no verb, and acts on renavondata/opencode-runner only. Leave the grant paste running
# in its own window; run this in another.
set -u
J=renavondata/jack; R=renavondata/opencode-runner
T=a278579d00b938df21ff2c7c78db4d4aefdd644707c0cccd605a055ae2416ec1   # transcripts/C2a-3-TEST-FIX.md on main
END=$(date -u -d 2026-12-04T19:05:00Z +%s)
LAST=$(( $(date -u +%s) + 3 * 3600 )); [ "$LAST" -le "$END" ] || LAST=$END
alive() { pgrep -f '/\.cache/jack-grant\.sh' > /dev/null; }   # his grant paste, by the name its own guard looks for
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
command -v pgrep > /dev/null || { echo "Stopped: pgrep is not here, so this cannot tell whether the grant paste is running; nothing held."; exit 1; }
alive || { echo "Stopped: the grant paste (~/.cache/jack-grant.sh) is not running here, so a hold would gain nothing; nothing held. Send counsel this line."; exit 1; }
[ $(( LAST - $(date -u +%s) )) -ge 6000 ] || { echo "Stopped: under 100 minutes are left before 19:05Z, when this copy must release; nothing held. Send counsel this line."; exit 1; }
[ "$(gh api "repos/$R/actions/workflows/diary.yml" --jq .state)" = active ] || { echo "Stopped: the diary is not active now; nothing was done."; exit 1; }
gh workflow disable diary -R "$R" || { echo "Stopped: could not disable the diary; nothing is held."; exit 1; }
held=1; echo "held: the diary is off until his grant is on main's log, or $(date -u -d @$LAST +%H:%MZ) at the latest ($(date -u +%H:%MZ))"
while :; do
  granted && { echo "Done: his grant is on main's log."; exit 0; }
  [ "$(date -u +%s)" -ge "$LAST" ] && { echo "Stopped: $(date -u -d @$LAST +%H:%MZ) came without the grant. Send counsel this line, and what the grant paste shows."; exit 1; }
  if ! alive; then
    sleep 30; granted && { echo "Done: his grant is on main's log."; exit 0; }
    echo "Stopped: the grant paste is no longer running and no grant is on main's log. Send counsel this line, and what the grant paste printed."; exit 1
  fi
  sleep 60
done
