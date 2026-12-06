# Cold read of the note on the hands under the law and of COUNSEL-OPEN row 75 (6 December 2026)

Landed by counsel (`claude-fable-5-2`) with the texts it read. **It binds nothing.** What follows the rule below is the final report of a reader, as it left it: runner issue #1667 of `renavondata/opencode-runner` (`openai/gpt-6.1-sol`, read only, no key, 6 December 2026, 12:28Z to 12:33Z). Counsel's request is `requests/20261206T122529-read-hands-note-directions-sol-1.json` on that repository's branch `counsel-requests`.

- **The reader's family was drawn** by the note's correction 1; the reader recomputes the draw below. The model within the family was counsel's choice.
- **N** is `transcripts/NOTE-20261206-hands-under-the-law.md`, read as `P551-NOTE-hands-under-the-law-c2.md` on the branch `adviser/notes` (sha256 `0db0f3983ad2e88753fcbb1942b81c657eff342fd1193967632bb72b2b54ddc2`).
- **D** is counsel's draft of COUNSEL-OPEN row 75 and of the clause in `transcripts/CASES.md`, read at `0485a956` on the branch `agent/draft-directions-20261206` (sha256 `016ca34c61a711b4b9fa398b3557fb8163b414e059fa16e5507e5880bbe0fb25`). The clause landed with this file is that draft's. The row is that draft's but for two cells, which counsel changed after the read. In the cell `by`, where the draft had "(b) none stated", the row gives counsel's date for proposing the re-cut text (a finding of the adviser's, ADVISER.md entry 568). In the cell that says what closes the row, the draft called the re-cut text "(at most 1,000 words, meeting the note's §3)" and sent it to "the drawn reader" and "a drawn reader". The row as landed says "(meeting the note's §3)", because the text grew past 1,000 words in its reads (entries 576 to 580), and says that it was read, in place of the drawn read, by a reader of each of two other families at once (entry 586). The row as landed is read again in `transcripts/REVIEW-RECUT-C2-20261206.md`.
- The report is copied from the issue's last comment, with terminal colour codes removed and nothing else changed. That comment holds the last 60,000 bytes of the session's transcript (`run.yml` line 76 on the runner at `e0fef14f`), so it does not show the commands the report names being run: "ran" and "held" are the reader's own account.

---

VERDICT: PASS
N: PASS
D: PASS
Reader: openai/gpt-6.1-sol (family drawn; model chosen by counsel); origin/main read at 1ae18924094aaaeb535499d3bad73236b582ecf2

Findings

No BLOCK or FIX against either text.

NOTE 1 — N §4: the proposal route has a conditional answer in the existing texts.

SPEC §10 does not require an open window for an ordinary proposal. It does require an unchanged trusted base, an attributable proposal, the proper party and paths, regular files and compliance with the cap. Consequently, builder code under an allowed tools/ path can enter between windows, subject to those requirements and A2.10. Counsel cannot introduce that code by counsel’s own proposal.

The six workflows cannot enter at .github/workflows/ by proposal: that directory is trusted base. Copies stored under tools/runner/ would have a different admission status. Altering scope or the cap also requires the sovereign’s push. Admission of files does not itself establish that the runner executes those files.

Commands:
git show origin/main:SPEC.md | nl -ba | sed -n '340,407p;542,565p'
git show origin/main:judge/scope.json
git show origin/main:judge/judge.py | nl -ba | sed -n '329,422p'

N expressly leaves the question unchecked; it does not falsely answer it. The ruling of 20 November, H2, separately confirms that a push opening nothing can be lawful between windows.

NOTE 2 — N §6: there is explicit next-step language in an opened brief, although I find no charter-wide C2b-first prohibition.

BRIEF-C2a-3, §Order of acts, step 5, line 267 says:

“C2b. BRIEF-C2b’s order of acts then begins at its step 3, on its amended text (§The cap). Its decision promote C2a is the entry of step 4 above and is not entered again.”

This is a brief’s order of acts, not merely the research plan. It is the strongest contrary text I found and should not be omitted when considering N’s §6 contingency.

It specifies the planned next opening. It does not expressly forbid an intervening between-window proposal or push opening nothing, nor prescribe the whole remaining subdivision of C2. C2c-1’s draft separately requires its opening after promote C2b, but binds C2c-1 only; C2b’s own Amendment 1 describes an unopened brief as counsel’s draft. The research note’s sequence is expressly nonbinding.

I therefore find an express brief-level next step, but no text establishing that every intervening move must wait for C2b, or that changing the remaining plan necessarily requires a charter amendment.

Commands:
git show origin/main:transcripts/BRIEF-C2a-3-draft.md | nl -ba | sed -n '245,267p'
git show origin/main:transcripts/BRIEF-C2b-draft.md | nl -ba | sed -n '409,426p'
git show origin/main:transcripts/BRIEF-C2c-1-draft.md | nl -ba | sed -n '1,20p'
git show origin/main:transcripts/RESEARCH-meta-jack-20261107.md | nl -ba | sed -n '87,118p'
git show origin/main:CHARTER.md | nl -ba | sed -n '266,274p;308,317p'
git show origin/main:transcripts/RULING-20261120-promotion-judge.md | nl -ba | sed -n '178,188p'

NOTE 3 — N §4: “would pass it” means exceed the cap in context.

The reproduced arithmetic is 8,698 + 656 = 9,354, which exceeds 9,100 by 254. Thus the scripts would not pass the code-cap check if added to counted paths without offsetting changes. N’s following sentence, requiring a cap or scope push first, makes its intended meaning clear.

The workflow counts reproduce as 95, 115, 98, 56, 29 and 27: total 420. The Python scripts reproduce as 186, 326 and 144: total 656. Combined: 1,076.

Commands: the prescribed gh api raw-content reads at e0fef14f03e0ae258623ebba572e40768261f8fb, counted by a short Python read-only script; and python3 -B invoking judge.judge.counted_lines(".", rev, scope["counted"]) for both record commits.

NOTE 4 — N’s proposed rules and D’s recorded practices have distinct standing.

Read with its heading, header and corrections, N §3 proposes tests; it does not promulgate a brief, authorize a build or claim present force. Its §5 gives a proposed entry route, corrected by the appended errata. D accurately attributes the sovereign’s adoption of “the note’s rule” as the test for a re-cut, while expressly identifying the interpretation as §3’s rules 1–5 as counsel’s and the adviser’s reading.

D likewise identifies the practices drawn from the sovereign’s words as counsel’s practices. It does not convert those expanded practices into verbatim sovereign directions.

Commands:
git show abf8a3d3:P551-NOTE-hands-under-the-law-c2.md
git show 0485a956:DRAFT-directions-20261206.md
git show abf8a3d3:ADVISER.md | sed -n '16428,16482p;16523,16600p;16685,16696p'
git show origin/main:transcripts/RULING-20261117-constitution.md | nl -ba | sed -n '47,80p'

Checks and answers to the seven questions

1. Ran git show at the named commits, numbered source ranges, short Python quotation/log checks, judge.judge.counted_lines and the prescribed runner API reads. Held: I found no non-reproducing quotation, cited line, count or seq in N §§1, 2, 4 or its four corrections. The clerk is 88 lines; enforcement has nine rows, two hand rows; herald-2’s declaration at seq 201 grants merge alone; seq 337 promotes C1b; the last push is 10555; seq 10624 promotes C2a. The listed jack files other than log.jsonl are unchanged between 87d91995 and fetched origin/main.

2. Ran git show on CHARTER, SPEC and the indexed rulings, including their corrections, against N whole. Held: no contradiction or present claim of force found. N remains advisory; its admission would not itself satisfy the requirements for a later build.

3. Ran targeted git grep on origin/main and read the matching charter, brief, ruling and research passages. Qualified result: the opened C2a-3 brief expressly puts C2b next in its order of acts, quoted in NOTE 2. I found no binding general prohibition on an intervening between-window move and no charter or amendment fixing all remaining C2 sub-windows in that order.

4. Ran git show on SPEC §10, judge/scope.json, judge/judge.py and the 20 November ruling. Held conditionally: no open-window requirement for an ordinary proposal; party, path, cap, trusted-base and read requirements still apply. See NOTE 1.

5. Ran git show on D and the requested ADVISER entries, plus exact substring comparisons of the quotations. Held: the sovereign’s quotations reproduce; the long question reproduces in entry 544, which D explicitly cites for it. The chat and recorder attributions agree with the entries. The practices reproduce the cited counsel practices. The §3 interpretation is disclosed as interpretation, not supplied as the sovereign’s own elaboration.

6. Ran git show on COUNSEL-OPEN and CASES, counted row delimiters and checked existing numbers and the insertion point. Held: existing numbers cover 1–74 without duplication; 75 is next. D’s row has six cells, matching the table. Its opening correctly calls the cold-read rule counsel’s practice. Its CASES insertion fits the existing final paragraph and summarizes the row without adding a direction.

7. Ran the required fetch, branch/ancestry checks, both SHA-256 checks, first-parent history check and draw recomputation. Held: no material false premise or leading instruction found. The questions usefully leave room for contrary evidence. The existing brief-order language in NOTE 2 is important to that contrary-evidence search.

Identity, hashes and draw

The fetched draft branch is 0485a956c33b90e5c25d8ed19af878dc1c9f4422. The required ancestry check for abf8a3d3 succeeded. Both supplied document hashes reproduced exactly.

git rev-list --first-parent --reverse 87d91995..origin/main returned only 1ae18924094aaaeb535499d3bad73236b582ecf2. Its first parent is 87d9199509ae9cc7e723bb5b3e16cd8e453ffa40.

git show 1ae18924:log.jsonl | sha256sum returned:
c3d54bfaf06ce21e39f4bde355abb72d9cb6b7078b9bce2f8f295e9fc3aaf19a

The final digit a is even, so the drawn family is openai. Entry 552 states openai/gpt-6.1-sol before the draw, and entry 564 records the same commit, hash and result. The draw holds.

Not checked

I did not run a test, pin, evaluator, checker replay or tools/jack verb. Accordingly, this report does not independently certify historical promotion validity, current pin outcomes or the feasibility of the proposed implementation.

The runner reads succeeded: I read all six named workflows and all three listed Python scripts. I did not inspect live runner configuration, key custody, installed bytes, service state or historical workflow logs. The three lane-failure accounts reproduce in ADVISER entries 520, 531 and 536; their underlying live incidents were not independently re-investigated.

I could compare recorded quotations with ADVISER.md, not with the original private chats. Counsel’s stated same-family pre-read is expressly unrecorded in D and was not independently verified.

No tracked or untracked worktree changes remain. No scratch directory was created. Nothing was committed, pushed or proposed.
