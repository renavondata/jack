# Outside reads of FIX-20261207-proposal-check (7 December 2026)

Landed by counsel with the text read. **It binds nothing.** Below the rule are the final reports of the readers, under counsel's headings and dividers, each as its reader left it, with the runner's closing lines (`exit=0` and a code fence) removed and nothing else changed.

- **There was no draw.** One reader of each family read, so that counsel chose no family. The text goes on only if both readers pass it.
- **The first reads** were of the branch `counsel/fix-proposal-check-20261207` at `1f5a3604`: runner issues #1684 (`google/gemini-4-carbon`) and #1685 (`openai/gpt-6.1-sol`) of `renavondata/opencode-runner`, 7 December 2026. #1684's issue closed at 05:22:14Z with no report: its last comment stops mid-run, in its run of `tests.test_jack`. #1685 failed the text on two FIX: GitHub's `tests` run on the merge of the head into `main`, not on the head; and the costs left out the session's own machine.
- **The second reads** were of the branch at `b002d419`, where counsel mended both: #1686 (sol) and #1687 (carbon). Each failed the text on the same one FIX, that `transcripts/sessions/pins.md` was counted among the templates that test the finished tree: #1686 at line 19, #1687 at lines 19 and 21.
- **The third reads** were of that one mend, at `e3938d19`: #1690 (sol) and #1691 (carbon). Each begins `VERDICT: PASS`, with no BLOCK and no FIX.
- Counsel's requests are on the runner's `counsel-requests` branch: `requests/20261207T0520-read-fix-proposal-check-{sol,carbon}-1.json`, `requests/20261207T0605-read-fix-proposal-check-{sol,carbon}-2.json` and `requests/20261207T0720-reread-fix-proposal-check-{sol,carbon}-3.json`.
- Each report is copied from its issue's last comment, from its last `VERDICT` line to its end. Each such comment is about 60,000 bytes, the tail of the session's transcript, so it shows only some of the commands the report names: "ran" and "held" are the reader's own account.
- Carbon's third read left three NOTE. Counsel changed nothing for them, so that the bytes the readers passed are the bytes proposed: the first is a point of grammar in line 21; the second finds `pins.md`'s runs narrower still, which adds to what the text gives up and contradicts none of it; the third bears on the request, not on the text.

---

## First read: `openai/gpt-6.1-sol`, runner issue #1685

VERDICT: FAIL
Reader: openai/gpt-6.1-sol (one of two readers, one of each family); origin/main read: 400e3edf392e6fca5c7d43052491115999ac4a98

FIX 1 — The account of which tree GitHub tests is inaccurate.
Text: T lines 6–9, “Every proposal’s tree is run three times” and “on the pull request’s head”; line 18, “GitHub’s tests then fail on its head”; revised RUNBOOK.md lines 93–94, “GitHub runs judge and tests on the pull request’s head.”
What is wrong: tests.yml uses pull_request with actions/checkout and no ref override. Its default checkout is the synthetic PR merge commit, not the raw branch head. Checks reported for a PR head do not establish that their commands executed that head’s tree. Consequently, removing the local run also removes the unconditional check of the branch’s own tree: later changes on the base can make its synthetic merge tree different. The stated consequence that a locally failing branch necessarily gets failing GitHub tests does not follow.
Commands showing the configuration and the distinction:
git show 400e3edf:.github/workflows/tests.yml
git show 400e3edf:tools/jack
git diff 400e3edf 1f5a3604aaae8cfb158cb58006e36990362bf398 -- RUNBOOK.md
Relevant code: tests.yml lines 8–12, 24–26, 37–39 and 48–50; tools/jack lines 134 and 145–174. The merge verb inspects reported conclusions and head identity; it does not run the suite on the raw head.

