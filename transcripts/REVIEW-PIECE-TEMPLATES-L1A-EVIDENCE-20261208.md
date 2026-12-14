# Outside reads of the piece templates, the text of L1a and the text of the evidence tool (8 December 2026)

Landed by counsel with the texts read. **It binds nothing.** Below the rule are the final reports of the two readers whose reads passed, each as its reader left it, from its last `VERDICT` line to its end, with the runner's closing line.

- **There was no draw.** One reader of each family read, so that counsel chose no family. The texts go on only if both readers pass them.
- **What was read:** T1, `transcripts/sessions/fix-piece.md`, `fix-piece-read.md`, `fix-piece-pins.md` and their README line, at `65716326` on `counsel/piece-templates-20261208`; T2, `transcripts/L1A-20261208-herald.md` at `7d5c26ca` (sha256 `70bb30f1…`); T3, `transcripts/FIX-20261208-evidence-runner.md` at `983a423a` (sha256 `074ad614…`).
- **The reads before these:** the templates' first reads, at `e11164f0`, failed them. Of the second reads at the commits above, #1730 (sol) ended without a report and #1731 (carbon) ended on an error from its model's service.
- **The reads below** are #1734 (`openai/gpt-6.1-sol`) and #1737 (`google/gemini-4-carbon`) of `renavondata/opencode-runner`. Each begins `VERDICT: PASS`, with T1, T2 and T3 each PASS, and no BLOCK and no FIX.
- Counsel changed nothing for their NOTEs, so that the bytes the readers passed are the bytes proposed.

---

## `openai/gpt-6.1-sol`, runner issue #1734

VERDICT: PASS
T1: PASS
T2: PASS
T3: PASS
Reader: openai/gpt-6.1-sol (one of two readers, one of each family)
origin/main read: d5747c799937ab5f00807f887d724b5f289f309d

Findings

No BLOCK or FIX.

N1 [NOTE] T1 — The read gate is procedural, not authenticated evidence of reader identity.
Text: transcripts/sessions/fix-piece.md, lines 25–29: “V passes” checks the review commit’s parent, changed path, verdict, reviewed commit, text hash, trailer and matching Reader model.
These checks reject a misplaced, stale or inconsistently attributed review file. They cannot distinguish a genuine reader’s report from a report written by someone else who supplies matching claims. Provider identity also comes from trailers, not an independently established session identity. This limits what the gate proves; it is consistent with the ruling’s express statement that the code read is enforced by nothing in code.
Commands showing this: git show origin/counsel/piece-templates-20261208:transcripts/sessions/fix-piece.md ; git show origin/main:transcripts/RULING-20261206-pieces.md

N2 [NOTE] T1 — The complete re-proposal path remains unchecked.
Text: transcripts/sessions/fix-piece.md, line 42: “if main moves, the herald re-proposes it.”
The visible template holds the reviewed piece’s bytes and text through its own Propose and Open paths. It delegates subsequent re-proposals to private runner code. I cannot establish that those re-proposals preserve the same restriction. This is an unverified boundary, not evidence that they violate it.
Command showing the delegation: git show origin/counsel/piece-templates-20261208:transcripts/sessions/fix-piece.md

N3 [NOTE] T2/T3 — The stated upper bound is not an assurance that L1a and the evidence tool fit while preserving all 82 reserved lines.
Text: transcripts/L1A-20261208-herald.md, line 52: “Bound: at most 250 counted lines”; transcripts/FIX-20261208-evidence-runner.md, line 145 explicitly gives the combined cost.
After the pending nine-line FIX and T3, 201 unreserved lines remain. L1a’s estimate of 160 leaves 41; its upper bound of 250 would consume 49 of the 82 reserved lines. T3 discloses this accurately. L1a’s “311 remain” is correct for its expressly stated calculation after the pending FIX alone, not after T3 as well.
Commands showing this: git show origin/counsel/l1a-herald-20261208:transcripts/L1A-20261208-herald.md ; git show origin/counsel/evidence-runner-20261208:transcripts/FIX-20261208-evidence-runner.md ; git show origin/main:transcripts/FIX-20261207-proposal-check.md

