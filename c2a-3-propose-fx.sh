#!/bin/bash
# The sovereign's proposal of transcripts/FIX-20261205-third-fixture.md with the change it states (5 December 2026).
# While main's suite is red every other proposal is refused, so he proposes the text and the two lines himself, under
# his key, in one commit with his trailer; the herald merges it when judge and tests pass. The title names the text
# and its hash: that is his read (A2.10). It makes one branch, one commit and one `proposal` entry, and nothing else:
# no push to main, no decision. A `proposal` signed by his key is no repair (judge/status.py, item_process).
set -u
R=renavondata/jack
NB=FIX-20261205-third-fixture
SRC=0fa79400da0393fd4a026a4722eeb8f5c56ca01b                          # counsel/FIX-20261205-third-fixture
T=5d157b20fd28c7283d682bf293cbae4e483ba06bd49b078211aa2927c8d8247c      # the text, which he reads
OLD=41b789804d0f55098570667b58d70d04e4553a29                            # tests/test_status_third.py on main
NEW=91ced92498e527b3ef8a14b5a5c142e2a8fc53ad                            # the same file with the two lines
OP=10555                                                                # C2a-3's opening push
TITLE="$NB: I read transcripts/$NB.md at sha256 $T and propose it with the change it states (C2a-3)"
die() { echo "Stopped: $*"; echo "Send counsel everything printed above before pasting anything again."; exit 1; }

command -v pgrep > /dev/null || die "pgrep is not here, so this cannot tell whether another paste is running"
if pgrep -f '/\.cache/jack-(paste(-read|-open|-replay)?|grant)\.sh' > /dev/null; then die "another paste of counsel's is still running here (the grant paste of today, if pasted, may be stopped with Ctrl-C)"; fi
p=$(pgrep -f '/\.cache/jack-propose\.sh')
others=$(printf '%s\n' "$p" | grep -v -x -e "$$" -e '')
[ -z "$others" ] || die "another copy of this paste is running here (process $others)"
cd ~/git/jack-guy || die "there is no ~/git/jack-guy"
git switch -q main || die "cannot switch to main"
[ "$(gh api user --jq .login)" = gfrmin ] || die "gh is not signed in as gfrmin"
git pull -q --ff-only || die "main does not fast-forward"
[ -z "$(git status --porcelain)" ] || die "the tree is not clean"
git fetch -q origin "$SRC" || die "cannot fetch counsel's text"

# 1. What main holds: C2a-3 open at seq OP and not promoted; the test file as the text says; no branch of this name.
python3 - "$OP" <<'PY' || die "main's log is not as this paste expects; nothing made"
import json, sys
es = [json.loads(l) for l in open('log.jsonl')]
op = int(sys.argv[1])
push = [e for e in es if e['type'] == 'push' and e['ts'] > '2026-11-30T00:00:00Z']
assert push and push[0]['seq'] == op, 'the opening push is not seq %d' % op
assert not any(e['type'] == 'decision' and e['body'].get('kind') == 'promote' and e['seq'] > op for e in es), 'C2a-3 is promoted'
assert es[-1]['type'] != 'resolution', 'a resolution waits for its merge'
PY
[ "$(git rev-parse HEAD:tests/test_status_third.py)" = "$OLD" ] || die "tests/test_status_third.py on main is not the file the text names"
[ "$(git show "$SRC:transcripts/$NB.md" | sha256sum | cut -c1-64)" = "$T" ] || die "counsel's text is not the one this paste names"
git cat-file -e "HEAD:transcripts/$NB.md" 2> /dev/null && die "the text is already on main"
git ls-remote --exit-code origin "refs/heads/$NB" > /dev/null && die "a branch $NB is already on GitHub"
echo "1. main: C2a-3 open at seq $OP, not promoted; the text at sha256 $T"

# 2. The branch: the text and the two lines, one commit with his trailer.
git switch -q -c "$NB" || die "cannot make the branch $NB"
undo() { git switch -q main; git branch -q -D "$NB"; die "$1; the branch is removed and nothing was proposed"; }
git show "$SRC:transcripts/$NB.md" > "transcripts/$NB.md" || undo "cannot write the text"
python3 - <<'PY' || undo "the change did not apply"
p = 'tests/test_status_third.py'
s = open(p, encoding='utf-8').read()
a = "            cls.record = [json.loads(line) for line in f]\n"
assert s.count(a) == 1
b = a + ("        opening = next((x['seq'] for x in cls.record if x['type'] == 'push' and x['ts'] > '2026-11-30T00:00:00Z'), None)\n"
         "        cls.record = [x for x in cls.record if opening is None or x['seq'] < opening]\n")
open(p, 'w', encoding='utf-8').write(s.replace(a, b))
PY
[ "$(git hash-object tests/test_status_third.py)" = "$NEW" ] || undo "the changed file is not the one counsel tested"
git add "transcripts/$NB.md" tests/test_status_third.py || undo "cannot stage"
[ "$(git diff --cached --name-only | LC_ALL=C sort | tr '\n' ' ')" = "tests/test_status_third.py transcripts/$NB.md " ] || undo "the commit would touch other files"
git commit -q -m "$NB: C2a-3's tests read the log only up to its opening (his ruling, in the text)" -m "Proposer: guy guy-master" || undo "cannot commit"
echo "2. the branch $NB: $(git rev-parse --short=8 HEAD), the text and the two lines"

# 3. The proposal. The verb runs the tests, the pins and the kernel count first (about 45 minutes on steel) and refuses
# on any failure; then it signs the entry, pushes the branch and opens the pull request.
echo "3. proposing; the verb's checks take about 45 minutes. You may leave this."
tools/jack proposal --title "$TITLE" || die "the proposal was refused (the branch $NB is kept, unpushed unless the verb printed otherwise)"
git switch -q main
echo "Done: his proposal is open. The herald merges it when judge and tests pass. Send counsel this line."
