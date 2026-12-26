<!-- Counsel's text, 26 December 2026. It binds nothing until his `decision grant` names its SHA-256 (A2.10). Read against `main` at `934dee4a`: `tools/runner/herald.sh` sha256 `bd8f2fe371f8c5fb5e13ad40b8cedca02a2071e53342be7ddb9031f220e001a6`, `tests/test_runner_herald.py` sha256 `e9026552d65e53af742ca4621e77110d2fd1339544dff1269c34fbdd1659c369`, `pins/lane.py` sha256 `0d6568b511a555a5ad27dfb6a2e3b22365314e3030559a935d6b6d97db07a822`. -->

# BRIEF-MAINT4-20261226: a re-proposal keeps its place, and a red merge head is tested

## 0. BRIEF-ONERUN-20261226 is withdrawn

`transcripts/BRIEF-ONERUN-20261226-draft.md`, on `main` since #2726, is withdrawn.
- It is not to be granted, and no session builds from `onerun-build.md`, `onerun-read.md` or `onerun-pins.md`.
- Its outside read, runner #2228, failed. Its F3 shows that signing before the checks end would raise a W3 writ on every merge (`tools/clerk.py` lines 44 to 50; `tools/enforcement.json` line 3; ADVISER.md 1229).
- Its test (t1′) and its mutant `red_merge_completed` hold without one run, so they move to §2 here.

## 1. Why