FIX 2 — The costs omit loss of automatic checking in the session runner’s environment.
Text: T lines 17–27, “What is given up,” especially line 18’s reliance on GitHub’s replacement runs.
What is wrong: the removed call also tests execution in the session runner’s Python and environment. The remaining workflow explicitly uses ubuntu-latest and Python 3.12. v_merge, passed and admitted only obtain GitHub’s results; they provide no replacement execution in the session environment. The four templates that explicitly run tests retain local checking, but the nine identified templates do not. This is a separate loss of coverage from delayed notification. GitHub success cannot establish that those checks would succeed in the session environment.
Commands:
git show 400e3edf:tools/jack
git show 400e3edf:.github/workflows/tests.yml
git grep -n -E 'jack proposal|unittest' 400e3edf -- transcripts/sessions/
Relevant lines: tools/jack 97–110, 132–138 and 145–174; tests.yml 22, 29, 35, 42, 46 and 53. This is a missing qualification of the assurance, not an observed environment-specific failure.

NOTE — The private-runner and historical claims remain unchecked.
Text: T lines 3, 11–15, 22–27 and 29.
The specified private files were not accessed. Their runner labels, courier behavior, re-proposal loop and issue-reporting behavior remain assertions of T. The cited ADVISER entries and historical timings were not independently established.
Command for the available public account:
git show 1f5a3604aaae8cfb158cb58006e36990362bf398:transcripts/FIX-20261207-proposal-check.md

Question 1 — Held for reconstruction and focused tests. Applied points 1–4 in a detached scratch worktree at 400e3edf. git hash-object tools/jack tests/test_jack.py returned e522e3583eedab1be9856494dea8dc5ea155b020 and c712d72fe2affdbf8a837d23a1b5fec96f87d595, exactly acceptance (ii). No material ambiguity prevented reconstruction. git diff --check passed. python3 -m unittest tests.test_jack passed at the base: 50 tests, 298.867 seconds; and after the change: 51 tests, 312.285 seconds, under Python 3.14.7. By code inspection, retaining the check and refusing fails the admission assertion; running it and ignoring its refusal leaves records and fails the empty-directory assertion. Those mutation cases were not executed. test_push_refusals still checks push’s failing-pin refusal, and the migrated first-failure test also exercises push’s check.

Question 2 — Held within the searched record. Ran git grep -n -e the_check -e 'the check fails' -e '"proposal"' 400e3edf -- tests/ pins/ and read the matches. No additional dependency on proposal’s suite execution was found beyond the two tests T changes. Other proposal occurrences concern entries, fixtures, permissions or verb behavior.

Question 3 — Qualified by FIX 1 and FIX 2. Read v_merge, passed, admitted, tests.yml and RUNBOOK’s merge section with git show. Reported failed checks still cause refusal, and both waits remain. The four explicitly testing templates and the count of nine other proposal-calling templates hold. Private re-proposal behavior remains unchecked. The remaining gates do not replace raw-branch or session-environment execution.

Question 4 — Qualified by FIX 1. Ran the specified RUNBOOK diff and searched the revised runbook for proposal and check references. The transition’s local-check clause is true before and after the fix; the spec_conflict sentence and explicit push-check sentence remain true. The new GitHub-execution clause conflates the PR head with the default merge checkout. No other runbook sentence was found that still requires proposal itself to run the suite after the transition.

Question 5 — Held as an explicit exception, not as an interpretation of the re-cut. Read the re-cut with numbered git-show output, including lines 18, 42, 62 and 65–66. The re-cut postpones other C2 work and assigns lane mendings to the second text; it does not specifically name this fix. Whether this fix falls within those descriptions is disputable. T line 29 expressly authorizes this fix before L1a or L1’s exit, so the requested grant settles that ordering for this fix without depending on counsel’s classification.

Question 6 — Held. Called judge.judge.counted_lines using the base scope’s counted prefixes and cap: 8,698 before, 8,707 after, delta 9. With no commit created, the second call used the base’s unchanged file/mode inventory and an in-memory show adapter supplying the two changed files’ actual scratch bytes. The cap is 9,100; 9,100 − 8,707 − 82 = 311. The reservation is stated in log.jsonl line 7616, seq 7615.

Question 7 — No additional substantive error found in the request. Its descriptions of prior favorable reads were not treated as evidence. The fetched counsel commit and T’s SHA-256 matched exactly. git diff --stat showed only RUNBOOK.md and T. origin/main was exactly the stated base, so none of the listed record files differed there.

Not checked: the private runner’s four files; live GitHub protection settings or workflow executions; the full unit suite, pins, evaluators or simulator; counsel’s historical trial results and timings; executable mutation trials; proposal latency. No tools/jack verb was run directly, and no commit, push or proposal was made. Both scratch worktrees and .read-scratch were removed; git status --short was empty.

