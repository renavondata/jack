# Outside reads of the session template fix-propose.md (8 December 2026)

Landed by counsel with the template read. **It binds nothing.** Below the rule are the final reports of the two readers whose reads passed, each as its reader left it, from its last `VERDICT` line to the runner's closing line `exit=0`; the comment's closing code fence is removed. Each comment is at most about 60,000 bytes, the tail of the session's transcript, so it shows only some of the commands run.

- **There was no draw.** One reader of each family read, so that counsel chose no family. The template goes on only if both readers pass it.
- **The reads before these** failed it or ended without a report: at `84af78ad`, runner issues #1724 (sol) and #1725 (carbon) of `renavondata/opencode-runner`; at `d45df7c9`, #1728 (sol, FAIL) and #1729 (carbon, no report); at `604fe259`, #1732 (sol, FAIL) and #1733 (carbon, FAIL). Counsel mended each finding, with pre-reads of its own family.
- **The reads below** are of the branch `counsel/fix-propose-20261208` at `b83d6221`: #1738 (`openai/gpt-6.1-sol`) and #1739 (`google/gemini-4-carbon`). Each begins `VERDICT: PASS`, with no BLOCK and no FIX.
- Counsel changed nothing for their NOTEs, so that the bytes the readers passed are the bytes proposed.
- Counsel's requests are on the runner's `counsel-requests` branch: `requests/20261208T1830-read-fix-propose-{sol,carbon}-4.json`.

---

## `openai/gpt-6.1-sol`, runner issue #1738

VERDICT: PASS
Reader: openai/gpt-6.1-sol (one of two readers, one of each family)
origin/main read: 291d6cab9a1c49f33e4c5603cedc54178b61586e
Template read: b83d6221c414f1322ab3f02cd745e8f8c6157049

No BLOCK or FIX found.

NOTE — Q1: The checks bind the proposed work’s bytes and modes.
Text: “Every identifier the Acceptance gives for the finished work must hold at W … whether or not the diff lists that path” (transcripts/sessions/fix-propose.md, line 13).
The fetched work branch is exactly 55d19ec29c8e5f145a7157bdd72667f571a0a0cf. Its only changes from B, bb53c2fea2d9d6970ccba74c2c567f1de09e9950, are tools/jack and tests/test_jack.py. Both finished blobs match Acceptance; both original blobs match B. Modes remain 100755 and 100644 respectively. Line 13 also requires a finished identifier for every changed path, preventing an additional unspecified change or a partial multi-file fix. Line 19 checks the same path set, all finished identifiers and the modes again after merging main. I found no route through these instructions to propose different work. This is a content constraint, not a hard-coded assertion that W must always have the commit identifier 55d19ec2.

NOTE — Q2: The instructed stops and retries preserve the recovery path.
Text: “On any stop while origin/{BRANCH} is still W … run git reset -q --hard W first” (line 20), and “call it again, once” (line 23).
A stop after the merge restores W. A later filing can also discard a surviving local merge or log-only proposal commit under line 11. The main-moved retry is bounded; other refusals stop. Crucially, line 23 permits the printed pull-request command only after the printed push succeeds. A pushed proposal is retained, and line 16 provides the opening-only recovery. These instructions agree with tools/jack’s distinction between a precondition refusal and “the commit stands” (55d19ec2:tools/jack, lines 31–49 and 84–95). This assessment covers the stated execution and stop paths; it is not a guarantee against arbitrary process termination during a write.

NOTE — Q3: The grant and content checks hold; the testing assurance is explicitly weaker than fix.md’s.
Text: “read the text and judge/scope.json only from origin/main” (line 12), and “This template does not check that the session that built W ran them” (line 24).
The text hashes to fb30ba69039bbf07643600699ddcd8d418e2711120421cf69283bdc781084ccb. Main’s log contains guy’s grant of that hash at seq 10719. The two changed paths fall within both the text’s May change list and parties.builder. Acceptance’s before-and-after blob requirements hold.
Acceptance’s test results are trusted from the earlier session’s report, not independently established here. Unlike fix.md, this template does not rerun checks on a merged head. Line 24 states that loss accurately: this work’s v_proposal has no the_check call; tests.yml tests the pull-request merge, judge.yml judges the head using trunk’s checker, and v_merge waits for both checks.

