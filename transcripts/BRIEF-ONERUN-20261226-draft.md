<!-- Counsel's text, 26 December 2026. It binds nothing until his `decision grant` names its SHA-256 (A2.10). Read against `main` at `42a7fefd`: `tools/runner/herald.sh` sha256 `bd8f2fe371f8c5fb5e13ad40b8cedca02a2071e53342be7ddb9031f220e001a6`, `tools/jack` sha256 `8e853d63b88f407b6309de38833a18ef7e88848ab6289fdb20fe719ceb161e07`, `tests/test_runner_herald.py` sha256 `e9026552d65e53af742ca4621e77110d2fd1339544dff1269c34fbdd1659c369`, `tests/test_jack.py` sha256 `ef95b015aa8ab9f7d055402fda87377e5a7c298008f983fcff7997c24cb665ba`, `pins/lane.py` sha256 `0d6568b511a555a5ad27dfb6a2e3b22365314e3030559a935d6b6d97db07a822`. -->

# BRIEF-ONERUN-20261226: one check run per merge

## 1. Why

**The herald merges about one head an hour, and his stream files about one head an hour.**
- Seven heads merged between #2681's filing (03:04Z on 26 December) and #2707's merge (10:53Z). Each took 52 to 62 minutes from filing to merge (`gh api …/pulls/<n>`, `created_at` and `merged_at`).
- The writs are resolved hourly, and each such head goes first in the order (BRIEF-CAP line 20).
- So a head without a due resolution waits for an hour the stream leaves empty. Counsel's three texts of #2707 waited 6 h 24 min over six filings (ADVISER.md 1194).

**Each merge is two check runs back to back.**
- The first is on the proposal's head. The herald waits for it (`tools/runner/herald.sh` lines 343 to 352), and so does the merge verb (`tools/jack` line 167).
- The second is on the head that carries the herald's `merge` entry (line 172). For example, #2699 ran 07:29 to 07:54Z and then 07:58 to 08:23Z, and #2703 ran 08:38 to 09:02Z and then 09:04 to 09:33Z (`…/commits/<sha>/check-runs`).

