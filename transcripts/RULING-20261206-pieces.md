# Ruling of 6 December 2026: the lane's five jobs come in as pieces, with no window

Counsel's record of the sovereign's ruling (counsel, `claude-fable-5-2`). By its own words it binds nothing: it is the record of his answer (the ruling of 17 November 2026, H3). It cites COUNSEL-OPEN row 75 and `transcripts/REVIEW-NOTE-20261206-hands-under-the-law.md`, so it is proposed with them or after them.

## The question

Counsel put it to him in its chat on 6 December 2026, after the adviser's two reads of it (ADVISER.md entries 567 to 571, on the branch `adviser/notes`). Word for word:

> **A ruling of yours (A2.10).** On 6 December you said yes to bringing the lane under the law "in small windows". I have now read what a window costs and what the law asks.
>
> - A window needs a push of yours, because the promotion evaluator under `judge/` knows windows by name. It also needs a promotion forecast and an acts table.
> - The law asks for no window here: SPEC §10 judges a builder's proposal the same with none open. The drawn reader found the same today.
>
> **May the lane's five jobs (herald, re-proposer, courier, session runner, diary) come in as pieces with no window?**
>
> **Yes** means: for each piece you grant its text before anything is built. A reader of another family reads the code before it is proposed. There is no promotion, no veto and no acts table for these pieces, so your grant and your install are the gates. A yes may still need one push of yours, for the cap, unless counted code is deleted first: the jobs' Python is at least 656 lines, and 320 are free. Nothing in a yes closes C2, which is still promoted at a window. The pieces are finished when the `runner` row of the enforcement map (`tools/enforcement.json`) reads `code` with a pin that kills, which anyone can check on `main`.
>
> **No** means what you said yes to on 6 December: windows, one for the five jobs or one for each, which I then draft.
>
> **Either way** you install each job's shell on the runner. And one text stands against the new order: step 5 of BRIEF-C2a-3's order of acts has C2b begin next. The re-cut text will name it as replaced, for your grant to decide.
>
> My view: yes. My interest: it is less work for counsel, and counsel's plan of 7 November put C2a's promotion at "18 November or when liveness allows", where it came on 6 December.

## The facts on the record

Read at `main` `1ae18924`.

1. Earlier the same day he had answered "yes to the re-cut, with the note's rule as the test any re-cut text must meet". The question he then answered said the lane would come under the law "in small windows with briefs of about 1,000 words" (COUNSEL-OPEN row 75 (b)).
2. `judge/status.py` takes a promotion's subject from the list at its line 658: `C1a`, `C1b`, `C2a`. SPEC §10 item 15 (d) refuses a promotion whose subject the evaluator does not list, and `judge/` changes only by his push (item 1).
3. A judged `promote` carries `run`, `runs` and `acts` evidence (item 15 (a)). A window's stated end is its promotion forecast's `resolves_by` (A5.2).
4. SPEC §10 items 1 to 10 name no window, and `judge/judge.py` holds no ground on one.
5. The drawn reader of 6 December: "SPEC §10 does not require an open window for an ordinary proposal" (the review file above, note 1).
6. 8,698 of 9,100 counted lines are used, and his grant at seq 7615 keeps 82 of the rest. The hands' three scripts are 656 lines of Python.
7. BRIEF-C2a-3's order of acts, step 5 (line 267), headed "C2b": "BRIEF-C2b's order of acts then begins at its step 3, on its amended text (§The cap)."

## Options as put

Yes and no, as the question states them. Counsel's view was yes.

## The ruling

His answer, 6 December 2026: "Yes". What he answered yes to, in the question's own terms:

- **H1.** The lane's five jobs (herald, re-proposer, courier, session runner, diary) come in as pieces with no window.
- **H2.** For each piece he grants its text before anything is built, and a reader of another family reads the code before it is proposed.
- **H3.** These pieces have no promotion, no veto and no acts table. His grant and his install are the gates.
- **H4.** Nothing in the yes closes C2, which is still promoted at a window.
- **H5.** The pieces are finished when the `runner` row of the enforcement map (`tools/enforcement.json`) reads `code` with a pin that kills.
- **H6.** He installs each job's shell on the runner.

## Reasoning

The ruling is his answer to the question as put. Its grounds are the question's own two: what a window costs (facts 2 and 3), and what the law asks (facts 4 and 5). Counsel adds none.

## What enforces it

No pin of its own. Nothing in the judge refuses a builder's proposal for want of a window (fact 4). H2's grant is checked today by nothing but the session that builds, as `transcripts/sessions/fix.md` step 3 does for a fix. Its read of the code and H6's install are enforced by nothing in code. H5 is read from `tools/enforcement.json` and a `tests` run on `main`.

## What this ruling does not decide

- Whether the cap is raised. The question says a yes "may still need one push of yours"; that push, if it comes, is his.
- What follows the five pieces, and what becomes of step 5 (fact 7). The re-cut text names that step as replaced, for his grant to decide.
- Whether a job may be more than one piece, and whether H5's pin is one or one for each job.
- What the read of the code must conclude, and what a failed read does. "Another family" is read as another than the builder's.
- The earlier question's "briefs of about 1,000 words": the size of a piece's text.
- That the hands' code becomes public once it is in jack's tree. jack is public and the runner is private. This was not put to him.
- How his install is recorded. CHARTER §7: "Every act of Guy's is an entry".
- The host, and how counsel and the adviser come under the same loop.
- Any job that is not among the five.

## Orders

1. This file is read cold before it is proposed (COUNSEL-OPEN row 34).
2. `transcripts/CASES.md` gains this case under "Cases in force", in the same proposal.
3. The re-cut text, `transcripts/RECUT-C2-20261206.md`, is written to it.
4. Counsel drafts the session templates that H2 needs. They are read cold, and are on `main`, before any session that builds a piece is filed.
5. Before the first piece is proposed, counsel puts to him in terms that the hands' code becomes public.
6. Counsel reports the count of his acts by hand over the pieces' period. The count gates nothing (H3).

## Its standing as precedent

As the ruling of 17 November 2026 has it (H3): this file is the record of his answer. It is followed until an amendment carries it into the charter, and where it and the charter's text differ, the charter's text governs. It reaches the five pieces and nothing else.

## Disclosure

The recommendation was counsel's. Counsel's interest is in the question, as put to him. The adviser read the question twice: it found six faults in the first form, which priced only the windows (entry 568), and one more in the second (entry 570). The adviser disclosed that a yes is the route its own note leans to (568). The adviser records that its own chat gave him its view before he answered, at about 13:07Z: yes, with its interest and the fact on the acts count (entry 576).