N4 [NOTE] This request supplies earlier verdicts and family information.
Text: the request’s “What this is” paragraph describes earlier failures and successful pre-reads.
That information can anchor a second reader. I treated it as history, not evidence that any present draft passes. The requested stop conditions, commit identifiers and text hashes were correct.
Command showing the underlying draft changes: git diff origin/main...origin/counsel/piece-templates-20261208

Answers and commands run

1. T1, law: The templates require the sovereign’s hash-specific grant before building. Counsel’s reading of “the code” is fair in the re-cut’s context: line 33 associates the code review with the body and shell, while line 34 separately specifies the pins’ mutant/twin check. It is narrower than an unrestricted reading of those words in H2 alone, but is stated openly in all three templates. I ran git diff origin/main...origin/counsel/piece-templates-20261208 and git show for the whole re-cut, ruling and amendment.

2. T1, gate: No bypass was found within the prescribed builder/reader sequence. The review names P; V adds only its report; permitted subsequent merges must leave M and R unchanged. Thus the piece’s bytes, rather than the literal reviewed commit identifier, are preserved. Open repeats the substantive Propose test and restricts the complete proposal diff. Changed text or piece paths require a mend/new read. Interrupted builds and stopped readers have explicit routing in README. Authenticity and private re-proposals have the limits in N1–N2. I ran the whole T1 diff and read tools/jack lines 27–50 and 84–95 with a line-numbering read-only Python script.

3. T1, mechanics: The builder/reviewer path division matches scope.json; the triple-dot, no-renames path checks match the judge’s merge-base scope check. Pins require explicit registration; L1a names both pins/lane.py and pins/pins.py and orders that registration and the EXPECTED increase. Step selection is ordered, retries are bounded, and unsupported states stop explicitly. I found no automatic loop or ambiguous dispatch requiring a change. I read judge/scope.json, judge/judge.py, pins/pins.py, tests/test_pins.py and main’s fix.md using git show and line-range Python reads.

4. T2: The specification is buildable using its pinned originals. Item 5 faithfully carries the amendment and explicitly states its interpretation of “have not failed.” The amendment hash matches. The checkable scope, key, merge-power and count claims hold; rule 4 is preserved. The install/entry/evidence paragraphs match re-cut lines 32–36, and the unperformed body-hash comparison is disclosed consistently with line 50. The body is 997 whitespace-delimited words excluding the HTML comment. The mend’s counted-line estimate is present: about 50. I ran git show for T2, the amendment, scope.json, the pending FIX and log.jsonl; read the key declarations and seqs 7615 and 10670; and counted T2’s words with a read-only script.

5. T3: The output has the required list-of-objects form, with workflow names and SHA-256 hashes of raw returned bytes. Reads are pinned to one resolved commit, recorded beside the JSON. All acceptance blob IDs match: runner.py 8d105e5e295cce336b3e5ea06b0e22e12bf08f67; its test 12ce0099eb421aa8d7a202cf5ced458987ae2c48; edited evidence.md cdedf90a9bdf736f701e1f667ebbb942fa13f777. The added Python is exactly 47 + 63 = 110 counted lines; the base is 8,698 under the judge’s counting rule. Both literal-block tests passed against the supplied gh stand-in. By inspection, plausible wrong builds—unsorted rows, hashing stripped text, recording paths instead of names, or ignoring a failed read—would fail these tests. No mutants were run. The text accurately limits the evidence to repository bytes, not what a job actually ran. Commands run included git hash-object --stdin and python3 -m unittest discover -s .read-scratch/tree/tests -p test_evidence_runner.py -v.

6. Request: No incorrect required commit, hash, file count or governing citation was found. I performed the exact requested fetch, verified all three branch tips and both SHA-256 values, and read ADVISER.md entries 745–756 in two bounded line ranges. N4 records the leading context.

Not checked

The private runner files, their cited line numbers and line counts, courier grant enforcement, live re-proposal behavior, workflow installation and counsel’s live GitHub trial are unchecked by me. I made no attempt to reach them and ran no gh command.