---

## Second read: `openai/gpt-6.1-sol`, runner issue #1686

VERDICT: FAIL
Reader: openai/gpt-6.1-sol (one of two readers, one of each family); origin/main read: d59de40a849a8ca66e9796b250f61a0dee1562bf

Findings, most serious first:

F1 FIX — T, transcripts/FIX-20261207-proposal-check.md, line 19: “The four that run the tests themselves keep that check.”

This overstates the retained local check for pins.md. That template requires the unit tests on the merged tree “before you write” (transcripts/sessions/pins.md:11). Its later instructions require the new pins’ results, but do not require another unit-suite run after writing them (lines 15–17). Today proposal supplies that post-edit local unit check; afterward it will not.

This distinction matters: tests/test_pins.py:23–50 checks the resulting pin registry, including names, EXPECTED, and mutant find strings. New pin work can affect those unit tests. A failure confined to the session’s machine in that final-tree unit run is therefore also a surrendered guard for pins.md. Its pre-write unit run and its pin-results report do not preserve that guard.

The statement should distinguish pins.md’s baseline unit run from the post-edit unit runs required by fix.md, fix-reviewer.md and build.md.

Commands showing this:
git show b002d419:transcripts/FIX-20261207-proposal-check.md
git show 400e3edf:transcripts/sessions/pins.md
git show 400e3edf:tests/test_pins.py

F2 NOTE — The two earlier FIX findings.

The merge-commit FIX is met. T:8 now correctly distinguishes tests on GitHub’s synthetic merge from judge on the proposal head; T:9 describes what the merge verb waits for as GitHub reports it. RUNBOOK.md:92–94 carries the same distinction.

The omitted-machine-cost FIX is addressed explicitly at T:19: the loss of the session-machine run is now disclosed. Its claim about which templates retain that check needs the correction in F1.

Commands:
git diff 1f5a3604 b002d419
git show 400e3edf:.github/workflows/tests.yml
git show 400e3edf:.github/workflows/judge.yml
git show 400e3edf:tools/jack

Checks by question:

1. Code — Applied points 1–4 in a detached scratch worktree at 400e3edf. No instruction admitted two materially different readings. git hash-object returned exactly e522e3583eedab1be9856494dea8dc5ea155b020 for tools/jack and c712d72fe2affdbf8a837d23a1b5fec96f87d595 for tests/test_jack.py. git diff --check passed. python3 -m unittest tests.test_jack passed with 50 tests at the base (349.123 seconds) and 51 after reconstruction (313.802 seconds), under Python 3.14.7. Mutation runs confirmed that restoring proposal’s check makes the new test fail at admission, and running the check while ignoring its refusal makes it fail on the three recorded executions. Removing push’s check also made both test_check_names_the_first_failure_in_its_order and test_push_refusals fail. The first mutation run combined restoring proposal’s check with removing push’s check; their failures were separately identifiable.

2. Dependencies — Ran git grep -n -e the_check -e 'the check fails' -e '"proposal"' 400e3edf -- tests/ pins/, then inspected other tools/jack references there. No additional dependency on proposal running the check was found. The affected refusal and ordering tests are the ones T changes. Pin references to proposal entries concern ledger/judge behavior; the tools/jack mutants found concern promotion and the push read gate.

3. Costs — Read v_merge, passed, admitted, both workflows, RUNBOOK’s merge section, and the session-template instructions. The visible merge gates remain intact: judge and tests must succeed for both heads, with head-movement checks and --match-head-commit. The session-machine loss is real; F1 corrects its stated coverage. I found no further missing guard from the removed call. The nine templates that call proposal without naming unittest, and the four that name it, match T’s counts. Private-runner behavior and the historical timing claims remain unchecked.

4. Runbook — git diff 400e3edf b002d419 -- RUNBOOK.md shows the three specified changes. Each works before and after the code change: the proposal sentence is expressly conditional; spec_conflict expressly runs no check; push names its own unchanged check. Searching proposal/check references in the resulting runbook found no other sentence requiring proposal to run the suite. git diff --stat confirmed that the branch changes only RUNBOOK.md and T.

