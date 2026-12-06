# CASES — an index of the sovereign's rulings, and where the law is

Counsel's index, at `transcripts/CASES.md`. It binds nothing. Rulings since 25 October have a judgment at
`transcripts/RULING-<date>-<slug>.md`, with any corrections appended; the two earlier ones are recorded only in
the charter's text (below). Where this index and a judgment
differ, the judgment governs, and where a judgment and the charter differ, the charter's text stands, since it
changes only by amendment (A2.7). A ruling is the
sovereign's answer to a question of what the charter allows, to be recorded in the charter (A2.10: "questions
of what the charter allows are put to Guy as rulings and recorded here"); until it is, it is listed here.
Rulings are not entries on the log (BRIEF-C2c's draft item 13, on no branch yet, proposes that they become entries); a judgment on
`main` carries counsel's key on its proposal.

## Where the law is, and which governs

- **The record.** The law in force at entry *i* is what entries 0..*i*−1 establish (CHARTER §4; SPEC §7): keys
  and powers, the charter in force, the trusted base in force, the transmuted set. The sovereign's `decision`
  entries are his acts on it (A2.6).
- **The charter**, `CHARTER.md`: the genesis text through A1 (seq 0 hashes it), then A2–A5 (amend seqs 4, 30,
  67, 137); trunk's `CHARTER.md` must hash to the latest `amend`'s `charter` (SPEC §7, §10.2). A1–A3 each
  override "earlier text where they conflict"; A4 overrides §6, and A5 "§6, A3.2 and any brief", where they
  conflict. It changes only by `decision transmute`, then `amend`, with text and entry in one push (A2.7; SPEC
  §10.2, §10.13).
- **Validity: SPEC and the trusted base.** "The checker is the only adjudicator of validity" (§3; A1.1).
  SPEC §§1–9 is the text both checkers implement; a kernel that departs from it is a finding, not a licence.
  SPEC §10 is marked informative; A2.3 lets a brief pre-state the judge's grounds, and records SPEC §10.7–10,
  "adopted on 16 October", as the first. The trusted base changes only by the
  sovereign's `push` naming its digest (A2.6; SPEC §10.1, §10.11), never between an `amend` and its height
  (A2.7). 
- **Windows: the briefs.** A brief pre-states criteria, bounds and review rules, binds its layer only, and "may
  tighten the charter's bounds, never loosen them" (A2.4). Which entries count toward a window is "the brief's
  business (BRIEF-C1.md), not the checker's" (SPEC §7). C1a's brief is `BRIEF-C1.md`; later briefs are
  `transcripts/BRIEF-<window>-draft.md` with their appended amendments. No text says when a brief begins to
  bind (BRIEF-C2b Amendment 1 reads a brief as counsel's draft until the push that opens its window); the charter
  requires a window, α, p₀ and the attack list to be committed before the window opens (§6; A4.2 for p₀), and its
  stated end is the `resolves_by` of the brief's promotion forecast (A5.2), which may not be moved (A5.1) — C2a's
  is read two ways: 2026-11-15T15:04:14Z by BRIEF-C2a's own pre-opening "fourteen days at most" (proposed at
  seq 355, merged at seq 356), which BRIEF-C2a Amendment 1 (seq 368) and `status.py` read as min(V0's
  `resolves_by`, opening + 14 d); and 2026-11-17T12:00:00Z by A5.2's letter ("a brief states no other date",
  applied to a brief's fourteen-day maximum by `REVIEW-C1b-A5.md` F8, which counsel accepted), by BRIEF-C2a's
  "V0's `resolves_by` is the window's end", and by V0's own claim (seq 361: "this forecast's resolves_by, which
  is the window's end"). That question is unruled (correction 5 to the window-fix judgment); counsel takes no act that depends on it before the later instant,
  and recommends no act of another's that depends on it — V0's resolution, the boundary `fix`, the next opening
  push — before that instant; other brief text has been
  amended inside windows (BRIEF-C1b Amendments 1–2; BRIEF-C2a Amendments 1–3).
- **SPEC and a brief are ranked by no text.** They govern different questions (validity; what counts toward a
  window). A conflict between them, or between any two texts the charter does not reconcile, goes to the
  sovereign (A2.10); a builder who finds the specification contradictory enters `spec_conflict` and stops
  (A2.9); a checker disagreement halts and writs the sovereign (§3).
- **Rulings.** A2.10: questions of what the charter allows "are put to Guy as rulings and recorded here". No
  text ranks a ruling before it is recorded. A ruling decides no question of validity and reaches code only
  through its orders, carried out by a proposal or the sovereign's push.
- **Procedure.** `RUNBOOK.md` states what each verb must do, must refuse and may never do; the session prompts
  under `transcripts/sessions/` instruct sessions. Neither is law.

**Not law**, and cited only as such: `LAW.md` (the map CHARTER §9.7 asks for, of the charter's sentences to the
code that enforces them, with counsel's commentary marked); `REVIEW-*.md` (a finding binds as a pin, A2.9; a
read gates a brief where the brief or `jack push --opens` requires it); `REPORT.md` (each window's verdict, and
the precedent cases of its repairs in the charter's sense — §3, §6, §7, A2.1: the witnessed cases from which
primary rules are to enter; none has entered); `COUNSEL-OPEN.md` (counsel's undertakings, whose "Rule" lines
bind counsel alone, and records of the sovereign's directions); wishes (§7: preferences, never scored).

## How a case enters (counsel's practice; no text prescribes it)

The question, the facts on the record, the options, and counsel's recommendation and interest go to the
sovereign; his answer is quoted verbatim, and the judgment records only what he answered. Questions of how to
write and implement the law are counsel's where the law or a ruling already decides them (Guy, 4 November 2026:
"You shouldn't need my decisions for how to write and implement the law, unless there really is no
precedent"); counsel decides them, records the precedent relied on and its probability that the decision stands
on review, and appends the record to the judgment it implements. A builder writes code to a judgment only once
the sovereign has read the text it implements (A2.10). The holding is stated as a predicate decidable from the
log and the tree, with the code and the pin that enforce it, or says that it has none. No judgment, index or brief of
counsel's goes to a pull request before a cold read by a party counsel does not instruct beyond the questions has
passed it, nor before every question it records has its answer (COUNSEL-OPEN row 34). Corrections are appended, never rewritten. Counsel marks a holding displaced when a later
ruling names it, an amendment changes the text it reads, or the change it anticipates lands, and keeps its entry
here; no text says what displaces a ruling.

## Cases in force

### [2026-11-04] window-fix — the fix of a failed window is a decision, not a repair
Judgment: `transcripts/RULING-20261104-window-fix.md` (PR #290), with the corrections appended to it.
- **Question.** A2.6 makes "the fix of a failed window" a `decision`; BRIEF-C1b §Liveness and `tools/status.py`
  type every sovereign `decision fix` as a repair. Which governs the entry that closes a failed window?
- **Answer.** Guy, 4 November 2026: "Good … Let's write our decision clearly including the reasoning so it
  becomes case law" — to counsel's recommendation R1.
- **Holding, as corrected.** A sovereign `decision` of kind `fix` is a decision, not a repair, when and only
  when (1) its `subject` begins with a window's name and `:`; (2) that window reached its stated end with a pre-stated
  criterion unmet and with no `decision promote` closing it — tested, as correction 2 prescribes, by a sufficient condition on criterion 7 alone: no `decision promote`
  naming the window at or before its stated end, and either a `decision veto` naming it at or before that end or
  a `repair` row inside the window in its attributed acts evidence, committed and named in the `fix`'s `subject`
  (for an unruled end, the promotion is read at the later instant and the rest at the earlier); (3) the entry's `ts` is after that end and its `seq` precedes the next window's
  opening `push`; (4) it is the first `fix` naming that window. Every other `fix` is BRIEF-C1b's repair. Where that test is not met, no `fix` names the window until the sovereign has answered whether
  it failed, and a `fix` entered regardless is a repair (correction 2).
- **Reads.** A2.6 against BRIEF-C1b §Liveness; §7 ("the repair is recorded as a precedent case"); A5.1.
  Conditions (1), (3) and (4) are not in A2.6's words. Order 2 puts to the reads of BRIEF-C2a-prime (v6 on `main` since #301, blocked by `REVIEW-C2a-prime-astra.md`; v7 to follow) whether R1 admits a re-typing route of the kind §12 warns against.
- **Enforced by.** `tools/status.py` `item_process` and pin `window_fix_is_decision` — **not built**. Lands as
  part of C2a-prime's opening push, in force from that push and not retroactive (correction 6), if that brief
  exempts it from its refusals, else the question goes
  to the sovereign (correction 3). Until it lands `status.py` types every `fix` as a repair, and an item finalised
  before it lands keeps that typing (correction 6).
- **Not decided.** A distinct kind for the boundary act; rulings as entries; a judge below the sovereign; the
  court's reach outside `renavondata/jack` (BRIEF-C2c's draft items 13 and 14, on no branch yet).

### [2026-11-17] constitution — what a `decision` can do; the last word at a pre-stated gate; the record of a ruling; seq 3432 and A2.1
Judgment: `transcripts/RULING-20261117-constitution.md`.
- **Question.** Four readings asked by `transcripts/QUESTION-20261111-constitution.md` §5 (answers 1, 3, 4 and 6): can a
  `decision` suspend a rule or make a past breach lawful, and what is seq 3432's effect; does a `decision` dispose of a
  reader's finding at a pre-stated gate; where is a ruling recorded and how does it stand against the charter; is
  seq 3432 A2.1's first real case?
- **Answer.** Guy, 17 November 2026: "Then indeed, yes to all 7 questions" — to the paper's seven answers, of which these
  four are readings.
- **Holding.** (H1) A `decision` has the effect the law in force gives its kind, and no other; what else it says is his
  signed statement. Seq 3432 is a valid entry; its clauses "may enter by the opening push" and "are answered by this
  entry" have no effect in law. (H2) No `decision` disposes of a reader's finding, and a gate a brief pre-stated binds
  until its own terms are met; for the openings of C2a-prime and C2b, the gate as pre-stated. (H3) A ruling is its
  `RULING-*.md` file, the record of his answer, followed until carried into the charter and yielding to the charter
  meanwhile. (H4) Seq 3432 is not A2.1's first real case: he does not want it refused.
- **Reads.** A2.1, A2.4, A2.6, A2.7, A2.10; §3 (change); maxims 1 and 4; SPEC §5 and §8 step 9.
- **Enforced by.** No pin of its own, and none of the four is decidable as put. Of H1: SPEC §8 step 9 in both checkers, and
  SPEC §10.11 and §10.13 in the judge. Of H2, in part: `tools/jack` `push_read_gate`, pins `push_without_read_refused`,
  `read_of_this_text`, `read_not_counsels`, which pass on the first accepting review by a principal other than counsel; the rest of
  a brief's gate is kept by hand. H3 and H4: nothing.
- **Not decided.** The paper's directions (into C2c-2's texts, each read by him before any build); its amendment material
  (separate clauses at C2c-3, as counsel read his answer back to him; COUNSEL-OPEN rows 28, 33 and 70); a waiver power;
  the scope of A2.10; whether any gate's terms were met; whether another entry is A2.1's first real case.

### [2026-11-20] promotion-judge — the judge refuses a promotion entered while a pre-stated criterion is unmet; the promotion evaluator moves under `judge/`
Judgment: `transcripts/RULING-20261120-promotion-judge.md`.
- **Question.** Eighteen questions an outside adviser session (no key) put to him in its chat on 20 November 2026, recorded
  verbatim in `ADVISER.md` on the orphan branch `adviser/notes` (entries 9 and 15); the eighteenth was also put by the drafter in
  its own chat.
- **Answer.** In each, the option the adviser recommended; to the drafter's question on the eighteenth: "Yes".
- **Holding.** (H1) A judge ground may enforce A5.1's sentence by his push, with no amendment. (H2) A push that opens nothing is
  lawful between windows, but not inside C2a-prime's window, whose brief refuses a second push. (H3) His read, recorded by a
  `decision grant` naming the hashes of the SPEC §10 paragraph and of the marked rows, satisfies A2.10 for the move. (H4) A2.4
  bars a brief from loosening the charter's bounds, not an earlier brief's. (H5) Of off-log evidence the judge checks presence
  and hash, not truth, and the record labels it attested; the evaluator must still find the promotion lawful on it.
- **Reads.** A2.3, A2.4, A2.6, A2.7, A2.9, A2.10, A5.1; maxims 2 and 4; SPEC §5 and §10; BRIEF-C2a-prime's refusal list;
  COUNSEL-OPEN rows 33 and 69.
- **Enforced by.** H1 and H5: SPEC §10 item 15 once his push installs it (drafted on `agent/spec-10-promotion`, not yet read
  by him). H2, H3 and H4: nothing.
- **Not decided.** The names and members in the SPEC draft; the replay table's instants and evidence (its range is every
  first-parent commit of `main`); C2c-1's promote verb; the early-end amendment's text, how it reads with the ruling of
  4 November, and whether row 33's procedure applies to it; which of Q4 and Q7 gives way if that amendment's code changes the
  evaluator before the move; the late-report change's code and marked lines.