**A re-proposal of a title with no colon loses its place.**
- The herald takes a head's identity as its signed title up to the first colon (`tools/runner/herald.sh` line 172), and a cycle's age from the identity's earliest filing (lines 231 to 254).
- Two writers re-propose, and each adds a suffix:
  - the mechanical re-proposer, ` (re-proposed mechanically: PR #<n> went stale)` (the runner's `repropose.py` line 133);
  - the session that `repropose.yml` files when the mechanical one refuses (its lines 50 to 55), ` (re-proposed: PR #<n> went stale)` (`transcripts/sessions/repropose.md` line 25). 49 titles on `main`'s log carry this form, the latest at seq 13119.
- A title with no colon, such as every `REVIEW-…` proposal's since 13 November, therefore has a new identity at its first re-proposal: the text before the colon inside the suffix. Its age starts again.
- On 26 December the CAP3 review, first filed at 11:36:09Z as #2712, was passed over at 13:54Z for a head filed at 13:45:15Z (ADVISER.md 1227). It merged at 16:59:15Z as #2732.
- BRIEF-CAP line 20 says a re-proposal "keeps its place".
- The place-holding test (`tests/test_runner_herald.py` lines 413 to 416) cannot fail on this. Its closed head was closed that instant, so it holds the line for its own hour whatever the live head's title (ADVISER.md 1233).

**Nothing tests that a red merge head is left unmerged.**
- `herald.sh` line 321 completes a merge only when the merge head's checks are `success,success`.
- With line 321 changed to complete once no check is pending, whatever the checks concluded, all 27 tests of `tests.test_runner_herald` pass on `main` (ADVISER.md 1204 and 1230).

## 2. The rows

| item | branch | party | May change |
|---|---|---|---|
| The identity ignores the re-proposer's suffix; a red merge head is tested | `LANE-20261226-identity` | builder | `tools/runner/herald.sh`, `tests/test_runner_herald.py` |
| Its pin | `LANE-20261226-identity-pins` | reviewer | `pins/lane.py` |

**The first row.**
1. **The identity,** at `herald.sh` line 172. Before the title is cut at its first colon, every trailing suffix of either writer's form, ` (re-proposed mechanically: PR #<digits> went stale)` or ` (re-proposed: PR #<digits> went stale)`, is removed from it, however many there are and in whatever order. Nothing else in `herald.sh` changes.
   - **In place of** BRIEF-CAP line 20's words "the same title up to its first colon", read "the same title, with every trailing re-proposal suffix of either form removed, up to its first colon".
2. **Tests,** in `tests/test_runner_herald.py`. In (i1) and (i2) the first filing is a closed stale head closed 90 minutes before the run (`closed_at`, as line 523 uses it), so that its own hour has lapsed and only the identity can hold its place. A live head filed 30 minutes before, with another title, is ready to merge, and the re-proposal, filed a minute before, is pending.
   - (i1) The first filing's title has no colon. The re-proposal's title is that title with one mechanical suffix, with two, with the session's suffix, with a mechanical suffix and then the session's, and with the session's and then a mechanical one. In each case the re-proposal keeps the first filing's age, and nothing merges. A re-proposal under another title loses it, and the other head merges.
   - (i2) The first filing's title has a colon. The re-proposal keeps its age, with and without a suffix, as today.
   - (t1′) `test_t1_red_merge_head_not_merged`. For a head whose last entry is a `merge` and whose checks are each set of `test_t1_merges_only_admitted` that is not `['success', 'success']`, `gh pr merge` is not called. For `['success', 'success']`, it is.

**The second row,** written by the reviewer once the first row is on `main`, from `transcripts/sessions/maint4-pins.md`.
- `herald_merges_only_admitted` keeps its mutant `unadmitted_merged` byte for byte, and calls (t1′) as well as (t1): `herald_tests("t1_merges_only_admitted", "t1_red_merge_head_not_merged")` (`pins/lane.py` line 15).
- It gains a second mutant, `red_merge_completed`, on `tools/runner/herald.sh`. The line `    if [ "$checks" = "success,success" ]; then` (line 321) becomes `    if [ -n "$checks" ] && [ "${checks#*pending}" = "$checks" ]; then`. (t1′) kills it.
- No pin is added, so `EXPECTED` (`pins/pins.py` line 689) is unchanged.

**Acceptance.**
- **Size.** `herald.sh` is shell, so not counted (`judge/judge.py` lines 111 to 114). Counsel's sketch of the three tests is 24 new lines, 44 when scaled by 1.82; with it and a two-line strip, all 29 tests of `tests.test_runner_herald` pass, and on `main`'s `herald.sh` the five cases of (i1) that keep the title fail by assertion. A strip of one form and then the other fails one of the two mixed cases, whichever order it takes.
  - **Bounds: 45 counted lines for the first row, and 5 for the second.**
- **Room: after CAP3's push.**
  - BRIEF-CAP2's rows' bound leaves 21 lines at 10,347 (BRIEF-CAP3 line 7), and CAP3's table gives 17 of them to MAINT2's row. So both rows wait for CAP3's push.
  - Then their 50 lines come out of CAP3's margin of 289. With the host row's 60 (BRIEF-HOST-PARTIES §3), that leaves 179. CAP3 is not changed for it.

## 3. Its templates

`transcripts/sessions/maint4-build.md`, `maint4-read.md` and `maint4-pins.md` come with this text's proposal, in the form of `onerun-build.md`, `onerun-read.md` and `onerun-pins.md`.
- In each, Q is this text, the rows are §2's, and M is the row's **May change**.
- The build's step 5 pins the three SHA-256s in this text's head. It allows a later change to `herald.sh` or its tests only by `LANE-20261221-herald-current` (BRIEF-MAINT2's row) or `LANE-20261226-host-parties`, after whose merge the builder merges `main` first. It reads which row made a change from `git log --first-parent --format=%s`, whose subjects on `main` are the pull requests' merges and name their branches.
- Each template checks that CAP3's push is on `main` (`judge/scope.json`'s `cap` is 13010) before anything is written.

## 4. The order

1. This text lands with its templates. It takes no outside read, under the reversible re-cut's §3. The row's code takes its read by another family.
2. His grant of this text is one entry, in whichever sitting comes next.
3. After CAP3's push and his grant, counsel files the first row's build, its read and the build again to propose. Once that row is on `main`, counsel files the pin's session.