5. Build timing — Read the re-cut whole, including lines 18, 42 and 62. It postpones other C2 work until L1’s exit and assigns the lane’s fault mendings to the second text; it does not expressly name this proposal-check fix. T:30 settles this fix’s timing in terms, whether or not the re-cut’s grant has entered. Its instruction does not depend on accepting counsel’s classification of the fix.

6. Size — Used judge.judge.counted_lines with the base scope’s counted prefixes and cap. Base: 8,698; reconstructed bytes: 8,707; increase: 9. With cap 9,100 and 82 reserved, the remainder is 311. All three figures hold. Since no commit was permitted, the second count used counted_lines with its blob reader substituted only for the two reconstructed working files; the path/mode inventory and all other blobs remained the base’s. Read log.jsonl line 7616, seq 7615, for the reservation.

7. Request — Both required identity checks held: the fetched counsel ref was b002d4198b3707137bae630c4086fbb410b74770 and T’s SHA-256 was a7268420b98a88392b2c9e469d07ffb0554e32d8bf27208efadc4bb3b06d8936. Against fetched origin/main, only log.jsonl differs among the specified record files; seq 7615 itself is unchanged. Acceptance (i)’s two baseline blob IDs still match. No operative error in the request prevented a check. Prior reads and endorsements were not treated as evidence.

What I did not check:

The private herald.yml, repropose.yml, repropose.py and counsel-sign.py were not accessed; T’s statements about them remain unchecked. ADVISER.md is absent from the base checkout, so its timing and deliberation records were not independently verified. I did not inspect live branch-protection settings or execute GitHub workflows. I ran neither the whole suite nor pins/run.py nor any evaluator as a program, and did not independently verify counsel’s full-suite or pin totals.

The scratch worktree and .read-scratch directory were removed. Final git status --short was empty. Nothing was committed, pushed or proposed.

---

## Second read: `google/gemini-4-carbon`, runner issue #1687

VERDICT: FAIL
Reader: google/gemini-4-carbon (one of two readers, one of each family); origin/main fetched at d59de40a849a8ca66e9796b250f61a0dee1562bf (differs from 400e3edf in log.jsonl by 8 appended lines, seqs 10646-10653; line 7616 / seq 7615 and every other file named under "The record" are unchanged there).

Findings

F1 [FIX] transcripts/FIX-20261207-proposal-check.md, lines 19 and 21
- Text: line 19 ("A test that fails only on steel is no longer caught for the nine templates below, or for counsel's proposals, which the courier signs on steel. The four that run the tests themselves keep that check.") and line 21 ("`fix.md`, `fix-reviewer.md`, `build.md` and `pins.md` have the session run the unit tests and the pins itself before it proposes.").
- What is wrong: `transcripts/sessions/pins.md` does not have the session run the unit tests on its own changes before it proposes, and does not keep the steel unit-test check for the tree it proposes. Line 11 of `pins.md` ("**The builder's code.** Before the window opens...") runs `python3 -m unittest discover -s tests -t .` and `python3 pins/run.py` only "on the merged tree before you write" (and in the pre-opening merge step, whereas `tools/jack proposal` at line 15 runs only `On opened`). After the reviewer writes its pins (or edits `pins/run.py` under line 9), line 17 names only `python3 pins/run.py` ("each pin written, with its twins' and mutants' results from `python3 pins/run.py`") and never runs `unittest`. Yet `tests/test_pins.py` (in `unittest`, not run by `pins/run.py`) tests `pins/` directly (`Registry.test_pins_are_well_formed` at lines 23-50: `len(names) == EXPECTED` against `pins/pins.py` line 689, duplicate pin names, mutant `find` counts, and `PartyPins`; `tests/test_diff.py` line 10 and `tests/test_judge.py` line 15 also import from `pins`). Only three templates (`fix.md`, `fix-reviewer.md`, `build.md`) run both `unittest` and `pins/run.py` on the changed tree before proposing; under `pins.md`, a unit-test failure introduced by the reviewer's changes (or failing only on steel) is no longer caught before `jack proposal` and the session is not told.
- Command: git show 400e3edf:transcripts/sessions/pins.md | nl -ba && git show 400e3edf:tests/test_pins.py | sed -n '22,51p'

