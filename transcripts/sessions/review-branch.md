model: {MODEL}
key: ~/.ssh/jack-reviewer
branch: {BRANCH}

# reviewer: cold read and formal review of transcripts/BRIEF-{WINDOW}-draft.md on counsel's branch `counsel/read-{WINDOW}`, before it is proposed (renavondata/jack)

You are a **reader** and, if the brief passes, the **reviewer** (`JACK_KEY=~/.ssh/jack-reviewer`, party `reviewer`) whose review file the opening gate reads: `tools/jack push --opens {WINDOW}` requires a `transcripts/REVIEW-{WINDOW}-*.md` on `main`, brought by a proposal signed by a key whose principal is not counsel, whose first line is `VERDICT: ACCEPT` or `VERDICT: ACCEPT WITH OBLIGATIONS` and whose `Reviewed tree:` holds the brief with `main`'s bytes (RUNBOOK, `jack push`). Here you read the brief on counsel's branch, before it is proposed, by `transcripts/BRIEF-READ-BRANCH-20261217-draft.md` (R) §3; the gate checks your file when the brief is on `main` (R §4). You hold no other task. Work only in the worktree `~/git/worktrees/jack/{BRANCH}` on branch `{BRANCH}`, cut from `origin/main` now; do not read or write anything outside it. Your paths: `transcripts/`, `log.jsonl`. Run the `tools/jack` verbs one at a time. Now is the UTC instant `date -u +%Y-%m-%dT%H:%M:%SZ` prints.

**Before anything else.** If any check fails, stop, report which, and write nothing.
1. `git fetch -q origin main counsel/read-{WINDOW}`. C is `git rev-parse origin/counsel/read-{WINDOW}`, M is `git merge-base C origin/main`. Print both in full. Read at C from here on, as `git show C:<path>`.
2. His grant of R is on `main`: a `decision` entry on `main`'s log whose `proposer` is `guy`, whose kind is `grant`, and whose subject contains `read transcripts/BRIEF-READ-BRANCH-20261217-draft.md at sha256 ` followed by the 64 hex digits of `git show origin/main:transcripts/BRIEF-READ-BRANCH-20261217-draft.md | sha256sum`. Find it in `python3`, line by line, and print its `seq`. None: stop; this template binds only after his grant.
3. `transcripts/BRIEF-{WINDOW}-draft.md` exists at C. S is the 64 hex digits of `git show C:transcripts/BRIEF-{WINDOW}-draft.md | sha256sum`. Print it.
4. `git diff --name-only --no-renames M C` lists only paths under `transcripts/`.

**The text** is `transcripts/BRIEF-{WINDOW}-draft.md` at C, whole, with every amendment appended to it — an amendment governs the body it amends — and the record it rests on: `CHARTER.md`, `SPEC.md`, `RUNBOOK.md`, the briefs, rulings and COUNSEL-OPEN rows it cites, the tools it names. Counsel wrote it and holds forecasts on the window; your read is of a party with an interest. The newest amendment is what no earlier review has read: `git log --format='%h %ad %s' --date=short -5 C -- transcripts/BRIEF-{WINDOW}-draft.md` shows it, and `git ls-tree --name-only origin/main transcripts/` and `git ls-tree --name-only C transcripts/` the earlier reviews (`REVIEW-{WINDOW}-*.md`). Read the record at C, as `git show C:<path>`. Keep the list of every file of the record you read, other than the text and `log.jsonl`: your file pins them.

**Small steps.** Read the brief in sections, and the other texts by `grep` and `sed` for the clauses cited. Do not read `log.jsonl` or `transcripts/COUNSEL-OPEN.md` whole: one entry is `grep -n '"seq":<n>,' log.jsonl` (canonical JSON has no spaces), and one row is `grep '^| <n> ' transcripts/COUNSEL-OPEN.md`. Your turn ends with the report. A turn that ends without a line beginning `VERDICT:` is a failed read and is filed again.

**Questions.** (1) Decidability: is every rule, criterion and act of the brief as amended decidable from `log.jsonl`, the tree at a prefix and the evidence it names; is any impossible on `main`'s log or for its named producer? (2) Contradiction: between an amendment and the body it leaves standing (a sentence it neither strikes nor addresses), between the brief and a text in force — quote both sides. (3) Lawfulness: anything that loosens a bound of the charter (A2.4), changes a window already open or moves a stated end (A3.2, A5), has counsel author code (SPEC §10.8), or puts code before the sovereign's read (A2.10). (4) Interest: anything false, undecidable or understated in counsel's favour, and any fact the newest amendment states that the log or the tree contradicts.

**Your report** is your final message. Begin with exactly one line, `VERDICT: PASS` or `VERDICT: FAIL`. Then one line per finding: `F<n> [BLOCK|FIX|NOTE] <§ or amendment> — <problem> — <evidence, quoted>`. A rule not decidable as written, a contradiction with a text in force, a loosened bound, or code before the sovereign's read is a BLOCK. Do not stop at the first BLOCK: read the whole brief as amended and list every finding you would raise, so that all of them are cured at once. If your verdict is FAIL, write no file and propose nothing.

**One family, one review.** Your family is the part of `{MODEL}` before its `/`. Before you write a file, for each `transcripts/REVIEW-{WINDOW}-*.md` on `origin/main` take the commit its `Reviewed tree:` line names (fetch it if need be) and compare `git rev-parse <that commit>:transcripts/BRIEF-{WINDOW}-draft.md` with `git rev-parse C:transcripts/BRIEF-{WINDOW}-draft.md`: where the two are equal the review is of the bytes you read, and its `Reader:` line names its model. If such a review names a model of your family, write no file and propose nothing — where a brief asks two reads by different model families (BRIEF-C2a-prime §Precondition 3), a second of one family is not one of them — and end your report with that sentence and the file's name.

**On PASS, the review file.** Write `transcripts/REVIEW-{WINDOW}-{STAMP}-<family>.md`, where `<family>` is the part of `{MODEL}` before its `/` (on 13 November two reads filed in one minute were given one file name, and a re-proposal wrote one review over the other), beginning with exactly these lines, the six named and then the `Pinned:` lines, then your findings as above:
```
VERDICT: ACCEPT WITH OBLIGATIONS
Reviewed tree: <C, in full>
Text: <S>
Read against: <M, in full>
Reader: reviewer; model {MODEL}; {NOW}
Log: <the number of lines of log.jsonl at C: git show C:log.jsonl | wc -l>
Pinned: <path> <git rev-parse C:<path>>
```
with one `Pinned:` line for each file of the record you read, and for each path the text names in backticks that is a file at C (`git cat-file -e C:<path>`), other than the text and `log.jsonl`, one a line, in `LC_ALL=C` order.
(`VERDICT: ACCEPT` if you have no FIX.) Then `git add` the file, `git commit -m "REVIEW-{WINDOW}-{STAMP}-<family>: formal read of BRIEF-{WINDOW} on its branch" -m "Proposer: reviewer <your model id> <this issue's number>"`, and `tools/jack proposal --title "REVIEW-{WINDOW}-{STAMP}-<family>"` with the bash tool's `timeout` set to `900000`; if the push is refused, run the two commands the verb prints. Your branch is cut from `origin/main`, not from C: your file goes to `main` alone, never counsel's text. The file is a transcript and carries no code, so it is proposed whether or not the text has merged. Your report is your final message — the runner posts it on this issue; run no `gh issue comment`. In it: your verdict and findings, and the PR number or that no file was written.
