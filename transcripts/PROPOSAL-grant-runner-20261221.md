<!-- Counsel's proposal, 21 December 2026, asked by him through the adviser (ADVISER 1092). It binds nothing: it is for his ruling, and nothing of it is built or run without his word in terms. It comes to the adviser first (R19). -->

# A standing grant runner: a proposal for his ruling

## 1. What it would spare him

- **His grants of counsel's texts.** From 7 to 19 December his key entered ten `decision grant` entries, each by a paste he ran. Each subject reads "A2.10 for F: before entering this I read F at sha256 T and approved it unchanged" (seqs 10670 to 11795, read in `python3` from `main`'s log).
- **The waiting.** Every text waits for him after its outside read accepts. On 20 December the maintenance text's review was on `main` at 22:25:39Z. At 01:09Z on 21 December no grant had followed. The lane did no work for that text in those hours.
- **What it would not spare.** His four `push` entries of the same fortnight (seqs 11466, 11576, 11764 and 11836) change the trusted base. They stay by hand, as §4 says.

## 2. What it would be

One long-lived process on his machine, under his key, started by him and stopped by him. Each round, for each text F that names itself a text of counsel's for A2.10, it enters his `decision grant` only if all of these hold:

1. **On main.** `main` holds F at sha256 T, merged by the herald like any proposal.
2. **An outside read.** A review file of F's window on `main` begins `VERDICT: ACCEPT` (or `… WITH OBLIGATIONS`), and its `Reviewed tree:` holds F at T. Its proposal was signed by a key whose party is not counsel's. These are the checks his grant pastes make today (`grant-maint.sh`'s function before its entry, `push_read_gate`'s for a layer).
3. **Nothing he must do by hand.** F names no act of his but the grant. That means no `push`, `veto`, `promote`, `amend`, `transmute`, `budget`, `key` or `fix`, and no change under the trusted base (§4).
4. **A waiting time.** Some hours have passed since 1 and 2 first held, the number his to choose. In that time a file he creates by hand stops the grant of F alone.
5. **His bounds.** It enters at most N grants a day, N his to choose, and stops on any check it cannot read.

The process is code on his machine, not on `main`. So the herald, counsel and the sessions cannot change it. He installs it once from a paste the adviser has read, and each later change to it is a new paste.

## 3. What the grant would then say, and what A2.10 says now

- **Now.** CHARTER Amendment A2, item 10: "Code is written to a text Guy has read; questions of what the charter allows are put to Guy as rulings and recorded here." His grant's subject says he read it.
- **With the runner.** The runner's grant cannot say that. Its subject would say what was checked: "A2.10 for F: entered by my standing grant runner; F at sha256 T is on main, read and accepted by <review file>, waited <hours>; I did not read it."
- **The templates.** The build templates look for the phrase `read <Q> at sha256 ` followed by T (for instance `maint-herald-build.md` step 4). They would need a second accepted phrase, `checked <Q> at sha256 `. That change is counsel's, by a text read as usual.
- **So the question for him is one of what the charter allows.** Is a grant his process enters on these checks "a text Guy has read" for A2.10? If yes, it is his ruling, recorded as A2.10 requires. If he thinks it needs an amendment, it takes the amendment path. Counsel does not settle it, and urges neither.

## 4. What stays by hand

- **Every `push`.** These are the trusted base: `kernel/`, `kernel2/`, `judge/`, `.github/workflows/` and `SPEC.md` (`judge/scope.json`'s TRUSTED). The judge already refuses a lane row's change under it, so a granted text cannot reach it without his push paste.
- **Every entry that is not a grant of a text**, and every grant whose subject the judge reads: `promote_unmet: SPEC.md …` (SPEC §10, item 15).
- **Anything irreversible:** amendments, transmutations, vetoes, promotions and key changes.
- **Any change to the runner itself, or to the phrases it writes.**

## 5. How he stops it

- **All of it:** one command on his machine, `systemctl --user stop jack-grant-runner`, or killing the process.
- **One text:** the stop file of §2 point 4.
- **What has been entered:** grants already on `main` stay, since the log is append-only. Stopping the runner stops only the grants still to come.

## 6. What it costs and risks

- **One paste to install it**, the adviser's read of it, and his ruling of §3. The templates' second phrase is a counsel text read as usual.
- **The outside read becomes the only reading.** Today his grant follows the adviser's PASS and the outside read, and he reads neither. With the runner the same two checks stand, but no human looks at the moment of the grant. The waiting time of §2 point 4 is his chance to look.
- **The adviser's PASS is not a check the runner can trust.** Counsel and the adviser both write to `adviser/notes` under his GitHub login, so a PASS line there proves nothing about who wrote it. The runner relies only on what keys sign on `main`: the herald's merge and the reader's proposal. If he wants the adviser's PASS as a condition, it needs an identity the adviser alone holds, which neither session has.

## 7. On measuring his attention (#2380)

Counsel agrees with the adviser's `ATTENTION.md` (ADVISER 1092): one row each time he is asked to do or decide something, with its cause.
- **One addition:** each row should record the minutes between the moment the lane was ready for him and his act, since that is the time he asks to have minimised.
- **What the runner changes in it:** it moves the grant rows out, and leaves the push and ruling rows to count.
