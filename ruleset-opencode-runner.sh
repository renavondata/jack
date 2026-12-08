#!/bin/bash
# A push ruleset on renavondata/opencode-runner that refuses every push changing a file under .github/ (a file inside a
# dot-named directory below .github/ may escape the patterns; Actions reads no such file): the courier's workflows and
# the scripts they fetch from main. It closes, against a push, the pushed-workflow route of ADVISER.md
# 761-762. Today a workflow file pushed to counsel-requests, or to any other branch, runs from that branch on steel's
# runners, because for a push GitHub takes the workflow from the pushed commit.
# Its limits:
# - A push ruleset applies to every push to the repository and to its fork network; it cannot be aimed at one branch.
#   GitHub serves push rulesets for private repositories on the Team plan.
# - It has no bypass, so it binds his own pushes too, and counsel's runner branches that change .github/. An install
#   there (L1c-1's to main and counsel-requests among them) first pauses it and then sets it active again, and
#   checks after that counsel-requests' workflows are as intended. The two lines:
#     gh api -X PUT repos/renavondata/opencode-runner/rulesets/ID -f enforcement=disabled
#     gh api -X PUT repos/renavondata/opencode-runner/rulesets/ID -f enforcement=active
# - Anyone with admin rights on the repository can change, pause or delete it by an API call. That includes counsel, which uses
#   his login. It closes the route against a push, not against such a call; the call is outside counsel's grant and is
#   recorded in the organisation's audit log.
# - Untested here: whether commits made through GitHub's API or web editor, and pull-request merges, are bound too.
# - Not a push, so not closed by it: dispatching a workflow by hand at a branch runs that branch's version of it (today
#   counsel-requests holds older diary, herald, repropose and run workflows than main); pointing a branch at a commit
#   already in the repository brings no new commit to check.
# What it does, in order:
#  1. It makes the ruleset. If the repository already has a ruleset of this name, it uses that one instead. If it has
#     another push ruleset of its own, it stops.
#  2. It shows that the ruleset took: a push target, active, no bypass actor, the one rule with its five paths and no
#     exceptions.
#  3. It lists where counsel-requests' workflows differ from main's: the route is shut on the versions there now. It also
#     reports how many runners the organisation has, if his token may read it; steel's are meant to be the repository's
#     alone (transcripts/runner/host.md section 1).
#  4. It makes three test pushes from a scratch clone, each a new branch ruleset-test-<time>-<n>. They add a plain file
#     at .github/ruleset-test, a workflow at .github/workflows/ruleset-test.yml, and a dot-named workflow at
#     .github/workflows/.ruleset-test.yml. The workflows run only when dispatched by hand, so they never run on their
#     own. On the runner's main (checked 8 Dec, 18:20Z) only counsel.yml and counsel-sign.yml run on a push, and only on
#     a push to counsel-requests; the rest run on a schedule, an issue's label or by hand. So a test push that got
#     through would start no run. Each push must be refused, and GitHub's record must show this ruleset refused it;
#     otherwise it stops. If a push is not refused, it deletes that branch at once and stops. The scratch clone is
#     removed however it ends.
# Run again, it picks up its own ruleset and tests again. Saved as ~/.cache/jack-ruleset.sh.
{ # bash reads to the closing brace before it runs anything
set -u
RR=renavondata/opencode-runner
NAME="no push changes a file under .github (ADVISER.md 762)"
PATHS='[".github", ".github/*", ".github/.*", ".github/**/*", ".github/**/.*"]'
WANT="push | active | 0 | file_path_restriction .github,.github/*,.github/.*,.github/**/*,.github/**/.* | 0"
die() { echo "Stopped: $*"; echo "Send counsel everything printed above."; exit 1; }
[ "$(gh api user --jq .login)" = gfrmin ] || die "gh is not signed in as gfrmin; nothing done"

# 1. The ruleset.
mine=$(gh api "repos/$RR/rulesets?per_page=100&targets=branch,tag,push" --jq "[.[] | select(.source_type == \"Repository\" and .name == \"$NAME\") | .id] | first // \"\"") \
  || die "the repository's rulesets could not be read; nothing done: $mine"
if [ -n "$mine" ]; then
  ID=$mine; echo "1. ruleset $ID, made earlier, is used"
else
  n=$(gh api "repos/$RR/rulesets?per_page=100&targets=branch,tag,push" --jq '[.[] | select(.target == "push" and .source_type == "Repository")] | length') \
    || die "the repository's rulesets could not be read; nothing done: $n"
  [ "$n" = 0 ] || die "opencode-runner already has another push ruleset of its own; nothing done"
  ID=$(printf '{"name": "%s", "target": "push", "enforcement": "active", "bypass_actors": [], "rules": [{"type": "file_path_restriction", "parameters": {"restricted_file_paths": %s}}]}' "$NAME" "$PATHS" \
    | gh api -X POST "repos/$RR/rulesets" --input - --jq .id) || die "GitHub refused the ruleset; nothing made: $ID"
  echo "1. made: ruleset $ID"
fi

# 2. It took.
got=$(gh api "repos/$RR/rulesets/$ID" --jq '[.target, .enforcement, (.bypass_actors // [] | length | tostring),
  (.rules | map(.type + " " + ((.parameters.restricted_file_paths // []) | join(","))) | join("; ")),
  ([.rules[] | .parameters // {} | del(.restricted_file_paths) | to_entries[] | select(.value != null and .value != [] and .value != "")] | length | tostring)] | join(" | ")') \
  || die "ruleset $ID could not be read back: $got"
[ "$got" = "$WANT" ] || die "ruleset $ID reads back as: $got"
echo "2. it reads back as: $got (bypass for you: $(gh api "repos/$RR/rulesets/$ID" --jq '.current_user_can_bypass // "not given"' 2> /dev/null))"

# 3. What it shuts.
wl() { gh api "repos/$RR/contents/.github/workflows?ref=$1" --jq '.[] | .name + " " + .sha[0:8]' 2> /dev/null | sort; }
a=$(wl main); b=$(wl counsel-requests)
if [ -z "$a" ] || [ -z "$b" ]; then echo "3. the workflows of main or counsel-requests could not be read"
elif [ "$a" = "$b" ]; then echo "3. counsel-requests' workflows are main's"
else echo "3. counsel-requests' workflows that differ from main's (name, blob):"; diff <(echo "$a") <(echo "$b") | grep '^[<>]' | sed 's/^</   main:/; s/^>/   counsel-requests:/'; fi
r=$(gh api orgs/renavondata/actions/runners --jq .total_count 2> /dev/null) || r="could not be read; see https://github.com/organizations/renavondata/settings/actions/runners"
echo "3. the organisation's own runners: $r (0 expected)"

# 4. The test pushes, each of which must be refused.
d=$(mktemp -d) || die "no scratch directory for the test pushes; the ruleset stands, untested"
trap 'cd / && rm -rf "$d"' EXIT
gh repo clone "$RR" "$d/r" -- -q --depth 1 || die "the scratch clone failed; the ruleset stands, untested"
cd "$d/r" || die "the scratch clone is missing; the ruleset stands, untested"
git config core.hooksPath /dev/null
BASE=$(git rev-parse HEAD) || die "the scratch clone has no commit; the ruleset stands, untested"
STAMP=$(date -u +%Y%m%dT%H%M%S); k=0; UNSEEN=""
WF='name: ruleset-test\non: workflow_dispatch\njobs:\n  none:\n    runs-on: ubuntu-latest\n    steps:\n      - run: "true"\n'
for spec in ".github/ruleset-test|plain" ".github/workflows/ruleset-test.yml|wf" ".github/workflows/.ruleset-test.yml|wf"; do
  P=${spec%|*}; k=$((k+1)); BR=ruleset-test-$STAMP-$k
  git switch -q --detach "$BASE" || die "the scratch clone could not return to $BASE"
  git switch -q -c "$BR" || die "test branch $BR could not be made"
  mkdir -p "$(dirname "$P")"
  if [ "${spec#*|}" = wf ]; then printf "$WF" > "$P"; else echo "ruleset test" > "$P"; fi
  git add "$P"
  git -c user.name="ruleset test" -c user.email=ruleset-test@invalid -c commit.gpgsign=false commit -q --no-verify \
    -m "ruleset test: this push must be refused" || die "the test commit for $P could not be made"
  if out=$(git -c push.gpgSign=false push --no-verify origin "HEAD:refs/heads/$BR" 2>&1); then
    printf '%s\n' "$out"
    git push -q --no-verify origin --delete "$BR" && echo "4. $BR deleted" || echo "4. $BR NOT deleted: delete it with: gh api -X DELETE repos/$RR/git/refs/heads/$BR"
    die "ruleset $ID did not refuse the push of $P"
  fi
  printf '%s\n' "$out" | grep -q -e GH013 -e 'rule violation' || { printf '%s\n' "$out"; die "the push of $P failed, but not by a ruleset; ruleset $ID stands, not fully tested"; }
  seen=no
  for t in 1 2 3 4 5 6; do
    for s in $(gh api "repos/$RR/rulesets/rule-suites?ref=refs/heads/$BR&rule_suite_result=fail" --jq '.[].id' 2> /dev/null | grep -E '^[0-9]+$'); do
      [ "$(gh api "repos/$RR/rulesets/rule-suites/$s" --jq "[.rule_evaluations[] | select(.rule_source.id == $ID and .result == \"fail\")] | length" 2> /dev/null)" -ge 1 ] 2> /dev/null && seen=yes
    done
    [ "$seen" = yes ] || [ "$t" = 6 ] && break; sleep 10
  done
  if [ "$seen" = yes ]; then echo "4. the push of $P was refused, by ruleset $ID"
  else echo "4. the push of $P was refused (GH013), but GitHub's record naming ruleset $ID was not found"; UNSEEN="$UNSEEN $P"; fi
done
[ -z "$UNSEEN" ] || die "the pushes of$UNSEEN were refused by a ruleset, but GitHub's record does not show it was $ID"
echo "Done: ruleset $ID refuses pushes changing files under .github/ on opencode-runner, all three traced to it. Send counsel this line."
exit 0
}
