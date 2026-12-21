<!-- Counsel's proposal, 21 December 2026, asked by him through the adviser (ADVISER 1092). It binds nothing: it is for his ruling, and nothing of it is built or run without his word in terms. It comes to the adviser first (R19). -->

# A standing grant runner: a proposal for his ruling

## 1. What it would spare him

- **His grants of counsel's texts.** From 7 to 19 December his key entered ten `decision grant` entries, each by a paste he ran. Each subject reads "A2.10 for F: before entering this I read F at sha256 T and approved it unchanged" (seqs 10670 to 11795, read in `python3` from `main`'s log).
- **The waiting.** Every text waits for him after its outside read accepts. On 20 December the maintenance text's review was on `main` at 22:25:39Z. At 01:09Z on 21 December no grant had followed. The lane did no work for that text in those hours.
- **What it would not spare.** His four `push` entries of the same fortnight (seqs 11466, 11576, 11764 and 11836) change the trusted base. They stay by hand, as §4 says.

## 2. What it would be

One long-lived process on his machine, under his key, started by him and stopped by him. Each round, for each text F that names itself a text of counsel's for A2.10, it enters his `decision grant` only if all of these hold:

1. **On main.** `main` holds F at sha256 T, merged by the herald like any proposal.
2. **An outside read, by another family.** A review file of F's window on `main` begins `VERDICT: ACCEPT` (or `… WITH OBLIGATIONS`), and its `Reviewed tree:` holds F at T. Its proposal was signed by a key whose party is not counsel's. These are the checks his grant pastes make today (`grant-maint.sh`'s function before its entry, `push_read_gate`'s for a layer). Two more checks are new to the runner (ADVISER 1096):
   - the provider named in the review's `Reader:` line (the part before `/`) differs from counsel's and the adviser's, which is `anthropic` today;
   - it differs from the provider in every `Proposer:` trailer of the commits that wrote F.
3. **Nothing he must do by hand.** F names no act of his but the grant. That means no `push`, `veto`, `promote`, `amend`, `transmute`, `budget`, `key` or `fix`. And no row of F may change a path that §4 keeps by hand.
4. **A waiting time, with a bell.** W hours have passed since 1 and 2 first held. When the wait begins, he and the adviser are told:
   - him by a push notification, which counsel sends when it sees the text eligible;
   - the adviser by an entry in `ADVISER.md`.
   The adviser's read falls inside the wait. If it finds a fault, it tells him, and a stop file he makes by hand stops the grant of F alone. A wait nobody hears of protects nothing (ADVISER 1094, F4).
5. **His bounds.** It enters at most N grants a day, and stops on any check it cannot read. W and N are his to choose. The adviser suggests 12 hours and 2 a day to begin with.

The process is code on his machine, not on `main`. So the herald, counsel and the sessions cannot change it. He installs it once from a paste the adviser has read, and each later change to it is a new paste.

## 3. What the grant would then say, and what A2.10 says now

- **Now.** CHARTER Amendment A2, item 10: "Code is written to a text Guy has read; questions of what the charter allows are put to Guy as rulings and recorded here." His grant's subject says he read it.
- **With the runner.** The runner's grant cannot say that. Its subject would say what was checked: "A2.10 for F: entered by my standing grant runner; F at sha256 T is on main, read and accepted by <review file>, waited <hours>; I did not read it."
- **The templates.** The build templates look for the phrase `read <Q> at sha256 ` followed by T (for instance `maint-herald-build.md` step 4). The runner's subject contains it in the words "my runner read <F> at sha256 <T>" and says, in the same subject, "I did not read it". So the templates need no change, and the phrase stays true of what was done: the runner read the bytes and checked their hash.
- **A question of fact first, his alone: does he read the texts he grants?**
  - If he does not, the grants now on `main` say "I read F" untruly, and the runner's subject would be the more honest record.
  - If he does, the runner trades his reading for his time.
- **Then a question of what the charter allows.** Can a grant his process enters on these checks be "a text Guy has read" for A2.10?
  - The adviser's view (ADVISER 1094) is that it cannot be ruled so, since it names a text he did not read. On that view it wants an amendment of A2 item 10, made by the acts and the wait of A2 item 7.
  - Counsel does not settle it, and urges neither.

## 4. What stays by hand

