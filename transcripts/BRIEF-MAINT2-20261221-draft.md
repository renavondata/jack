<!-- Counsel's text, 21 December 2026. It binds nothing until his `decision grant` names its SHA-256 (A2.10). Read against `main` at `1e1e059d`: `tools/runner/herald.sh` sha256 `bd8f2fe371f8c5fb5e13ad40b8cedca02a2071e53342be7ddb9031f220e001a6`, `tests/test_runner_herald.py` sha256 `e9026552d65e53af742ca4621e77110d2fd1339544dff1269c34fbdd1659c369`. Both hashes are unchanged at `4be3b059`. -->

# The herald reads "current" only where it can matter, and two template wordings

## 1. Why

**The herald row** (BRIEF-MAINT-20261220, #2423, on `main` since 09:02Z on 21 December) made each herald run read every listed head's `log.jsonl`, to test whether it is current (`herald.sh` line 223). That includes some 1,800 merged and closed heads.
- Its cold read flagged the cost (runner #2076, F1, NOTE).
- On the runner it is measured (ADVISER.md 1119): from 07:00Z to 09:02Z, 62 runs, with a median successful run of 54 s; after 09:02Z, successful runs took 2 min 22 s to 4 min 4 s.

**The read matters only for a head with an open resolution.** `due` (lines 224–225) counts a `t` only for a forecast in `resolutions` that `main` has not resolved. For any other head `due` is infinity, whatever "current" is. So for such a head, reading its log changes nothing.

## 2. The row

| item | branch | party | May change |
|---|---|---|---|
| The herald reads "current" only for a head with an open resolution | `LANE-20261221-herald-current` | builder | `tools/runner/herald.sh`, `tests/test_runner_herald.py` |

**The row.**
- **In the loop that builds `records`** (lines 215–227), `current` is read only if some `(forecast, t, r)` in `resolutions` has `forecast not in resolved`. Otherwise it is not read, and `due` is infinity, as now.
- **Nothing else in `herald.sh` changes:** `facts`, the cache, `deadline`, the queue and its order.
- **The test,** in `tests/test_runner_herald.py`. It uses a head none of whose resolutions is open, and whose `log.jsonl` cannot be read once its facts are cached.
  - Today line 223 raises for that head, and it is skipped ("Skipping invalid/unavailable PR #n" on stderr). With the row it is kept.
  - The test fails against `main`'s `herald.sh` and passes against the row's.
  - It is at most 12 lines.
  - `run_case` may change by at most 5 lines, to return stderr or make the head unreadable after its first run. It may change nothing else.
  - The test's name says what it shows.

**Acceptance.**
- **Size.** `judge.judge.counted_lines` at the head is within the cap and BRIEF-CAP2's rows' bound (10,368). At `4be3b059`, `main` counts 10,347, so 21 lines are left. The row adds at most 17, all in `tests/`, since `herald.sh` is not a Python file and is not counted.
- **Speed.** After the merge, the herald's median successful run over its first 30 runs returns to within 30 s of the 54 s measured before 09:02Z on 21 December. That is checked from the runs' times, not by any act on steel. If it does not, counsel says so in the next text; it is not a failure of the row.

## 3. Two template wordings (counsel's, no row)

Counsel changes these templates in this text's proposal. They are text, not code.

1. **"If the branch lacks `origin/main`"** becomes "If `git merge-base --is-ancestor origin/main HEAD` exits non-zero (it prints nothing either way; read its exit status)". It appears in:
   - `fix-piece.md` (twice);
   - `fix-piece-pins.md`;
   - `maint-herald-build.md`;
   - `scan-pins-build.md`.
   Why: runner #2080 read the empty output as success, skipped the merge, and was refused by `tools/jack proposal` (ADVISER.md 1118).
2. **`maint-read.md`** (runner #2076, F2, NOTE):
   - the reader re-runs B's check (a) as well as (b) to (g);
   - its "Before anything else" gains B's step 5, the SHA-256s Q was read against.

This text's own templates, `maint2-herald-build.md` and `maint2-read.md`, are `maint-herald-build.md` and `maint-read.md` with Q, the branch, the row's words and the title changed, and the two wordings above in them.

## 4. The order

1. This text lands, with its templates. It takes no outside read (the reversible re-cut, §3).
   - This differs from MAINT and the scan-pins text, which each took one by their own §4, and whose reads each found faults. The law never asked for those reads, and the row's code keeps its read by another family.
2. His grant paste enters his grant of this text, and nothing more.
3. Counsel files the build, then the read by another family, then the build again to propose. The writer is `openai/gpt-6.1-sol` and the reader `google/gemini-4-carbon`. The herald merges the proposal like any other.

**Not in this text:**
- the late-writ rule, since the diary's `due.py` is the runner's and moves with L1e, and what a late resolution is worth on `main` is undecided;
- the bound on starvation (ADVISER.md 1113 and 1114);
- the template wording of runners #1988, #2012 (F4), #2017 (F3) and #2029 (F3);
- one run per merge.
