#!/bin/bash
# Amendment A7 and his standing grant runner, in one paste (transcripts/PROPOSAL-grant-runner-20261221.md §8).
# He runs it once, with his answer on row 33's procedure as its one argument:
#   bash ~/.cache/jack-amend-a7.sh does-not-apply     (or: applies, and it stops after his grant of the text)
# Each step checks main first and is skipped if done, so the paste can be run again if it stops midway.
#   1. His grant of transcripts/AMEND-A7.md, when main holds it at TA, the proposal at TP, and an accepting outside read.
#   2. Counsel's forecast A7F on main (48 hours at most).
#   3. decision transmute A7.   4. amend A7 (the verb appends the text to CHARTER.md).
#   5. The runner, fetched at a pinned commit and hash, installed as a user unit, started only once A7 is in force.
{ # bash reads to the closing brace before it runs anything
set -u
R=renavondata/jack
A=transcripts/AMEND-A7.md
TA=99a8c3cf7772faf125aa2360255bf2c9439d6a7601a4a2e052de5fec8ba29b64
P=transcripts/PROPOSAL-grant-runner-20261221.md
TP=daeda4155c237c8d1ae71ee3815a407c57efefaa1f1cae7d10ba29773b5cd1ec
LAYER=AMEND-A7
F=$A
RREF=c6bc4dba6b8c0f30f3c06fe25740bf28058a4b26
RSHA=6eb769ab5081a91277d7d6cfd7bd8b81dc204752583dcd8ba702468b67fbc063
X=~/.cache/jack-amend-a7
die() { echo "Stopped: $*"; echo "Send counsel everything printed above before pasting anything again."; exit 1; }
case "${1:-}" in
  does-not-apply) ROW33="Row 33's procedure does not apply to it: I depart from it for this one amendment, as its clause 4 states.";;
  applies) ROW33="Row 33's procedure applies to it.";;
  *) die "give one argument, your answer on row 33's procedure: does-not-apply or applies; nothing entered";;
esac
SUBJ="A2.10 and AMEND-A7. Before entering this I read $A at sha256 $TA and approved it unchanged. $ROW33"

OTHERS='/\.cache/jack-(paste(-read|-open|-replay)?|propose|promote2?|install-[a-z0-9]+|hold-l1a|hold-fix|hold-bundle(-amend-only)?|ruleset|grant2?|grant-texts|grant-push-cap|fix-grant|grant-text|grant-push-cap2|grant-pace|push-pace|grant-gitlink|grant-read-branch|push-gitlink|grant-scan-pins|grant-scan-pins-b|grant-maint)\.sh'
alone() {  # stops unless no other paste of counsel's, and no other copy of this one, is running here. Never call it in
  local p others   # $(...): a subshell of this script would count as another copy. The lone pgrep in $(...) is exec'd.
  pgrep -f "$OTHERS" > /dev/null && die "another paste of counsel's is running here; $1"
  p=$(pgrep -f '/\.cache/jack-amend-a7\.sh')
  others=$(printf '%s\n' "$p" | grep -v -x -e "$$" -e '')
  [ -z "$others" ] || die "another copy of this paste is running here (process $others); $1"
}
command -v pgrep > /dev/null || die "pgrep is not here, so this cannot tell whether another paste is running"
alone "nothing entered"
cd ~/git/jack-guy || die "there is no ~/git/jack-guy"
git switch -q main || die "cannot switch to main"
[ "$(gh api user --jq .login)" = gfrmin ] || die "gh is not signed in as gfrmin"
[ -z "$(git status --porcelain)" ] || die "the tree is not clean"
mkdir -p "$X" || die "cannot make $X"
fresh() { timeout 120 git fetch -q origin main && git merge -q --ff-only origin/main; }
logq() { git show origin/main:log.jsonl | python3 -c "$1"; }