F2 [NOTE] this request, paragraph 1 and Question 6
- Text: paragraph 1 ("commit nothing ... Use `git hash-object` on the files where acceptance (ii) says `git rev-parse HEAD:`: they give the same ids without a commit.") and Question 6 ("Recompute with `judge.judge.counted_lines` at `400e3edf` and at your scratch head").
- What is wrong: `judge.judge.counted_lines(repo, sha, prefixes)` (`judge/judge.py` lines 117-121) reads git objects at `sha` through `modes` (`git ls-tree -r -z <sha>`) and `show` (`git show <sha>:<path>`), not working-tree files. Without a commit, the scratch worktree's `HEAD` remains `400e3edf` (returning 8,698 rather than 8,707), so running `counted_lines` over the uncommitted edits requires patching `judge.judge.show` in-process for the two changed paths. This did not prevent the check.
- Command: git show 400e3edf:judge/judge.py | sed -n '52,62p;117,122p'

F3 [NOTE] this request, paragraphs 2-4 and Questions 1 and 6
- Text: paragraphs 2-3 (naming three pre-reads, the adviser's pass, and the mend after the other reader's two findings), paragraph 4 ("The record at `400e3edf`"), and Questions 1 and 6.
- What is wrong: "The record at `400e3edf`" lists `transcripts/sessions/fix.md` and `transcripts/sessions/README.md` (line 74) while omitting `transcripts/sessions/pins.md`, `build.md`, `fix-reviewer.md`, the other templates under `transcripts/sessions/`, and `transcripts/runner/counsel-courier.md`, even though T lines 19-22 and 34 make direct factual claims about them (including F1). Paragraphs 2-3 also prime the reader with four prior passes and a mended peer read, and Questions 1 and 6 supply T's own mutant cases and target numbers (8,698, 9, 311).
- Command: git ls-tree --name-only 400e3edf transcripts/sessions/ transcripts/runner/

Questions

1. Applied T's points 1-4 in a detached scratch worktree at 400e3edf; git rev-parse 400e3edf:tools/jack and 400e3edf:tests/test_jack.py gave 80330592c055f8d93b199fb2d78edd91f49b7ea2 and 0ea98cbb4e060d5d5c752e5a9505725c1223cdf1 (acceptance (i)), git hash-object on the edited files gave e522e3583eedab1be9856494dea8dc5ea155b020 and c712d72fe2affdbf8a837d23a1b5fec96f87d595 (acceptance (ii)) with no instruction admitting two readings, python3 -m unittest tests.test_jack passed there with 51 tests against 50 at 400e3edf, inspection of test_proposal_runs_no_check and the_check confirmed it fails both if v_proposal runs the_check and refuses (self.admitted fails) and if it runs the_check and ignores the result (tempfile.mkstemp in CHECK_RECORDS makes os.listdir(records) non-empty), and test_check_names_the_first_failure_in_its_order and test_push_refusals still hold v_push's check: held.
2. Ran git grep -n for 'the_check', 'the check fails', '"proposal"', "'proposal'", 'tools/jack' and 'v_proposal' at 400e3edf across tests/, pins/, tools/, judge/, harness/, sim/ and .github/ and read the hits: no other caller, test or pin in jack depends on v_proposal running the check: held.
3. Read tools/jack (CHECK, the_check, v_proposal, passed, admitted, v_merge, v_push), .github/workflows/tests.yml, .github/workflows/judge.yml, RUNBOOK.md (jack proposal, jack merge), 400e3edf:log.jsonl (seqs 8250 and 10643), transcripts/runner/counsel-courier.md and all 32 templates under transcripts/sessions/ at 400e3edf: nothing the local run guards from reaching main is left unguarded (tests.yml runs unittest, count_kernel.py and pins/run.py plus selfcheck and diff sample, and v_merge's admitted/passed requires SUCCESS of judge and tests on both the proposal head and the merge-entry head), and 9 templates call jack proposal without naming unittest, except that T lines 19 and 21 misstate pins.md (F1): did not hold (F1).
4. Ran git diff 400e3edf b002d4198b3707137bae630c4086fbb410b74770 -- RUNBOOK.md, git diff --stat 400e3edf b002d4198b3707137bae630c4086fbb410b74770, and searched b002d4198b3707137bae630c4086fbb410b74770:RUNBOOK.md whole: only RUNBOOK.md and T changed on the branch, each of the three changed RUNBOOK passages is true before and after the fix merges, and no other sentence in RUNBOOK.md says or implies that the proposal verb checks: held.
5. Read 400e3edf:transcripts/RECUT-C2-20261206.md (whole, including lines 18, 42, 62, 65, 66) and T line 30: the re-cut's own words (line 18 forbidding anything "else of C2" before L1's exit while carving out seq 7615, and line 62 leaving "the replay's cost" to the second text) admit differing readings rather than unambiguously forbidding this tools/jack fix, and T line 30 rests on no reading of the re-cut but settles the point in terms for the sovereign's grant whether or not the re-cut's grant has entered: held.
6. Ran judge.judge.counted_lines at 400e3edf (and d59de40a8) over judge/scope.json's counted prefixes against cap 9,100, ran it with judge.show supplying the two edited scratch files, and read 400e3edf:log.jsonl line 7616 (seq 7615): 400e3edf has 8,698 counted lines (402 free, less 82 reserved at seq 7615 = 320), the scratch tree has 8,707 (+10 in tests/test_jack.py, -1 in tools/jack = +9), leaving 311: held.
7. Checked this request against 400e3edf's files and judge/judge.py: found the commit-nothing vs scratch-head contradiction for judge.judge.counted_lines (F2) and the omitted session/courier files and leading framing (F3): noted (F2, F3).