NOTE — Q4: The request’s private-runner account remains unchecked.
Text: “a new fix.md session would stop at its first check” (request, “What this is”).
That claim depends on the reused worktree’s actual state. The public fix.md’s first check does require an empty origin/main..HEAD range, so the explanation is plausible, but I did not inspect the private runner files or its worktree. The prior readers’ reported findings were background, not evidence of this revision’s correctness.

Q1 — Ran the complete requested three-dot diff; the work-branch log and merge-base diff stat; name-only diffs, rev-parse and ls-tree checks; git show 55d19ec2:tools/jack and its commits_of/changed_by helpers.
Q2 — Ran numbered git show of the template and read begin, v_proposal and branch_ending at 55d19ec2; traced the merge, stop, refusal and opening-only paths statically.
Q3 — Ran git show of main’s fix.md, fix text, scope, log, RUNBOOK proposal section and both workflows; sha256sum of the fix text; blob and mode comparisons.
Q4 — Ran the required fetch and revision check; read both changed files in the whole diff; ran git diff --check and final git status --porcelain, both clean.

Not checked: run.yml, counsel-act.py, worktree-cleanup.sh, runner #1719’s actual test outputs, live pull-request state, repository protection settings, or execution of the merge/recovery paths. I ran no tools/jack verb, test suite, pin or gh command. I created no scratch files, made no working-tree edits, committed nothing and pushed nothing.
exit=0

---

## `google/gemini-4-carbon`, runner issue #1739

VERDICT: PASS
Reader: google/gemini-4-carbon (one of two readers, one of each family)
origin/main: 291d6cab9a1c49f33e4c5603cedc54178b61586e (origin/counsel/fix-propose-20261208: b83d6221c414f1322ab3f02cd745e8f8c6157049; origin/FIX-20261207-proposal-check: 55d19ec29c8e5f145a7157bdd72667f571a0a0cf)

FINDINGS

NOTE 1
Text: transcripts/sessions/fix-propose.md (at b83d6221c414f1322ab3f02cd745e8f8c6157049), "git diff --name-only --no-renames B W must list at least one path, and only paths the text lists under May change in its Paths section, each under judge/scope.json's parties.builder. The text's Acceptance must name, for every path that diff lists, the identifier git rev-parse HEAD:<path> must print; if it does not, stop: this template proposes only work whose every byte the text fixes. Every identifier the Acceptance gives for the finished work must hold at W, for each path it names, whether or not the diff lists that path."
Line: 13
What is wrong: Both the parties.builder check and the requirement that Acceptance give a git rev-parse HEAD:<path> blob identifier are quantified over the paths diff(B, W) lists (D <= A) rather than over every path May change lists (M <= A; compare fix.md line 17, which checks parties.builder on every path May change lists). For FIX-20261207-proposal-check (M = A = {tools/jack, tests/test_jack.py}), and for every fully-hashed text (M = A) or unhashed text (A empty), Step 4 holds completely. However, if a future multi-file text lists {p1, p2} under May change and gives a HEAD:<path> blob identifier only for p1 while specifying p2 by prose or tests, Step 4 stops on a complete build (D = {p1, p2} not <= A) yet passes on an unfinished partial build that changed only p1 (D = {p1} = A), contrary to line 13's statement that "this template proposes only work whose every byte the text fixes" (if counsel also mis-filed fix-propose.md on an unfinished branch contrary to line 24).
Command: git show b83d6221c414f1322ab3f02cd745e8f8c6157049:transcripts/sessions/fix-propose.md | python3 -c 'import sys; print(sys.stdin.read().splitlines()[12]); M, A, Wb = {"tools/a.py", "tests/test_a.py"}, {"tools/a.py": "1111"}, {"tools/a.py": "1111", "tests/test_a.py": "0000"}; [print(k, bool(D) and D <= M and D <= set(A) and all(Wb[p] == h for p, h in A.items())) for k, D in [("complete", M), ("partial", {"tools/a.py"})]]'