### [2026-12-06] pieces — the lane's five jobs come into jack's tree as pieces, with no window
Judgment: `transcripts/RULING-20261206-pieces.md`.
- **Question.** May the lane's five jobs (herald, re-proposer, courier, session runner, diary) come in as pieces with no window, where the question he had answered earlier that day said "in small windows"? The judgment gives the question as put.
- **Answer.** Guy, 6 December 2026: "Yes".
- **Holding.** (H1) The five jobs come in as pieces with no window. (H2) For each piece he grants its text before anything is built, and a reader of another family reads the code before it is proposed. (H3) These pieces have no promotion, no veto and no acts table: his grant and his install are the gates. (H4) Nothing in the yes closes C2, which is still promoted at a window. (H5) The pieces are finished when the `runner` row of `tools/enforcement.json` reads `code` with a pin that kills. (H6) He installs each job's shell on the runner.
- **Reads.** A2.10 and A5.2; §7; SPEC §10 items 1 to 10 and 15.
- **Enforced by.** No pin of its own. Nothing in the judge refuses a builder's proposal for want of a window. H2's grant is checked by nothing but the session that builds, and its read of the code and H6's install by nothing in code. H5 is read from `tools/enforcement.json` and a `tests` run on `main`. H3 and H4 state what is absent and what stands.
- **Not decided.** The cap; what follows the pieces, and step 5 of BRIEF-C2a-3's order of acts; whether a job may be several pieces, and one pin or five; what the read of the code must conclude; the size of a piece's text; that the hands' code becomes public; how his install is recorded; the host; how counsel and the adviser come under the same loop; any job not among the five.