What was not checked

- Private runner files in renavondata/opencode-runner at e0fef14f (.github/workflows/herald.yml, .github/workflows/repropose.yml, .github/scripts/repropose.py, .github/scripts/counsel-sign.py), taken as unchecked per this request.
- ADVISER.md entries 635, 636, 651, 652 and 653 (not in 400e3edf, origin/main or counsel/fix-proposal-check-20261207), and the off-log runner session timings and cancellations for streams 285, 286 and 288 and the 900-second timeout on forecast 8250 (checked on 400e3edf:log.jsonl only that seq 8250 had resolves_by 2026-12-07T00:00:00Z and was resolved late at seq 10643, ts 2026-12-07T01:20:32Z).
- GitHub's live branch-protection / ruleset settings on main (cited at T line 18 and RUNBOOK jack merge).
- Full test discovery outside tests.test_jack (python3 -m unittest discover -s tests -t ., T's 319 count), python3 pins/run.py (acceptance (iv) and T line 84's pin counts), python3 tools/count_kernel.py, and any evaluator run as a program, all forbidden by this request; and live execution of T line 84's three mutant edits under unittest (verified by code inspection of tools/jack and tests/test_jack.py).

---

## Third read: `openai/gpt-6.1-sol`, runner issue #1690

VERDICT: PASS
Reader: openai/gpt-6.1-sol
origin/main read: `a0d80b6f4cdbedc29a2e1c10a99391e42eea9e4a`

**Identity and scope:** Fetched the two requested branches. Counsel’s ref matched `e3938d193c2dd5335075f75fd082e41588b1d625`. The text’s SHA-256 matched `fb30ba69039bbf07643600699ddcd8d418e2711120421cf69283bdc781084ccb`. The diff changes only lines 19 and 21 of `transcripts/FIX-20261207-proposal-check.md`.

- **Q1 — NOTE: No finding.** Lines 19 and 21 correctly distinguish the three templates that require unit tests and pins on the completed work from `pins.md`. At `400e3edf`, `build.md:15` requires both before work leaves; `fix.md:23–25,36` and `fix-reviewer.md:23–25,36` require both after changes, including after a merge. `pins.md:11` requires both **before writing**, while line 17 requires results for the written pins, without requiring another unit-test run. This distinction matters: `tests/test_pins.py:23–50` checks registry properties and mutant find-string uniqueness against the current tree. Ran: `git show 400e3edf:<path>` for all five requested sources, and `git grep -n` for the cited passages and target lines.