NOTE 2
Text: transcripts/sessions/fix-propose.md (at b83d6221c414f1322ab3f02cd745e8f8c6157049), "git diff --name-only --no-renames B W must list at least one path, and only paths the text lists under May change in its Paths section ..." and "Run no test, pin or check of your own. This template does not check that the session that built W ran them; counsel files it only on that session's report that every check held. A merge of main is not tested on steel: GitHub's tests run on the pull request's merge into main, its judge on the head, and jack merge waits for both (RUNBOOK, jack proposal)."
Line: 13 and 24
What is wrong: Line 24 states truly what is given up on a merged head, and for FIX-20261207-proposal-check at 55d19ec2 against origin/main at 291d6cab (When it is built, line 30, sets no deadline; bb53c2fe..291d6cab changed only log.jsonl and transcripts/; counted_lines at 55d19ec2 is 8707 against cap 9100) nothing is at risk. As a general template on main, two differences from fix.md remain: (1) fix-propose.md checks only Guy's grant, Paths (May change), and Acceptance's blob identifiers and file modes, so it does not re-check any pre-proposal log/window cutoff a future text might state outside blob hashes (such as transcripts/FIX-20261124-pins-worker.md line 21: "Make the same check again immediately before you propose") after main has moved; and (2) unlike fix.md lines 36 and 42 (which re-run tests, pins, kernel count, and counted lines against cap / Size on a merged head and push without proposing on failure), fix-propose.md proposes the merged head untested, so if a moved main pushed counted lines over cap or broke a test with W on GitHub, jack merge still blocks merging to main, while a failing tests run enters the herald's stale-close and repropose cycle until mended or closed by hand (as FIX-20261207-proposal-check.md lines 18 and 24-27 disclose).
Command: git show origin/main:transcripts/FIX-20261124-pins-worker.md | python3 -c 'import sys; print(sys.stdin.read().splitlines()[20])' && git show origin/main:transcripts/sessions/fix.md | python3 -c 'import sys; L = sys.stdin.read().splitlines(); print(L[29]); print(L[35])'

NOTE 3
Text: This request ("What this is" and "Questions" item 1) and transcripts/sessions/README.md (at b83d6221c414f1322ab3f02cd745e8f8c6157049), "First used for FIX-20261207-proposal-check, whose session (runner #1719) reported every check held and pushed without proposing."
Line: request paragraphs 2 and 4; transcripts/sessions/README.md line 75
What is wrong: Three points in the request or README lead or state off-repo facts: (1) Question 1 asks only whether a session can propose anything other than the work at 55d19ec2, which can lead a reader to evaluate fix-propose.md as a one-shot prompt for 55d19ec2 rather than as a permanent {BRANCH} procedure template on main (where NOTE 1 and NOTE 2 appear); (2) narrating three rounds of prior reader findings and two same-family pre-reads can anchor a reader on checking only those patches (offset by "Do not rest on any of that: read it as it stands"); and (3) the request asserts that runner #1719 "passed its checks" (stronger than README.md line 75's "reported every check held") and "did not propose it", whereas #1719's issue report and live GitHub PR list cannot be verified in a git-only, no-gh read (git objects here prove only that 55d19ec2 carries trailer "Proposer: builder openai/gpt-6.1-sol runner-issue-1719", has exact granted blobs and modes, and has no proposal commit on origin/FIX-20261207-proposal-check or entry on origin/main:log.jsonl).
Command: git show 55d19ec29c8e5f145a7157bdd72667f571a0a0cf --stat && git show b83d6221c414f1322ab3f02cd745e8f8c6157049:transcripts/sessions/README.md | python3 -c 'import sys; print(sys.stdin.read().splitlines()[74])'

ANSWERS AND COMMANDS RUN PER QUESTION