review_gate() {
  python3 - "$LAYER" "$F" <<'PY'
import importlib.machinery, importlib.util, json, re, sys
l = importlib.machinery.SourceFileLoader('jackcli', 'tools/jack')
s = importlib.util.spec_from_loader('jackcli', l); m = importlib.util.module_from_spec(s); l.exec_module(m)
layer, brief = sys.argv[1:3]
g = lambda *a, **k: m.git(*a, cwd=m.ROOT, **k)
ancestor = lambda x, y: not m.fails("git", "merge-base", "--is-ancestor", x, y, cwd=m.ROOT)
current = m.tree_bytes(m.ROOT, "origin/main", brief)
if current is None:
    sys.exit(0)
reviews = [p for p in g("ls-tree", "-r", "--name-only", "origin/main", "--", "transcripts/").splitlines()
           if re.fullmatch(rf"transcripts/REVIEW-{re.escape(layer)}-.*\.md", p) and not p.endswith("-code.md")]
lines = m.check.read_lines(m.tree_bytes(m.ROOT, "origin/main", "log.jsonl") or b"")
if not reviews or not lines or not m.check.check(lines)["ok"]:
    sys.exit(0)
entries = list(map(json.loads, lines))
proposals = [e for i, e in enumerate(entries) if e["type"] == "proposal" and
             m.principal_at(entries, i, m.signer_blob(e)) not in (None, "counsel")]
for review in reviews:
    raw = m.tree_bytes(m.ROOT, "origin/main", review).decode("utf-8", "replace")
    text = raw.split("\n")
    if text[0] not in ("VERDICT: ACCEPT", "VERDICT: ACCEPT WITH OBLIGATIONS"):
        continue
    header = next((x for x in text if x.startswith("Reviewed tree:")), "")
    tokens = re.findall(r"\b[0-9a-fA-F]{40}\b", header) or re.findall(r"\b[0-9a-fA-F]{12}\b", header)
    commit = g("rev-parse", "--verify", tokens[0] + "^{commit}", ok=False) if tokens else ""
    if not commit or not ancestor(commit, "origin/main") or m.tree_bytes(m.ROOT, commit, brief) != current:
        continue
    additions = g("log", "--diff-filter=A", "--format=%H", "origin/main", "--", review).splitlines()
    merged = g("log", "--first-parent", "-1", "--format=%H", "origin/main", "--", review)
    at_merge = m.check.read_lines(m.tree_bytes(m.ROOT, merged, "log.jsonl") or b"")
    blob = g("rev-parse", "origin/main:" + review)
    for proposal in proposals:
        if m.log.canonical(proposal) not in at_merge:
            continue
        head = proposal["body"]["commit"]
        if any(x == head or ancestor(x, head) and not ancestor(x, merged + "^1") for x in additions):
            if g("rev-parse", "--verify", head + ":" + review, ok=False) == blob:
                print(review)
                sys.exit(0)
PY
}



# 1. His grant of the amendment's text.
fresh || die "main does not fetch or fast-forward; nothing entered"
if [ "$(logq "import json,sys; print(any(e['type']=='decision' and e['proposer']=='guy' and e['body'].get('kind')=='grant' and 'read $A at sha256 $TA' in e['body']['subject'] for e in map(json.loads, sys.stdin)))")" = True ]; then
  echo "1. his grant of $A at $TA is already on main"
else
  [ "$(git show "origin/main:$A" | sha256sum | cut -c1-64)" = "$TA" ] || die "$A on main is not the text this paste names; nothing entered"
  [ "$(git show "origin/main:$P" | sha256sum | cut -c1-64)" = "$TP" ] || die "$P on main is not the proposal this paste names; nothing entered"
  RV=$(review_gate 2> "$X/gate.err") || die "the read's gate failed: $(tail -n 1 "$X/gate.err"); nothing entered"
  [ -n "$RV" ] || die "no accepting outside read of $A at these bytes is on main; nothing entered"
  alone "nothing entered"
  tools/jack decision grant "$SUBJ" || die "the grant was refused; nothing more entered"
  echo "1. his grant entered ($RV)"