I ran no tools/jack verb, evaluator, pin, pin runner, whole test suite or mutant. T3’s two tests were the only tests executed. No commits or pushes were made. The scratch directory was removed, and the worktree finished clean.
exit=0

---

## `google/gemini-4-carbon`, runner issue #1737

VERDICT: PASS
T1: PASS
T2: PASS
T3: PASS
Reader: google/gemini-4-carbon (one of two readers, one of each family); origin/main 291d6cab9a1c49f33e4c5603cedc54178b61586e

Findings (most serious first):

F1 [NOTE] T1 (`transcripts/sessions/README.md` line 75; `transcripts/sessions/fix-piece.md` line 9; `transcripts/sessions/fix-piece-read.md` line 9; `transcripts/sessions/fix-piece-pins.md` line 9) — Question 1: All three templates enforce Guy's grant of `transcripts/{BRANCH}.md` at its `origin/main` SHA-256 `T` before any file is built or proposed (`fix-piece.md` lines 13-14, `fix-piece-read.md` line 13, `fix-piece-pins.md` line 13), plus seq 10670's publication grant (`fix-piece.md` line 15). On H2's read requirement (`transcripts/RULING-20261206-pieces.md` line 45, "a reader of another family reads the code before it is proposed"), counsel's reading does narrow the bare words "the code" because `pins/*.py` are executable Python files counted under `judge/scope.json` and `pins/run.py` + `tests/test_pins.py` only check that a mutant's `find` string occurs once and kills while the twin passes, without checking that the pin implements the semantic mutant and twin the piece text specifies rather than a trivial or syntax-breaking edit. However, within jack's constitutional vocabulary (`SPEC.md` lines 381-383 and `judge/scope.json`, separating the builder's code from the reviewer's pins) and the re-cut granted at seq 10670 (`transcripts/RECUT-C2-20261206.md` lines 33-34 and 42, pairing "with the code's review" with item 1's builder proposal of body and shell, checking item 2's pins by mutant kill, and putting the read floor on "The builder's template"), the reading is fair to the granted re-cut and is stated openly in all four files. (Note also that re-cut lines 20, 33 and 42 name only body and shell, not tests; the builder's tests are included in the read via `parties.builder`.) Command: `git show origin/main:transcripts/RECUT-C2-20261206.md | sed -n '20p;32,36p;42p'` and `git show origin/main:transcripts/RULING-20261206-pieces.md | sed -n '45p'`.

F2 [NOTE] T1 (`transcripts/sessions/fix-piece.md` lines 25-36 and 42; `transcripts/sessions/fix-piece-read.md` lines 7 and 32; `transcripts/sessions/repropose.md` lines 11 and 25) — Question 2: Within `fix-piece.md` itself (across Build, Mend, Propose, Open, merges of `origin/main`, and cut-off sessions), no path reaches `tools/jack proposal` without `V passes` holding on the exact tree of `M` and `R` from `P`/`V` and `origin/main:transcripts/{BRANCH}.md` unchanged at `T` (when `origin/main` is merged after `V`, `tools/jack` line 135 records the sync-merge commit SHA in `proposal.body.commit` rather than `V` or `P`, with identical bytes on every path in `M` and `R`). Two limits sit at the boundary of that gate:
(a) Re-proposals after `fix-piece.md` opens the PR (`fix-piece.md` line 42: "Once the proposal is open you are done: if `main` moves, the herald re-proposes it"): in `transcripts/sessions/repropose.md` lines 11 and 25 (private `.github/scripts/repropose.py` unchecked), re-proposal cherry-picks onto `{BRANCH}-r` with new commit SHAs (`R` still naming `Reviewed commit: P`), does not re-check `origin/main:transcripts/{BRANCH}.md` against `R`'s `Text: T`, and aborts only on a cherry-pick conflict—so if a piece text were amended on `main` while its PR is open, or if `main` made a non-overlapping edit to an existing file in `M` (not possible for L1a's new files, possible for L1c's edit to `tools/runner/herald.sh`), `repropose.md` would call `tools/jack proposal` without a new read.
(b) A review file written by someone else: `fix-piece-read.md` runs no `tools/jack` verb and makes no signature with `~/.ssh/jack-reviewer` (`log.jsonl` is untouched), and `judge/judge.py` line 30 reads keys rather than commit trailers (`transcripts/` lies under `parties.builder`). `V passes` (`fix-piece.md` lines 25-29) rejects any non-`reviewer` trailer, model mismatch between `V`'s trailer and `R`'s `Reader:` line, same-family model against `Proposer: builder` trailers in `origin/main..P`, wrong `Reviewed commit:` or `Text:`, or post-`V` edits, but cannot cryptographically detect a forged `Proposer: reviewer <other-provider>/<model>` git commit pushed to `origin/{BRANCH}` by an actor with git push access; `transcripts/RULING-20261206-pieces.md` line 57 and `transcripts/RECUT-C2-20261206.md` line 42 explicitly accept that nothing in code enforces the read.
Command: `git show origin/counsel/piece-templates-20261208:transcripts/sessions/fix-piece.md | sed -n '25,36p;42p'` and `git show origin/main:transcripts/sessions/repropose.md | sed -n '11p;25p'`.

F3 [NOTE] T1 (`transcripts/sessions/fix-piece-pins.md` lines 17 and 19; `transcripts/sessions/fix-piece.md` line 42) — Question 3: The templates use `tools/jack proposal`, `judge/scope.json`'s party paths (`parties.builder` and `parties.reviewer`), and `judge/judge.py` line 412's `--name-only --no-renames` three-dot diff accurately; `Open`, `Propose`, `Mend` and `Build` in `fix-piece.md` lines 32-35 are mutually exclusive on reachable states, malformed states fall cleanly to line 36's stop, and neither the one-retry merge in `Propose` nor `README.md` line 75's session routing loops. Two minor asymmetries:
(a) Unlike `fix-piece.md` lines 32 and 42 (and `fix-reviewer.md` lines 35-36), `fix-piece-pins.md` line 17 (`Open`) does not re-check that `HEAD` changes only `log.jsonl`, that `origin/main...HEAD` touches only the text's `pins/` **May change** paths plus `log.jsonl`, and that `transcripts/{BRANCH}.md` matches `origin/main`, and line 19's post-refusal merge of `origin/main` calls `tools/jack proposal` without re-checking `T` or `cap` (GitHub's `judge` and `tests` still enforce `unattributed_proposal`, `parties.reviewer`, `cap`, and pin kills).
(b) `fix-piece.md` line 42 and `fix-piece-pins.md` line 19 follow `fix.md` line 40 ("If it refuses at its own push, run the two commands it prints"); in `tools/jack` lines 84-95 (`branch_ending`), those two commands are printed both when `git push` fails and when `gh pr list`/`gh pr create` fails after `git push` succeeds, and `gh pr create` must only run if `git push` succeeded.
Command: `git show origin/counsel/piece-templates-20261208:transcripts/sessions/fix-piece-pins.md | sed -n '17,19p'` and `git show origin/main:tools/jack | sed -n '84,95p'`.

F4 [NOTE] T2 (`transcripts/L1A-20261208-herald.md` lines 29, 52 and 66) — Question 4: T2 is buildable as written (given the two private runner files at `e0fef14f03e0ae258623ebba572e40768261f8fb`), item 5 is faithful to `transcripts/RECUT-C2-AMEND-20261208.md` §2 item 1 (line 14) and states counsel's reading of "have not failed" (`line 25`), rule 4 is kept (`lines 43-48`), lines 64-66 match re-cut lines 32-36 and 50, the body without line 1's HTML comment is 997 words (`<= 1,000`), line 52 gives the ~50-line estimate of item 5's mend with its tests and pin (amendment §3, line 26), and all checkable facts hold (`herald-2` and `guy-master` are the sole active keys holding `merge` on `origin/main:log.jsonl`; `counted_lines` on `origin/main` is 8,698 of `cap` 9,100 with 82 kept by seq 7615 and +9 in pending `FIX-20261207-proposal-check.md` line 75 leaving 311). Two notes:
(a) Line 52 gives 311 remaining after `FIX-20261207-proposal-check` and a bound of 250 (estimate 160), while line 66 depends on `transcripts/FIX-20261208-evidence-runner.md` (+110 counted lines), which leaves 201 outside seq 7615's 82 (41 at L1a's 160 estimate); an L1a build of 202-250 lines would still pass `cap` (leaving >= 33) while encroaching on seq 7615's 82-line reserve until a cap push or deletion, as T3 line 145 discloses.
(b) Line 29 lists `GITHUB_REPOSITORY` and `RUNNER_TEMP` set in `tests/test_runner_herald.py` without mentioning `GH_AS_APP` from item 2 (line 18); the test harness will also set `GH_AS_APP` (e.g. pointing to its stub `gh`) so item 2's copy into `$RUNNER_TEMP/bin/gh` succeeds.
Command: `git show origin/counsel/l1a-herald-20261208:transcripts/L1A-20261208-herald.md | sed -n '18p;29p;52p;66p'` and `git show origin/counsel/l1a-herald-20261208:transcripts/L1A-20261208-herald.md | tail -n +2 | wc -w`.

F5 [NOTE] T3 (`transcripts/FIX-20261208-evidence-runner.md` lines 121-131 and 149-154) — Question 5: `tools/evidence/runner.py` writes `transcripts/evidence/runner-<stamp>.json` in the exact `{workflow: name, sha256: hex64}` JSON list form of `transcripts/windows/C2c-1.json` line 81 (`evidence.runner`), alongside `runner-<stamp>.commit` (both covered by `C2c-1.json` line 38's `"transcripts/evidence/runner-"` prefix rule); all four git blob hashes in Acceptance (i)-(ii) (`110be45bff8183ba5d44369cad45127f7fac6b80`, `8d105e5e295cce336b3e5ea06b0e22e12bf08f67`, `12ce0099eb421aa8d7a202cf5ced458987ae2c48`, `cdedf90a9bdf736f701e1f667ebbb942fa13f777`) match literally; `judge.judge.counted_lines` rises by exactly 110 (8,698 to 8,808; 47 + 63); both unit tests pass with the stub `gh`; and lines 11-14 do not overstate what the file shows (explicitly noting it is the evidence builder's unreviewed word of what GitHub serves as the runner's `main`, not what a job ran or fetched). On plausible wrong builds against the two tests alone (if Acceptance (ii)'s blob IDs were absent): besides fetching by `item["name"]` instead of `item["path"]` (noted on line 154), (i) in `test_a_failed_read_writes_nothing` (line 129), `"herald.yml"` (`None`) sorts before `"run.yml"`, failing on the first file fetch rather than after a successful first read, so a wrong build that opened/wrote output after the first file read would still pass; (ii) `run_tool` always passes `"S1"`, leaving the no-arg default UTC `%Y%m%dT%H%M` branch untested; and (iii) both stub workflow bodies are ASCII ending in `\n`, so text newline stripping + `\n` would hash identically. The literal `runner.py` in T3 has none of these faults. Command: `git show origin/counsel/evidence-runner-20261208:transcripts/FIX-20261208-evidence-runner.md | sed -n '46,60p;121,131p;148,150p'`.

F6 [NOTE] This request (paragraphs 2 and 4) — Question 6: Two mild leads in the request (neither kept me from any check):
(a) Paragraph 2's summary that two outside readers already read T1 and T2 (failing L1a for "one omission"; compare `git log -1 7d5c26ca0`, which mends two carbon items `F6` and `F5(a)`), that fresh counsel pre-reads read the mends, and that `RECUT-C2-AMEND-20261208.md` passed both families frames prior vetting before the read (mitigated by "Do not rest on any of this"); also `ADVISER.md` entries 745-756 end at 15:03Z before carbon #1722 reported and before T1/T2's final mend commits.
(b) Question 4 asks "Is the body at most 1,000 words, excluding the HTML comment?", which presupposes `fix-piece.md` line 13's exclusion of a first-line HTML comment (`transcripts/RECUT-C2-20261206.md` line 42 says "at most 1,000 words" without mentioning HTML comments; T2 is 997 words excluding line 1 and 1,026 words including line 1).
Command: `git log -1 --oneline 7d5c26ca0d89ac2ae4bec66ac30f11597e099d18` and `git show origin/counsel/l1a-herald-20261208:transcripts/L1A-20261208-herald.md | wc -w`.

What I ran per question:
Q1: Fetched the requested branches, verified `rev-parse` hashes, read `git diff origin/main...origin/counsel/piece-templates-20261208`, `transcripts/sessions/fix.md`, `transcripts/RECUT-C2-20261206.md`, `transcripts/RULING-20261206-pieces.md`, `SPEC.md` §10.8-10.10, and `log.jsonl` seqs 7615 and 10670 in Python.
Q2: Traced all step predicates (`Open`, `Propose`, `Mend`, `Build`, `V passes`) and git rev/diff semantics across `fix-piece.md`, `fix-piece-read.md`, `transcripts/sessions/repropose.md`, `tools/jack` (`v_proposal`, `v_merge`, `push_read_gate`), and `judge/judge.py` (`commits_of`, `changed_by`, `proposal_checks`).
Q3: Checked `judge/scope.json`, `judge/judge.py` lines 1-200 and 390-441, `tools/jack` lines 1-370, `RUNBOOK.md` lines 1-120, `fix-reviewer.md`, `tools/count_kernel.py`, and ran a Python scan verifying zero double quotes in all backticked commands of T1's three templates.
Q4: Verified T2's sha256 (`70bb30f1...`), read T2 and `origin/counsel/recut-c2-amend-20261208:transcripts/RECUT-C2-AMEND-20261208.md` (sha256 `8a3a5da2...`), read `pins/pins.py`, `pins/run.py`, `tests/test_pins.py` and `transcripts/FIX-20261207-proposal-check.md`, ran `kernel.check` over `log.jsonl` to list all active keys and powers, ran `judge.judge.counted_lines` on `bb53c2fe` and `origin/main`, and checked `wc -w` with and without line 1.
Q5: Verified T3's sha256 (`074ad614...`), read `transcripts/windows/C2c-1.json` and `transcripts/sessions/evidence.md`, extracted T3's two literal code blocks and point 3 edit into a scratch copy under `.read-scratch/tree`, verified `git ls-tree`, `git rev-parse`, `git hash-object` and `judge.judge.counted_lines`, ran `python3 -m unittest discover -s .read-scratch/tree/tests -p 'test_evidence_runner.py' -t .read-scratch/tree -v` (2 tests OK), and removed `.read-scratch/`.
Q6: Read `origin/adviser/notes:ADVISER.md` entries 745 to 756 by line range (`sed -n '21040,21390p'`), checked `git log --oneline` on T1/T2/T3/amendment branches and `transcripts/NOTE-20261206-hands-under-the-law.md`, and verified `test ! -e .read-scratch && git status --porcelain`.

What I did not check:
- All private `renavondata/opencode-runner` files and statements about their contents, line numbers, hashes, triggers, or behaviour at `e0fef14f03e0ae258623ebba572e40768261f8fb` or `main` (`.github/workflows/herald.yml` lines 19, 24-95, 30, 32, 41-46, 78-87, sha256 `ca6f8e73...`; `.github/scripts/gh-as-app` being 21 lines of shell; `run.yml`; `repropose.yml`; `.github/scripts/repropose.py`; `.github/scripts/counsel-act.py` grant gating; `.github/scripts/counsel-sign.py`; `worktree-cleanup.sh`; and the runner workflow count of six) as well as runner issues (#1716, #1719, #1720, #1721, #1722, #1730) and GitHub rulesets.
- Live GitHub / `gh` calls (ran no `gh` command and did not run `tools/evidence/runner.py` against GitHub).
- `pins/run.py`, any pin, the whole unit test suite (including T3's "320 tests" figure), any `tools/jack` verb, or any evaluator run as a program.
exit=0