1. No (for FIX-20261207-proposal-check, steps 1-5, the disjoint-path merge check, the post-merge diff/blob/mode check against origin/main at H, the pre-verb T re-hash, the reset-before-push / no-PR-on-failed-push rules, and 55d19ec2:tools/jack's begin/v_proposal/branch_ending fix every byte and mode of the proposed tree to origin/main plus 55d19ec2's tools/jack e522e358 at 100755 and tests/test_jack.py c712d72f at 100644): ran git fetch origin main counsel/fix-propose-20261208 FIX-20261207-proposal-check, git rev-parse on all three refs, git diff origin/main...origin/counsel/fix-propose-20261208, git log --oneline origin/main..origin/FIX-20261207-proposal-check, git merge-base --all origin/main 55d19ec29c8e5f145a7157bdd72667f571a0a0cf, git diff --name-only --no-renames and git ls-tree / git rev-parse on tools/jack and tests/test_jack.py across B (bb53c2fe), W (55d19ec2), and origin/main (291d6cab), and git show 55d19ec29c8e5f145a7157bdd72667f571a0a0cf:tools/jack.
2. No (the moved-main retry runs at most once; every stop while origin/{BRANCH} is still W after step 2 resets --hard to W; step 2 resets unpushed local Merge main into {BRANCH} or log.jsonl-only proposal: commits from a cut-off session, fast-forwards an ancestor HEAD, resets an origin/main-ancestor HEAD, and stops without resetting unpushed non-template commits; a failed push never runs gh pr create; a pushed proposal whose gh pr create failed is not reset and is finished by Open on a second filing): ran git show b83d6221c414f1322ab3f02cd745e8f8c6157049:transcripts/sessions/fix-propose.md, git show 55d19ec29c8e5f145a7157bdd72667f571a0a0cf:tools/jack (lines 27-96, 132-138, 357-366), git config --get-all remote.origin.fetch, and git merge -h.
3. Yes for FIX-20261207-proposal-check, with NOTE 1 and NOTE 2 on general texts (steps 1-2 only remove .review-logs, fetch, and align local HEAD to origin/{BRANCH} before step 3 checks Guy's grant of origin/main:transcripts/{BRANCH}.md at sha256 T = fb30ba69... at seq 10719 on origin/main:log.jsonl, reading text and judge/scope.json only from origin/main and re-hashing T before each verb call; giving up steel tests on a merged head is stated truly against RUNBOOK.md, tests.yml, judge.yml, and v_merge): ran git show origin/main:transcripts/FIX-20261207-proposal-check.md | sha256sum, python3 -c over git show origin/main:log.jsonl (verifying seq 10719 through seq 10788), python3 -B -c importing judge.judge.counted_lines and foreign on origin/main (8698) and 55d19ec2 (8707, cap 9100, foreign []), and read transcripts/sessions/fix.md, transcripts/FIX-20261207-proposal-check.md, RUNBOOK.md, judge/scope.json, judge/judge.py, .github/workflows/tests.yml, and .github/workflows/judge.yml from checkout.
4. Nothing fatal; see NOTE 1, NOTE 2, and NOTE 3 on step 4's partial-hash quantification, unhashed text guards, and leading/off-repo framing in the request: ran python3 -c extracting all brace placeholders, backticked commands, quote characters, and angle-bracket tokens from git show b83d6221c414f1322ab3f02cd745e8f8c6157049:transcripts/sessions/fix-propose.md, read transcripts/sessions/README.md, fix-reviewer.md, repropose.md, all other transcripts/FIX-*.md files, and transcripts/runner/counsel-courier.md and host.md, and ran git status --porcelain --ignored (empty).

WHAT WAS NOT CHECKED

- Private runner files in renavondata/opencode-runner (run.yml, counsel-act.py, worktree-cleanup.sh, herald.yml, repropose.yml, repropose.py, counsel-sign.py, diary.yml) and all statements about their behaviour, including that the runner reuses a branch's worktree so a new fix.md session would stop at its first check, how {MODEL}, {BRANCH}, JACK_KEY, and $ISSUE are supplied, and the 180-minute job timeout.
- Off-repo runner issues and logs (#1719, #1724, #1725, #1728, #1729, #1732, #1733), whether session #1719 actually ran and passed every unit test, pin, kernel-count, and counted-lines check on steel, counsel's two pre-reads, and whether the paired openai/gpt-6.1-sol reader session was filed.
- Live GitHub state requiring gh or network API calls (whether any open, closed, or merged pull request already exists for FIX-20261207-proposal-check, and GitHub's live branch-protection and ruleset settings on main).
- Live execution of tools/jack (at origin/main or 55d19ec2), the unit test suite, or pins/run.py.
exit=0