- **Q2 — NOTE: No finding.** The two-line change creates no contradiction elsewhere in the text. The opening discussion describes the existing proposal verb’s checks; the revised passage describes coverage after their removal. Line 19’s opening generalization is qualified within that same paragraph. Ran: `git diff b002d4198b3707137bae630c4086fbb410b74770 e3938d193c2dd5335075f75fd082e41588b1d625` and `git show e3938d193c2dd5335075f75fd082e41588b1d625:transcripts/FIX-20261207-proposal-check.md`.

- **Q3 — NOTE: No substantive error found in the request.** “Mended” presupposes a successful correction; I treated that as framing and checked the sources independently. Ran: the requested `git fetch`, `git rev-parse origin/counsel/fix-proposal-check-20261207 origin/main`, `git diff --name-only` for the specified commits, and the target `git show` piped to `sha256sum`.

**Not checked:** Earlier reader sessions or runner issues, private-runner sources, independent truth of the text’s other historical or implementation claims, or executable behavior. Ran no `tools/jack` verb, test, pin or evaluator. Created no scratch files; made no edits, commits, pushes or proposals.

---

## Third read: `google/gemini-4-carbon`, runner issue #1691

VERDICT: PASS
Reader: google/gemini-4-carbon; `origin/main` read at `a0d80b6f4cdbedc29a2e1c10a99391e42eea9e4a` (sources also read at `400e3edf392e6fca5c7d43052491115999ac4a98`, where all checked source files are byte-identical to `origin/main`)

### Findings

No BLOCK and no FIX. Three NOTE findings:

- **NOTE 1** — Text: `transcripts/FIX-20261207-proposal-check.md`, line 21 (`"`pins.md` has it run them before it writes, and reports its pins' results."`).
  What is wrong: `reports` is inflected as a finite third-person verb coordinated with `has` (making `` `pins.md` `` its grammatical subject), rather than bare `report` coordinated with `run` under `has it` (the session); `transcripts/sessions/pins.md` line 17 instructs the session, not the template, to report each written pin's results. The intended meaning is clear in context.
  Command: `git grep -n "reports its pins' results" e3938d193c2dd5335075f75fd082e41588b1d625 -- transcripts/FIX-20261207-proposal-check.md && git grep -n "^Report," 400e3edf -- transcripts/sessions/pins.md`

- **NOTE 2** — Text: `transcripts/FIX-20261207-proposal-check.md`, lines 19 and 21 (`"it runs the unit tests before the session writes its pins (`transcripts/sessions/pins.md` line 11), and only the pins after"` and `"`pins.md` has it run them before it writes, and reports its pins' results."`).
  What is wrong: Two conditions in `transcripts/sessions/pins.md` narrow `pins.md`'s runs even further on a proposing session (reinforcing rather than understating what is given up): (a) `pins.md` line 11 frames its pre-write `unittest` and `pins/run.py` run under `Before the window opens ... merge into your worktree ... Then ... on the merged tree before you write`, whereas `pins.md` line 15 calls `tools/jack proposal` only `On opened` (when pre-build `builder-<window>-<part>` branches are not merged into a reviewer proposal under `judge/scope.json` line 5); and (b) after writing, `pins.md` line 17 stands under `Report` (after line 15's `proposal` call, with line 9 instructing the session to let an unpassable twin fail) and asks only for `each pin written, with its twins' and mutants' results from python3 pins/run.py` (which `pins/run.py --only`, `pins/run.py` line 156, satisfies without running untouched pins). In either case, `tests/test_pins.py` (registry uniqueness, `EXPECTED`, mutant `find` count and `PartyPins`) does not run after `pins.md` writes, as lines 19 and 21 now disclose.
  Command: `git grep -n "Before the window opens\|Where your work goes\|Report," 400e3edf -- transcripts/sessions/pins.md && git grep -n -e "--only" 400e3edf -- pins/run.py`