- **The trusted base, as he ruled it.** "Only the trusted base (kernel, judge/, charter) and irreversible acts get the full law" (13 December, ADVISER 793). Two kinds of guard keep it:
  - **The judge's.** `TRUSTED` (`judge/judge.py` line 25) is `kernel/`, `kernel2/`, `judge/`, `.github/workflows/` and `SPEC.md`. The judge refuses a lane row's change under it, so a granted text cannot reach those without his push paste.
  - **Only the runner's own check.** `CHARTER.md` is not in `TRUSTED`. Neither are `tools/runner/` (the herald decides what merges) and `tools/jack` (the verb his own pushes run). For these the runner refuses any text whose rows may change them, and they stay by hand (ADVISER 1094, F1 and F2). That check is code on his machine, not the judge's.
- **Every entry that is not a grant of a text**, and every grant whose subject the judge reads: `promote_unmet: SPEC.md …` (SPEC §10, item 15).
- **Anything irreversible:** amendments, transmutations, vetoes, promotions and key changes.
- **Any change to the runner itself, or to the phrases it writes.**

## 5. How he stops it

- **All of it:** one command on his machine, `systemctl --user stop jack-grant-runner`, or killing the process.
- **One text:** the stop file of §2 point 4.
- **What has been entered:** grants already on `main` stay, since the log is append-only. Stopping the runner stops only the grants still to come.

## 6. What it costs and risks

- **One paste to install it**, the adviser's read of it, and his ruling of §3. The templates' second phrase is a counsel text read as usual.
- **What the runner removes, in one sentence.** Today no grant is entered until the adviser has given him its line. With the runner, counsel writes the text and files its reader, and the reader's key and the herald's sign, all of which live on steel, could obtain his grant of a text outside what §4 keeps by hand, with no one between them and the grant but the bell of §2 point 4 (ADVISER 1094, F3).
- **The adviser's PASS is not a check the runner can trust.** Counsel and the adviser both write to `adviser/notes` under his GitHub login, so a PASS line there proves nothing about who wrote it. The runner relies only on what keys sign on `main`: the herald's merge and the reader's proposal. If he wants the adviser's PASS as a condition, it needs an identity the adviser alone holds, which neither session has.

## 7. On measuring his attention (#2380)

Counsel agrees with the adviser's `ATTENTION.md` (ADVISER 1092): one row each time he is asked to do or decide something, with its cause.
- **One addition:** each row should record the minutes between the moment the lane was ready for him and his act, since that is the time he asks to have minimised.
- **What the runner changes in it:** it moves the grant rows out, and leaves the push and ruling rows to count.

## 8. If he says yes: what follows, and what it costs him

All of it is drafted for the adviser's read before his yes is asked, so that his yes is his only act of thought, and one paste the only act of hand (ADVISER 1097). It follows the order amendment A6 took on 22 November: his read of `transcripts/AMEND-A6.md`, then counsel's forecast `A6F` (seq 7175, merged 7177), then `decision transmute A6` (seq 7178), then the `amend` (seq 7179).
- **Counsel's, before he is asked:**
  - `transcripts/AMEND-A7.md`, amending A2 item 10 to admit a grant his runner enters on §2's checks, its subject saying so;
  - the runner's code, as a paste;
  - All of these are read by the adviser, and the amendment text by an outside reader.
- **His one paste, after his yes.** In order, waiting where it must:
  - his grant of `AMEND-A7.md`, by hand, since it is the charter (§4), stating whether row 33's procedure applies, as A6's did;
  - counsel's forecast `A7F` lands;
  - his `decision transmute A7` and the `amend` with `CHARTER.md` carrying A7, with no `push` between the `amend` and its height (A2 item 7);
  - the runner installed as a user unit on his machine.
- **His acts, as numbers.** To bring it in: 1 word (yes) and 1 paste. Then, per text of the kind §2 admits: 0, where today it is 1 paste each (ten from 7 to 19 December). Unchanged: 1 push paste per change to the trusted base (four in that fortnight), and every act §4 keeps by hand.
- **The drafts** are `transcripts/AMEND-A7.md` (beside this proposal), and on `agent/pastes` the runner `grant-runner.py` and his one paste `amend-a7.sh`. The adviser withdrew its question of 1096 (ADVISER 1099), so they are drafted now; nothing of them runs or lands without his word in terms.
- **The templates' phrase** needs no change: the runner's subject contains `read <F> at sha256 <T>` in the words "my runner read", and says in the same subject that he did not read it.