**GitHub requires only the second run.**
- `main`'s branch protection requires `judge` and `tests`, strict, on the head it merges (`gh api repos/renavondata/jack/branches/main/protection`). That head is the merge head.
- The merge head's tree is the proposal head's plus one line of `log.jsonl` (`git diff --stat 483c0809 2bc351c8`, #2707).
- The judge checks the merge head's whole appended part, the proposal included. Its only branch on `merge` is the `checker` test (`judge/judge.py` lines 400 and 401), and `proposal_checks` runs after it all the same (line 404).

## 2. What he gives up

**Today**, L1A's (t1), which he granted, reads: "a head whose checks are not both success is not merged" (`transcripts/L1A-20261208-herald.md` line 30). Its test, `test_t1_merges_only_admitted`, shows the herald does not call the merge verb on such a head. So the herald's key signs nothing until the proposal head is green. RUNBOOK's `jack merge N` says the same: the verb "waits while `judge` or `tests` is unreported or running, and refuses if either failed".

**After this row**, (t1) reads:
- a head whose checks have failed is not signed and not merged;
- a head whose checks are unreported or running is signed;
- GitHub merges it only once its merge head's `judge` and `tests` are both success.

**The trade, in words.**
- The herald's key will sign a `merge` entry for a head that GitHub has not yet admitted.
- If that head's merge head then goes red, the signed entry stays on its branch and does not reach `main`. Two things in the code stop it:
  - the merge verb's own wait on the head that carries its entry (`tools/jack` line 172), which refuses a failure before its `gh pr merge` (line 173);
  - if the verb has stopped before GitHub merged, the herald's test before it completes the merge (`herald.sh` line 321, then `gh pr merge` at line 323).
  - After this row, a test and a pin hold the second (§3). Today neither does: a herald that completed a merge once both checks had finished, whatever they concluded, passes every test in `tests/test_runner_herald.py` (ADVISER.md 1202).
- The branch protection requires `judge` and `tests` on the head it merges, for anyone but an admin (`enforce_admins` is false). Whether it binds the court App, which completes the merges (`merged_by` on #2703 and #2707), is NOT CHECKED. So this text does not count on it.
- The standing counts `merge` entries only in the log it is given (`judge/status.py` lines 146 and 148), which by default is the repository's own `log.jsonl` (line 655). An entry that never reaches `main` is not in it.
- In return, a merge takes one run of 25 to 29 minutes, not two. The herald is dispatched every two minutes (ADVISER.md 1199), so signing waits minutes, not a run.

**The cheaper course.** Do nothing: the herald stays at about one head an hour, and every text still to come waits on the stream's empty hours.

## 3. The row

| item | branch | party | May change |
|---|---|---|---|
| One check run per merge | `LANE-20261226-one-run` | builder | `tools/runner/herald.sh`, `tests/test_runner_herald.py`, `tools/jack`, `tests/test_jack.py` |
| Its pin | `LANE-20261226-one-run-pins` | reviewer | `pins/lane.py` |

**The first row.**
1. **The herald, at its test of the proposal head's checks** (`herald.sh` lines 343 to 352).
   - The line `  if [ "$checks" != "success,success" ]; then` stays byte for byte. It is the site of the pin's mutant (`pins/lane.py` lines 23 and 24).
   - Inside it, a head whose checks include a failure, a cancellation, a timeout, a startup failure or `action_required` goes on to the next head, as today.
   - Any other head is no longer waited on. It goes on to `lane_held` and the merge verb, as a green head does today.
2. **The merge verb, `v_merge`** (`tools/jack` line 167).
   - In place of the wait on the proposal's head, the verb looks once, without `--watch`. If `judge` or `tests` has already failed there, it refuses as today, before anything is signed. Otherwise it goes on.
   - Its wait on the head that carries its entry (line 172), and GitHub's merge after it, are unchanged.
3. **Nothing else changes:** the order, `waiting`, `lane_held`, the `last = merge` path (lines 309 to 334), `judge/`, `.github/workflows/` and every template.

**Tests.**
- (t1) `test_t1_merges_only_admitted` keeps its name, since the pin calls it (`pins/lane.py` line 15).
  - For checks `[]`, `['success']` and `['success', None]`, the merge verb is called.
  - For each failed set it tests today, the verb is not called.
  - For `['success', 'success']`, the verb is called.
- (t1′) A new test, `test_t1_red_merge_head_not_merged`, in `tests/test_runner_herald.py`. For a head whose last entry is a `merge` and whose checks are each failed set of (t1), `gh pr merge` is not called. For `['success', 'success']` it is.
- (t2) In `tests/test_jack.py`, the test of today's wait (`test_merge_waits_for_the_proposal_head_s_verdict_before_signing`) becomes its opposite. With the proposal head's checks unreported, the verb signs and pushes with no wait on that head. It then waits on the entry's head, and merges once that head is green.
  - The two `refused_before_signing` tests pass unchanged.
  - `test_merge_admitted_entry_on_the_proposal_branch_then_github_merges` changes only in the `gh` calls it lists.

**The second row: its pin,** written by the reviewer once the first row is on `main`, from `transcripts/sessions/onerun-pins.md`.
- The pin `herald_merges_only_admitted` stays, with its mutant `unadmitted_merged` byte for byte. It calls (t1′) as well as (t1): `herald_tests("t1_merges_only_admitted", "t1_red_merge_head_not_merged")` (`pins/lane.py` line 15).
- It gains a second mutant, `red_merge_completed`, on `tools/runner/herald.sh`. It replaces the line `    if [ "$checks" = "success,success" ]; then` (line 321) with `    if [ -n "$checks" ] && [ "${checks#*pending}" = "$checks" ]; then`, which completes the merge once no check is pending, whatever the checks concluded. (t1′) kills it.
- No pin is added, so `EXPECTED` (`pins/pins.py` line 689) is unchanged. No session of the first row writes under `pins/`.

**Acceptance.**
- **Size.** `herald.sh` is shell, so not counted (`judge/judge.py` lines 111 to 114). **Bounds: 15 counted lines net for the first row**, in `tools/jack` and the tests, **and 5 for the second**, in `pins/lane.py`.
- **Room: after CAP3's push, as for MAINT3.**
  - BRIEF-CAP2's rows' bound leaves 21 lines at 10,347 (BRIEF-CAP3 line 7), and CAP3's table already gives 17 of them to MAINT2's row. So this text's rows wait for CAP3's push, and the first row's build is not filed before it.
  - After the push, the two rows' 20 lines come out of CAP3's margin of 289, which leaves 269. CAP3 is not changed for it.
  - That is 7 lines under the two measured read mends that the margin was sized for (line 50, 135 and 141). A mend past the margin "stops at the rows' bound and goes to him".
- **Speed.** From the merge after this row's, the median time from filing to merge over the first ten heads with no lane hold is under 40 minutes, checked from `gh api …/pulls/<n>`. If it is not, counsel says so in the next text. It is not a failure of the row.

## 4. Its templates

`transcripts/sessions/onerun-build.md` and `onerun-read.md`, for the first row, come with this text's proposal, in the form of `maint3-build.md` and `maint3-read.md`. In each, Q is this text, the row is §3's first, and M is its **May change**. The build's step 5 pins the five SHA-256s in this text's head.

`transcripts/sessions/onerun-pins.md`, for the second row, comes with it too, in the form of `fix-piece-pins.md`. It checks his grant of this text and that the first row's read accepted it on `main`, writes §3's pin and nothing else, and proposes it.

The same proposal mends two lines of `maint3-build.md`, as ADVISER.md 1194 and 1202 found:
- its reader is `maint3-read.md`, not `maint-read.md`;
- its check (c) asks that (t4) and (t6) each assert the refusal's reason, not only the refusal.

## 5. The order

1. This text lands with its templates. As lane work, it would take no outside read (reversible re-cut §3). Since the adviser proposed this course (ADVISER.md 1197), it takes one by another family after it lands, so that no one reads their own idea. His grant waits for that read.
2. His grant of this text is one entry. It rides in whichever sitting is next once the read passes, and holds up none.
3. After his grant and CAP3's push, counsel counts the open rows together onto `main` by `git merge-tree` (BRIEF-CAP2 line 50). It then files the first row's build, the read and the build again to propose. Once that row is on `main`, it files the pin's session. The host row's **May change** also holds `tools/runner/herald.sh`, so whichever of the two rows merges second merges `main` into its branch first.
4. Once the row is on `main`, counsel brings RUNBOOK's `jack merge N` into line with it in its next proposal, since RUNBOOK is counsel's path.