## Rulings recorded in the charter's text

Answers of the sovereign that changed the charter, and where each is recorded.
- **[2026-10-14] c0-record** — Guy's decision on counsel's review of PR #1: C0 is the record, with no language
  for primary rules. Part of the genesis text (seq 0 hashes `CHARTER.md` through A1); SPEC §12 item 1; REPORT.md §1 ("Scope change: C0 is the record only").
- **[2026-10-18] c1-opening** — Guy's rulings on the cold reads of C1's brief and counsel's research of that
  day. Recorded as A2 (transmute seq 3, amend seq 4). A2's citation `REVIEW-brief-2.md` is on no branch.
- **[2026-10-25] ledger-first** — `transcripts/RULING-20261025-ledger-first.md`: C1 opens ledger-first, in two
  windows. Recorded as A3 (seqs 28, 30; `transcripts/AMEND-A3.md`); SPEC §12 item 11.

A4 and A5 are counsel's texts, not rulings (seqs 66–67, 136–137; `transcripts/AMEND-A4.md`, `AMEND-A5.md`).

## Directions of the sovereign recorded elsewhere, not indexed as cases

SPEC §10.7–10 as the judge's grounds, adopted on 16 October 2026 (recorded in A2.3);
the budget, `decision` seq 50; COUNSEL-OPEN row 33 (no amendment now; C2a fails at its stated end; C2a-prime
pre-stated; the identity fix first; amendments judged as jack judges everything else) and row 34 (the direction
of 4 November 2026 quoted under "How a case enters"); row 35 (the sovereign's reading of corrections 1–4, and his
direction of the same day on his attention and wall-clock time); row 70 (the directions among his seven answers of 17 November 2026, which bind by the briefs that pre-state them); and row 75 (his directions of 6 December 2026: acting as lawfully as possible from then on; the re-cut of what remains of C2, with the note's rule as its test; not asking the adviser to mark its own homework; waiting until what goes to him is settled; his priority, everything under the law; and his question on a cold reader, with counsel's practice from it).
