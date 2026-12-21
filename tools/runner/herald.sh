set -uo pipefail
KEY="$HOME/.ssh/jack-herald"
[ -f "$KEY" ] || { echo "herald key $KEY absent; nothing merged"; exit 0; }
# Identity (runner #225): when the jack-court App's files exist, every gh call in this job (the session's,
# the verbs', the herald's) acts as the App, never as the owner. Otherwise as today, and the line says so.
if [ -r "$HOME/.config/jack/app-id" ] && [ -r "$HOME/.config/jack/app.pem" ]; then
  export GH_REAL="$(command -v gh)"; mkdir -p "$RUNNER_TEMP/bin"; cp "$GH_AS_APP" "$RUNNER_TEMP/bin/gh"; chmod +x "$RUNNER_TEMP/bin/gh"
  export PATH="$RUNNER_TEMP/bin:$PATH"; unset GH_TOKEN; echo "identity: jack-court App ($(gh api /installation/repositories --jq '[.repositories[].name] | join(",")'))"
else echo "identity: owner login (no App files in ~/.config/jack)"; fi
# the same sweep as run.yml: the merge verb's worktree lives in /tmp and was refused when /tmp ran out of inodes
find /tmp -maxdepth 1 -user "$(id -un)" \( -name 'tmp*' -o -name 'jack*' -o -name 'entry space*' -o -name 'repo-*' -o -name 'sim-*' -o -name 'pins-*' -o -name 'diff-keys-*' -o -name 'promotion-replay-*' -o -name '.promotion-replay-*' \) -mmin +60 -exec rm -rf {} + 2>/dev/null || true
cd "$HOME/git/jack" && git worktree prune && git checkout -q main && for i in 1 2 3 4 5; do git fetch -q origin && git pull -q --ff-only && break; sleep 3; done   # retried: a session on a second runner may hold a ref lock for a second
repropose() {  # close PR $1 as stale with the declaration BRIEF-C1b Amendment 2 reads, and file its re-proposal
  N=$1; WHY=$2
  PARTY=$(gh pr view "$N" -R renavondata/jack --json body -q .body | sed -n 's/^Proposer: \([a-z]*\) .*/\1/p' | head -1)
  BRANCH=$(gh pr view "$N" -R renavondata/jack --json headRefName -q .headRefName)
  TITLE=$(gh pr view "$N" -R renavondata/jack --json title -q .title)
  case "$PARTY" in builder|reviewer)
      gh pr comment "$N" -R renavondata/jack -b "$(printf 'Closed as stale: %s. Re-proposed mechanically for %s from %s (repropose.yml, on the first free -r branch; a model session only if that refuses).\n\nProposer: herald herald-2' "$WHY" "$PARTY" "$BRANCH")"
      gh pr close "$N" -R renavondata/jack
      gh workflow run repropose.yml -R "$GITHUB_REPOSITORY" -f n="$N" -f branch="$BRANCH" -f party="$PARTY" -f title="$TITLE"
      echo "#$N: stale ($WHY); closed and mechanical re-proposal dispatched for $PARTY";;
    *) echo "#$N: stale ($WHY); party '$PARTY' is not re-proposed from steel";;
  esac
}
lane_held() {
  local other head draft failed pulls
  pulls=$(gh api 'repos/renavondata/jack/pulls?state=open&per_page=100' --paginate --jq '.[] | select(.head.repo.full_name == "renavondata/jack") | [.number, .head.sha, .draft] | @tsv') || exit 1
  while read -r other head draft; do
    [ "$other" = "$N" ] && continue
    [ "$draft" = true ] && continue
    git fetch -q origin "$head" 2>/dev/null || true
    if python3 - "$head" <<'PY'
import datetime, json, pathlib, subprocess, sys
base = pathlib.Path('log.jsonl').read_bytes()
head = subprocess.run(['git', 'show', sys.argv[1] + ':log.jsonl'], capture_output=True).stdout
try:
    entry = json.loads(head.splitlines()[-1])
    age = (datetime.datetime.now(datetime.timezone.utc) - datetime.datetime.fromisoformat(entry['ts'].replace('Z', '+00:00'))).total_seconds()
    holds = len(head) > len(base) and head.startswith(base) and entry['type'] == 'merge' and age <= 7200
except (ValueError, KeyError, IndexError, TypeError):
    holds = False
sys.exit(0 if holds else 1)
PY
    then
      failed=$(gh api "repos/renavondata/jack/actions/runs?head_sha=$head&per_page=100" --paginate | jq -s '[.[].workflow_runs[] | select(.name=="judge" or .name=="tests") | .conclusion] | any(.=="failure" or .=="cancelled" or .=="timed_out" or .=="startup_failure")') || exit 1
      if [ "$failed" = false ]; then
        echo "#$N: lane held by #$other on $head; waiting"
        return 0
      fi
    fi
  done <<< "$pulls"
  return 1
}
order() {
  python3 - "$@" <<'PY'
import datetime, json, os, pathlib, re, subprocess, sys
from kernel.check import EMPTY, check_entry, declare
from kernel.log import Refuse, line_hash
from kernel.sig import parse_sshsig

def git(*args):
    return subprocess.check_output(['git', *args], stderr=subprocess.DEVNULL)

def instant(text):
    return datetime.datetime.fromisoformat(text.replace('Z', '+00:00')).timestamp()

def pages(endpoint):
    raw = subprocess.check_output(['gh', 'api', endpoint, '--paginate']).decode()
    decoder = json.JSONDecoder()
    while raw.strip():
        page, end = decoder.raw_decode(raw.lstrip())
        yield from page
        raw = raw.lstrip()[end:]

def head_log(sha, number):
    if subprocess.run(['git', 'cat-file', '-e', sha + ':log.jsonl'], stderr=subprocess.DEVNULL).returncode:
        git('fetch', '-q', 'origin', 'refs/pull/' + str(number) + '/head')
    return git('show', sha + ':log.jsonl')

def deadline(sha, filed):
    # A head gets its own hour. Staleness starts at the first main commit
    # that broke its prefix, not when this periodic herald happens to notice.
    head = git('show', sha + ':log.jsonl')
    # PR filing is GitHub's clock; entry/commit dates are author-controlled.
    # Remember when each head was first seen so a future date cannot keep
    # moving its deadline forward on every run.
    now = datetime.datetime.now(datetime.timezone.utc).timestamp()
    def first_seen(tag):
        observed = pathlib.Path(git('rev-parse', '--git-path', 'herald-seen-' + tag).decode().strip())
        if not observed.exists():
            observed.write_text(str(now))
        return float(observed.read_text())
    start = max(instant(filed), min(first_seen(sha), max(
        instant(json.loads(head.splitlines()[-1])['ts']), int(git('show', '-s', '--format=%ct', sha)))))
    if not head.startswith(pathlib.Path('log.jsonl').read_bytes()):
        common = git('merge-base', 'main', sha).decode().strip()
        commits = git('rev-list', '--first-parent', '--reverse', common + '..main', '--', 'log.jsonl').decode().splitlines()
        lo, hi = 0, len(commits)
        while lo < hi:
            mid = (lo + hi) // 2
            if head.startswith(git('show', commits[mid] + ':log.jsonl')):
                lo = mid + 1
            else:
                hi = mid
        if lo < len(commits):
            start = max(start, min(first_seen(sha + '-' + commits[lo]), int(git('show', '-s', '--format=%ct', commits[lo]))))
    return int(start + 3600)

if len(sys.argv) > 1:
    print(deadline(*sys.argv[1:]))
    sys.exit()

now = datetime.datetime.now(datetime.timezone.utc).timestamp()
base_lines = pathlib.Path('log.jsonl').read_bytes().splitlines()
base = [json.loads(line) for line in base_lines]
landed_proposals = {e['sig'] for e in base if e['type'] == 'proposal'}
resolved = {e['body']['forecast'] for e in base if e['type'] == 'resolution'}
# Closed PRs give the age, including the first filing years ago. Cache only
# immutable signed-head facts in git's private metadata, never in the tree.
cache = pathlib.Path(git('rev-parse', '--git-path', 'herald-order-v3').decode().strip())
cache.mkdir(exist_ok=True)

def facts(sha, number):
    if not re.fullmatch('[0-9a-f]{40}', sha):
        raise ValueError('invalid head SHA')
    path = cache / ('facts-v2-' + sha)
    if path.exists():
        return json.loads(path.read_text())
    lines = head_log(sha, number).splitlines()
    entries = [json.loads(line) for line in lines]
    if entries[-1]['type'] not in ('proposal', 'merge'):
        return None
    # A PR must introduce its own signed terminal entry, not inherit main's.
    # A merge head is the herald's append on the proposal head.
    parent = git('rev-parse', sha + '^').decode().strip()
    before = git('show', parent + ':log.jsonl').splitlines()
    if len(lines) <= len(before) or lines[:len(before)] != before:
        return None
    if entries[-1]['type'] == 'merge':
        if entries[-1]['body']['commit'] != parent:
            return None
        older = git('show', parent + '^:log.jsonl').splitlines()
        if len(before) <= len(older) or before[:len(older)] != older or json.loads(before[-1])['type'] != 'proposal':
            return None
        proposal = entries[-2]
    else:
        proposal = entries[-1]
    git('merge-base', 'main', sha)
    git('merge-base', '--is-ancestor', proposal['body']['commit'], sha)
    # Trust only the common bytes of main. Check every divergent entry with
    # the kernel, including key changes, forecasts and resolutions, in order.
    common = 0
    while common < min(len(lines), len(base_lines)) and lines[common] == base_lines[common]:
        common += 1
    if not common:
        return None
    keys, owners = {}, {}
    for e in base[:common]:
        for d in e['body']['keys'] if e['type'] == 'genesis' else [e['body']] if e['type'] == 'key' else []:
            keys, owners = declare(keys, owners, d)
    prefix = base[:common]
    state = EMPTY._replace(head=line_hash(lines[common - 1].decode()), keys=keys, owners=owners,
        forecasts={e['seq']: e['proposer'] for e in prefix if e['type'] == 'forecast'},
        resolved=frozenset(e['body']['forecast'] for e in prefix if e['type'] == 'resolution'), ts=prefix[-1]['ts'])
    for i in range(common, len(lines)):
        state = check_entry(state, i, lines[i].decode())
    # Even an already-merged historical head must have introduced its entry.
    # Its identity was authenticated when it entered main's trusted prefix.
    blob, _ = parse_sshsig(proposal['sig'])
    # The displayed PR title/body never supplies a signer's identity or title.
    identity = [blob.hex(), proposal['proposer'], proposal['body']['title'].split(':', 1)[0]]
    fs = {e['seq']: e for e in entries if e['type'] == 'forecast'}
    resolutions = [(e['body']['forecast'], instant(fs[e['body']['forecast']]['body']['resolves_by']), instant(e['ts'])) for e in entries
                   if e['type'] == 'resolution']
    result = [identity, resolutions, proposal['sig']]
    scratch = path.with_suffix('.' + str(os.getpid()))
    scratch.write_text(json.dumps(result))
    scratch.replace(path)
    return result

records = []
comments = {}
def stale(pr):
    # Authentication is permanent history, independent of the head's wait.
    if pr['state'] != 'closed' or pr['merged_at'] or pr['draft']:
        return False
    if pr['number'] not in comments:
        path = cache / ('stale-' + str(pr['number']))
        stamp = [pr['head']['sha'], pr['closed_at']]
        if path.exists() and json.loads(path.read_text()) == stamp:
            comments[pr['number']] = True
        else:
            comments[pr['number']] = any(c['body'].startswith('Closed as stale:') and
                (c.get('user', {}).get('login'), c.get('user', {}).get('type')) in
                {('renavondata-jack-court[bot]', 'Bot'), ('gfrmin', 'User')} for c in
                pages('repos/renavondata/jack/issues/' + str(pr['number']) + '/comments?per_page=100'))
            if comments[pr['number']]:
                path.write_text(json.dumps(stamp))
    return comments[pr['number']]

pulls = [pr for pr in pages('repos/renavondata/jack/pulls?state=all&base=main&per_page=100')
         if (pr['head'].get('repo') or {}).get('full_name') == 'renavondata/jack']
filed = {}
for pr in pulls:
    sha = pr['head']['sha']
    if not re.fullmatch('[0-9a-f]{40}', sha):
        continue
    # Filing another PR with this exact head does not buy it another hour.
    # Retain the earliest filing even if the original PR later changes head.
    path = cache / ('filed-' + sha)
    filed[sha] = min(pr['created_at'], filed.get(sha, pr['created_at']),
                     path.read_text() if path.exists() else pr['created_at'])
    path.write_text(filed[sha])
for pr in pulls:
    try:
        fact = facts(pr['head']['sha'], pr['number'])
        if fact is None:
            continue
        identity, resolutions, proposal_signature = fact
        if not pr['merged_at'] and proposal_signature in landed_proposals:
            continue
        current = head_log(pr['head']['sha'], pr['number']).startswith(pathlib.Path('log.jsonl').read_bytes())
        due = min((t for forecast, t, r in resolutions if forecast not in resolved
                   and (r if current else now) <= t <= now + 3600), default=float('inf'))
        records.append((tuple(identity), pr, due))
    except (Refuse, ValueError, KeyError, IndexError, TypeError, AttributeError, subprocess.CalledProcessError) as error:
        print('Skipping invalid/unavailable PR #' + str(pr.get('number')) + ': ' + type(error).__name__, file=sys.stderr)

queue = []
for identity in {r[0] for r in records}:
    group = [(pr, due) for key, pr, due in records if key == identity]
    merged = max((pr['merged_at'] for pr, _ in group if pr['merged_at']), default='')
    # A concurrent filing survives a sibling's merge, including its closed
    # stale predecessor after the wait expires or a replacement is filed.
    def replaced(pr):
        return any(p['created_at'] >= pr['closed_at'] for p, _ in group if p['number'] != pr['number'])
    def pending_replacement(pr):
        return (pr['state'] == 'closed' and not pr['merged_at'] and
                pr['closed_at'] > merged and not replaced(pr) and
                instant(pr['closed_at']) + 3600 > now and
                deadline(pr['head']['sha'], filed[pr['head']['sha']]) > now and stale(pr))
    survivors = [pr['created_at'] for pr, _ in group if pr['state'] == 'open' or pending_replacement(pr)]
    boundary = min(survivors, default=merged)
    cycle = [(pr, due) for pr, due in group if pr['created_at'] > merged or
              (not pr['merged_at'] and (pr['created_at'] >= boundary or
                (pr['closed_at'] and pr['closed_at'] > merged and stale(pr))))]
    if not cycle:
        continue
    age = min(pr['created_at'] for pr, _ in cycle)
    active = [(pr, due) for pr, due in cycle if pr['state'] == 'open' and not pr['draft']]
    for pr, due in cycle:
        if not pr['draft'] and pending_replacement(pr):
            # A later filing replaces a closed predecessor. An older live
            # sibling (or another closure) is not that replacement.
            active.append((pr, due))
    for pr, due in active:
        queue.append((due, age, pr['number'], filed[pr['head']['sha']], pr['state']))
for _, _, n, filed, state in sorted(queue):
    print(n, filed, state)
PY
}
head_checks() {
  gh api "repos/renavondata/jack/actions/runs?head_sha=$H&per_page=100" --paginate |
    jq -sr '[.[].workflow_runs[] | select(.name=="judge" or .name=="tests")] | group_by(.name) | map(max_by([.run_number // .id // 0, .run_attempt // 0])) | map(if .status == "action_required" then "action_required" elif .status == "completed" or .status == null then .conclusion // "pending" else "pending" end) | sort | join(",")'
}
waiting() {
  local until
  until=$(order "$H" "$FILED") || exit 1
  if [ "$(date +%s)" -lt "$until" ]; then
    echo "#$N: waiting in order on $H until $until"
    return 0
  fi
  echo "#$N: head's 60 minutes passed; going on in order"
  return 1
}
wait_if_open() {
  if [ "$(gh pr view "$N" -R renavondata/jack --json state -q .state)" = OPEN ]; then
    H=$(gh pr view "$N" -R renavondata/jack --json headRefOid -q .headRefOid)
    git fetch -q origin "refs/pull/$N/head" || exit 1
    checks=$(head_checks) || exit 1
    # Green checks authorize an attempt, not an overtake after a refusal.
    case ",$checks," in *,failure,*|*,cancelled,*|*,timed_out,*|*,startup_failure,*|*,action_required,*) ;;
      *) if waiting; then return 0; fi;;
    esac
  fi
  return 1
}
queue=$(order) || exit 1
while read -r N FILED STATE; do
  [ -n "$N" ] || continue
  # the list above was read once, and a merge below can wait half an hour: a pull request closed meanwhile is
  # left alone (23 Nov: #1356, closed by the sovereign at 06:24Z, was re-proposed from the list of 06:14Z)
  live=$(gh pr view "$N" -R renavondata/jack --json state -q .state)
  if [ "$live" = OPEN ]; then
    STATE=open
  elif [ "$live" != CLOSED ] || [ "$STATE" != closed ]; then
    echo "#$N: no longer open; skip"; continue
  fi
  H=$(gh pr view "$N" -R renavondata/jack --json headRefOid -q .headRefOid)
  git fetch -q origin "refs/pull/$N/head" 2>/dev/null || true
  last=$(git show "$H:log.jsonl" 2>/dev/null | tail -1 | python3 -c 'import json,sys; print(json.load(sys.stdin)["type"])' 2>/dev/null || echo none)
  [ "$(gh pr view "$N" -R renavondata/jack --json isDraft -q .isDraft)" = true ] && { echo "#$N: draft; skip"; continue; }
  if [ "$STATE" = closed ]; then
    # Closed as stale, but its replacement has not been filed yet.
    if waiting; then break; fi
    continue
  fi
  if [ "$last" = merge ]; then
    # The merge verb signed and pushed the merge entry, then gave up before GitHub merged (13:27Z on 3 Nov:
    # `gh pr checks --watch` returned non-zero one minute into the run; #229 and #231 then sat green for
    # hours because this loop skipped any head whose last entry is a merge). The entry is already signed
    # by herald-2 on the head; what is left is GitHub's merge of exactly that head, or a re-proposal if
    # main has moved under it.
    if ! cmp -s <(git show "$H:log.jsonl" | head -c "$(stat -c %s log.jsonl)") log.jsonl; then
      repropose "$N" "main gained entries before its merge entry landed (its log is no longer a prefix)"
      if waiting; then break; fi
      continue
    fi
    checks=$(head_checks) || exit 1
    if [ "$checks" = "success,success" ]; then
      echo "#$N: merge entry on $H admitted; completing the merge"
      gh pr merge "$N" -R renavondata/jack --merge --match-head-commit "$H" || true
      git checkout -q main && git pull -q --ff-only
      if wait_if_open; then break; fi
    else
      # no re-run: it would act on jack under the owner's login, typed a repair (BRIEF-C2a Amendment 4)
      echo "#$N: merge entry on $H; checks ${checks:-none}; waiting"
      case ",$checks," in *,failure,*|*,cancelled,*|*,timed_out,*|*,startup_failure,*|*,action_required,*) ;;
        *) if waiting; then break; fi;;
      esac
    fi
    continue
  fi
  [ "$last" = proposal ] || { echo "#$N: last entry is $last; skip"; continue; }
  # Stale is decided here, from the bytes, the moment main has moved — not after a red judge
  # (prefix_broken) or a refused merge: main's log must be a byte-prefix of the proposal's.
  if ! cmp -s <(git show "$H:log.jsonl" | head -c "$(stat -c %s log.jsonl)") log.jsonl; then
    repropose "$N" "main gained entries before this merged (its log is no longer a prefix of the proposal's)"
    if waiting; then break; fi
    continue
  fi
  checks=$(head_checks) || exit 1
  if [ "$checks" != "success,success" ]; then
    # No re-run (BRIEF-C2a Amendment 4): a run re-started here acts on jack under the owner's login and is
    # typed a repair. A red first attempt waits for main to move; the proposal then goes stale and is re-proposed.
    echo "#$N: checks on $H: ${checks:-none}"
    case ",$checks," in *,failure,*|*,cancelled,*|*,timed_out,*|*,startup_failure,*|*,action_required,*) ;;
      *) if waiting; then break; fi;;
    esac
    continue
  fi
  if lane_held; then continue; fi
  echo "#$N: head $H admitted; merging as herald-2"
  if ! JACK_KEY="$KEY" python3 tools/jack merge "$N" 2>&1 | tee "$RUNNER_TEMP/merge-$N.txt"; then :; fi
  if grep -q "CONFLICTING" "$RUNNER_TEMP/merge-$N.txt"; then
    repropose "$N" "the merge verb refused it (CONFLICTING)"
    if waiting; then break; fi
  fi
  git checkout -q main && git pull -q --ff-only
  # The merge verb may have pushed a new, still-running merge head before
  # returning. It too has to settle before the next proposal is merged.
  if wait_if_open; then break; fi
done <<< "$queue"