fi
[ "${1}" = applies ] && { echo "Done for now: row 33's procedure applies, so counsel takes the next step. Send counsel this line."; exit 0; }

# 2. Counsel's forecast A7F, entered after his read (A7 clause 5). 48 hours at most.
S=$(date +%s)
until fresh && [ "$(logq "import json,sys; print(any(e['type']=='forecast' and e['proposer']=='counsel' and (e['body'].get('args') or {}).get('id')=='A7F' for e in map(json.loads, sys.stdin)))")" = True ]; do
  [ $(( $(date +%s) - S )) -ge 172800 ] && die "counsel's A7F was not on main within 48 hours; nothing more entered"
  echo "2. waiting for counsel's A7F on main ($(date -u +%H:%MZ)). You may leave this."; sleep 300
done
echo "2. A7F is on main"

# 3. The transmute.
if [ "$(logq "import json,sys; print(any(e['type']=='decision' and e['proposer']=='guy' and e['body'].get('kind')=='transmute' and e['body']['subject']=='A7' for e in map(json.loads, sys.stdin)))")" = True ]; then
  echo "3. decision transmute A7 is already on main"
else
  alone "nothing more entered"; fresh || die "main does not fast-forward; nothing more entered"
  tools/jack decision transmute A7 || die "the transmute was refused; nothing more entered"; echo "3. decision transmute A7 entered"
fi

# 4. The amendment.
if [ "$(logq "import json,sys; print(any(e['type']=='amend' and e['body']['id']=='A7' for e in map(json.loads, sys.stdin)))")" = True ]; then
  echo "4. amend A7 is already on main"
else
  alone "nothing more entered"; fresh || die "main does not fast-forward; nothing more entered"
  [ "$(git show "origin/main:$A" | sha256sum | cut -c1-64)" = "$TA" ] || die "$A on main is no longer the text you granted; nothing more entered"
  tools/jack amend A7 "$A" || die "the amend was refused; nothing more entered"; echo "4. amend A7 entered"
fi

# 5. The runner, started only once A7 is in force.
fresh || die "main does not fast-forward; the runner is not installed"
[ "$(logq "import json,sys; L=[json.loads(x) for x in sys.stdin]; a=[e for e in L if e['type']=='amend' and e['body']['id']=='A7']; print(bool(a) and len(L) >= a[0]['body']['activate_at'])")" = True ] || die "A7 is not yet in force; run this paste again later"
mkdir -p ~/.local/bin ~/.config/jack-grant-runner/stop ~/.config/systemd/user || die "cannot make the runner's directories"
gh api -H 'Accept: application/vnd.github.raw' "repos/$R/contents/grant-runner.py?ref=$RREF" > "$X/runner.py" || die "cannot fetch the runner"
[ "$(sha256sum < "$X/runner.py" | cut -c1-64)" = "$RSHA" ] || die "the runner fetched is not the one this paste names; not installed"
install -m 0755 "$X/runner.py" ~/.local/bin/jack-grant-runner.py || die "cannot install the runner"
[ -f ~/.config/jack-grant-runner/config ] || printf 'W=12\nN=2\n' > ~/.config/jack-grant-runner/config
cat > ~/.config/systemd/user/jack-grant-runner.service <<'UNIT'
[Unit]
Description=His standing grant runner for jack (CHARTER A7)

[Service]
ExecStart=/usr/bin/python3 %h/.local/bin/jack-grant-runner.py
Restart=on-failure
RestartSec=300

[Install]
WantedBy=default.target
UNIT
systemctl --user daemon-reload && systemctl --user enable --now jack-grant-runner || die "the unit did not start"
echo "Done: A7 is in force and the runner is running. Stop it with: systemctl --user stop jack-grant-runner. Its log: ~/.local/state/jack-grant-runner/log and the branch grant-runner/log. Send counsel this line."
}
