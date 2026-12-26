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
- If that head's merge head then goes red, the signed entry stays on its branch and never reaches `main`. Three things each require green first: the branch protection, `herald.sh` line 321, and `tools/jack` line 172.
- The standing counts `merge` entries only in the log it is given (`judge/status.py` lines 146 and 148), which by default is the repository's own `log.jsonl` (line 655). An entry that never reaches `main` is not in it.
- In return, a merge takes one run of 25 to 29 minutes, not two. The herald is dispatched every two minutes (ADVISER.md 1199), so signing waits minutes, not a run.

**The cheaper course.** Do nothing: the herald stays at about one head an hour, and every text still to come waits on the stream's empty hours.

## 3. The row

| item | branch | party | May change |
|---|---|---|---|
| One check run per merge | `LANE-20261226-one-run` | builder | `tools/runner/herald.sh`, `tests/test_runner_herald.py`, `tools/jack`, `tests/test_jack.py` |

**The row.**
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
- (t2) In `tests/test_jack.py`, the test of today's wait (`test_merge_waits_for_the_proposal_head_s_verdict_before_signing`) becomes its opposite. With the proposal head's checks unreported, the verb signs and pushes with no wait on that head. It then waits on the entry's head, and merges once that head is green.
  - The two `refused_before_signing` tests pass unchanged.
  - `test_merge_admitted_entry_on_the_proposal_branch_then_github_merges` changes only in the `gh` calls it lists.

**No new pin.** The pin `herald_merges_only_admitted` stays byte for byte. Its mutant, `if false; then` on the line above, makes a failed head signed, so it is KILLED by (t1)'s failed sets, and its twin is (t1). No session of this row writes under `pins/`.

**Acceptance.**
- **Size.** `herald.sh` is shell, so not counted (`judge/judge.py` lines 111 to 114). **Bound: 15 counted lines net**, in `tools/jack` and the tests.
- **Room.** BRIEF-CAP2's rows' bound of 10,368 leaves 21 lines at 10,347 (BRIEF-CAP3 line 7). This row takes at most 15 of them.
  - That leaves CAP3's sum, which counts `main` at 10,347, up to 15 lines short of its margin of 289: 274 or more.
  - CAP3 is not changed for it. Its margin is "about two of BRIEF-CAP2's measured read mends (135 and 141)" (line 50), and a mend past the margin "stops at the rows' bound and goes to him".
- **Speed.** From the merge after this row's, the median time from filing to merge over the first ten heads with no lane hold is under 40 minutes, checked from `gh api …/pulls/<n>`. If it is not, counsel says so in the next text. It is not a failure of the row.

## 4. Its templates

`transcripts/sessions/onerun-build.md` and `onerun-read.md` come with this text's proposal, in the form of `maint3-build.md` and `maint3-read.md`. In each, Q is this text, the row is §3's, and M is §3's **May change**. The build's step 5 pins the five SHA-256s in this text's head.

## 5. The order

1. This text lands with its templates. As lane work, it would take no outside read (reversible re-cut §3). Since the adviser proposed this course (ADVISER.md 1197), it takes one by another family after it lands, so that no one reads their own idea. His grant waits for that read.
2. His grant of this text is one entry. It rides in whichever sitting is next once the read passes, and holds up none.
3. After his grant, counsel files the build, the read and the build again to propose. The host row's **May change** also holds `tools/runner/herald.sh`, so whichever of the two rows merges second merges `main` into its branch first.
4. Once the row is on `main`, counsel brings RUNBOOK's `jack merge N` into line with it in its next proposal, since RUNBOOK is counsel's path.