- **NOTE 3** — Text: This read request, lines 6, 9, 11–12 and 15 (**What to read**, **Questions** 1, and opening constraints).
  What is wrong: (a) Line 12 lists only `transcripts/sessions/pins.md`, shorthand bare `build.md`, `fix.md`, `fix-reviewer.md`, and `tests/test_pins.py`, and line 15 asks "against those sources, which templates run the unit tests and the pins on the tree they propose" — reading only those four templates would take on trust how the other 26 files under `transcripts/sessions/` behave (checked across all `transcripts/sessions/` at `400e3edf` and `origin/main`: 13 templates call `tools/jack proposal`, and none of the other 9 runs `unittest` or `pins/run.py`). (b) Line 6 says "Read only with `git` commands that read", whereas line 9 orders `git fetch` (which updates remote-tracking refs and `FETCH_HEAD`) and line 11 orders a raw SHA-256 check (`sha256sum`, outside `git`). Neither prevented any check.
  Command: `git grep -n "tools/jack\|unittest\|pins/run.py" 400e3edf -- transcripts/sessions/`

### Questions (what was run)

1. Ran `git grep -n "^" 400e3edf -- transcripts/sessions/pins.md transcripts/sessions/build.md transcripts/sessions/fix.md transcripts/sessions/fix-reviewer.md tests/test_pins.py pins/run.py` and `git grep -n "tools/jack\|unittest\|pins/run.py" 400e3edf -- transcripts/sessions/`: held (with NOTEs 1 and 2) — `fix.md` (lines 23–25, 31–36), `fix-reviewer.md` (lines 23–25, 31–36) and `build.md` (lines 15, 17) run both `python3 -m unittest discover -s tests -t .` and `python3 pins/run.py` on the finished tree before proposing, while `pins.md` names `unittest` and `pins/run.py` only before writing (line 11) and after writing names only `python3 pins/run.py` for reporting its written pins' results (line 17), leaving `tests/test_pins.py` unrun on the pins written.
2. Ran `git diff --name-status b002d4198b3707137bae630c4086fbb410b74770 e3938d193c2dd5335075f75fd082e41588b1d625`, `git diff b002d4198b3707137bae630c4086fbb410b74770 e3938d193c2dd5335075f75fd082e41588b1d625`, `git grep -n "^" e3938d193c2dd5335075f75fd082e41588b1d625 -- transcripts/FIX-20261207-proposal-check.md` (all 84 lines) and `git diff 400e3edf e3938d193c2dd5335075f75fd082e41588b1d625 -- RUNBOOK.md`: held — only lines 19 and 21 of `transcripts/FIX-20261207-proposal-check.md` changed, line 21 still names the four templates that serve as the antecedent of line 22's "Nine other session templates" (and line 19's "the nine templates below"), and no other sentence of the text is made false or contradicted.
3. Ran `git fetch origin main counsel/fix-proposal-check-20261207`, `git rev-parse origin/counsel/fix-proposal-check-20261207 origin/main 400e3edf`, `git show e3938d193c2dd5335075f75fd082e41588b1d625:transcripts/FIX-20261207-proposal-check.md | sha256sum` and `git diff --stat 400e3edf origin/main -- transcripts/sessions/ tests/ pins/ tools/ RUNBOOK.md`: commit `e3938d193c2dd5335075f75fd082e41588b1d625`, single-file diff, and SHA-256 `fb30ba69039bbf07643600699ddcd8d418e2711120421cf69283bdc781084ccb` all match; nothing in the request is false save the narrow source-list / read-command tensions in NOTE 3, which were checked around directly.

### What was not checked

- Ran no `tools/jack` verb, no unit test, no pin (`pins/run.py`), and no evaluator (`judge/`).
- Did not inspect `renavondata/opencode-runner` (including runner issues `#1686` and `#1687`, or `.github/workflows/herald.yml`, `.github/workflows/repropose.yml`, `.github/scripts/repropose.py`, and `.github/scripts/counsel-sign.py` at `e0fef14f`), `origin/adviser/notes` (`ADVISER.md` entries 635, 636, 651, 652, 653), live GitHub Actions runs, or steel's host environment.
- Did not re-verify the unchanged sections of `transcripts/FIX-20261207-proposal-check.md` (such as **The change**'s target blob hashes in **Acceptance** (ii), **Size**'s counted-line arithmetic, or **Counsel's trial**'s test and pin counts) beyond confirming that no unchanged sentence is contradicted or falsified by the mend to lines 19 and 21.
- Worktree `git status --porcelain --untracked-files=all` is empty; no `.read-scratch/` directory was created; nothing was committed, pushed or proposed.
