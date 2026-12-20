<!-- Counsel's text, 20 December 2026. It binds nothing until his `decision grant` names its SHA-256 (A2.10). Read against `main` at `d9c7474d`: `tools/runner/herald.sh` sha256 `290ca73c71f1b3e14832a0a5253ea1d748ed964ae4344fba807ca5dbfa8d6e40`, `tests/test_runner_herald.py` sha256 `b788189a3ea5530052c6727ae822198fbdd19ac69118ec268f1c3504a3c8e2d3`, `pins/replay.py` sha256 `10487346e67a4e2c72bf9a89d3c702b4405553e308d8fba561589d194fa99d2a`. -->

# The herald's due rule, and the replay pin's time

## 1. Why

His ruling of 20 December, as the adviser records it (ADVISER.md, the entry after counsel's 1069): the fix to the herald's `due` rule goes into the next maintenance text and not a text of its own. This is that text. It also carries the mend for the slow pin, which is what holds a proposal's run at more than half an hour.

**What "in time" is.**
- `judge/status.py`'s `expire` (lines 114 to 119) settles an open forecast as an `expiry`, with `Y` 0, at the first entry whose `ts` is after its `resolves_by`.
- The kernel refuses a `ts` earlier than the previous entry's (`kernel/check.py` lines 59 and 60). So a resolution is in time exactly when its own `ts` is at most its forecast's `resolves_by`. The time it lands on `main` does not matter.
- On `main`, all 42 resolutions of 19 December (seq 11837 to 11916) are in time by this rule, counted by counsel in `python3`. That includes the six of #2354 and the six of #2360, which merged after the hour their forecasts named. Counsel's 1061 and 1062 said those two "landed after" their deadlines. That was wall-clock time, and it was not lateness by this rule.
- Each merge puts the herald's `merge` entry on `main`, with the `ts` at which the herald appended it (seq 11918, 16:12:04Z, for #2366, which landed at 16:47:07Z). That entry is after any `resolves_by` already past, so it settles every forecast still open whose `resolves_by` it has passed.

**What the rule does now.** `tools/runner/herald.sh` line 224 gives a head the priority `due`: the earliest `resolves_by` among the forecasts it resolves and `main` has not, if that falls in `[now, now + 3600]`. It is wrong both ways.
- **Too short.** At `resolves_by` the head loses its priority, though it is still in time if it merges next. Another head then merges first, and its `merge` entry, signed after `resolves_by`, settles the forecast as an expiry. The head has gone stale, and the herald re-signs its resolution after `resolves_by`, too late.
- **Too long.** A head whose resolution was signed after `resolves_by` keeps the priority until then, though it is late whatever happens.

**The fix.** A head that `main`'s log is a prefix of (current) keeps the priority while its resolution is in time, even once `resolves_by` is past. A head that is not current has its resolution signed again when the herald replaces it, at about `now`, so for it the rule stays as it is now. The adviser's caution, that a writ which will be late anyway would wait longer, holds under this fix. It costs nothing: priority cannot make that writ count.

**The slow pin.**
- A proposal's run waits for its longest job. Pins shard 3 took 35.9 minutes on #2367 and 30.2 on #2368. The next longest were `sample` (18.0 and 23.1) and `judge` (17.9 and 15.1), by the check runs' own start and end times.
- Shard 3 is `names[3::4]` of `pins.PINS` (`.github/workflows/tests.yml` lines 49 to 58). `replay_drift` is the 116th of 118 pins (index 115), so it is in shard 3 (`pins/pins.py` line 1241). The other 28 pins of shard 3 took 113.5 s together when counsel ran them on 19 December. OPINION: `replay_drift` is most of shard 3's time. NOT CHECKED: no one has timed it alone.
- `replay_drift` runs `judge/status.py` once for each of its five rows, one after another (`pins/replay.py` lines 52 to 71), and it does this for its twin and for each of its three mutants.

## 2. The rows

| item | branch | party | May change |
|---|---|---|---|
| A current head stays due while its resolution is in time | `LANE-20261220-herald-due` | builder | `tools/runner/herald.sh`, `tests/test_runner_herald.py` |
| `replay_drift` runs its five rows at once | `LANE-20261220-replay-rows` | reviewer | `pins/replay.py` |

**The herald row.**
- In `facts`, each resolution keeps its own `ts` as an instant, beside its forecast and that forecast's `resolves_by`. The record `facts` caches is now kept under a new name, `cache / ('facts-v2-' + sha)` in place of `cache / sha` (line 127), so no record of the old shape is read. The cache's other records (`filed-`, `stale-`) and its directory (line 121) stay as they are, since a head's earliest filing is kept there.
- The priority. Let `t` be a resolved forecast's `resolves_by` and `r` the resolution's `ts`, over the forecasts the head resolves and `main` has not. If the head is current, `t` counts when `r <= t <= now + 3600`. Otherwise `t` counts when `now <= t <= now + 3600`, as now. The head's `due` is the least `t` that counts, and infinity if none does.
  - "Current" means that the head's `log.jsonl` begins with the bytes of `main`'s, the test `deadline` makes (line 96).
  - It is computed apart from the cache, since `main` moves.
- Nothing else in `herald.sh` changes.
- **The tests**, in `tests/test_runner_herald.py`. The one changed assertion is in `test_order_soonest_resolution_then_original_age` (line 350). It becomes `['5', '3', '2', '1', '4']`: head 5 resolves a forecast due a minute ago, signed 35 minutes ago, and is current. Add one test method, at most 30 lines, whose three `subTest`s share one way of building their heads:
  - (1) a current head whose resolution was signed before its forecast's `resolves_by`, now a minute past, merges before an older head that resolves nothing;
  - (2) the same, but with the resolution signed after `resolves_by`: no priority, so the older head merges first;
  - (3) a head that is not current, whose forecast's `resolves_by` is past, gets no priority.
  Case (1) and the changed assertion fail against `main`'s `herald.sh` and pass against the row's. Cases (2) and (3) hold the rule's other edges and pass against both. The record's new name has no test of its own: one would need a new hook in `run_case`. The reader checks it in the code.
- No other assertion of a test or pin changes.

**The replay row.**
- In `replay_drift`, the five runs of `judge/status.py` start in the order of `rows`, at most `min(5, os.cpu_count() or 1)` at once, each starting as soon as one ends.
  - Each run has its own `git clone -q --shared --no-checkout` of `SOURCE`, with `HEAD` set to its row's commit as now, and its own `log`, `run`, `runs` and `acts` files.
  - The `argv`, the interpreter flags `-E -s` and the `cwd` are as now.
- The results are checked in the order of `rows`, each as soon as it and every row before it has ended, with the same three assertions and messages as lines 70 and 71 now.
  - At the first that fails, the runs still going are stopped and waited for, and the assertion is raised.
  - If none fails, the `STATUS_SHA` and `value` checks run as lines 73 onward do now.
  - So each mutant dies at the assertion it dies at now, a first row that drifts is still named first, and a mutant that dies early stops early, as today.
- Nothing else changes: the rows chosen, the hashes, the frozen bytes, and the pin in `pins/pins.py`.

**Acceptance, for both rows.** The writer runs each check of its template and reports it, and the reader runs them again.
- **Size.** `judge.judge.counted_lines` at the head, plus what the open `LANE-` proposals add, is within `judge/scope.json`'s `cap` and the rows' bound. At `d9c7474d` `main` counts 10,286, which leaves 82 under the bound (10,368). The scan-pins row will take about fifteen of them. Counsel's estimates (OPINION): the herald row about thirty-five (`tests/` is counted), the replay row about twenty.
- **Time.** The replay row times `python3 pins/run.py --only replay_drift` at `main`'s `pins/replay.py` and at its own, on one machine, with `nproc`. Its own must be the shorter, or the row stops and comes back to counsel. The proposal's own run shows shard 3's time on GitHub.
  - What it saves, OPINION, by the adviser's arithmetic (ADVISER 1075): today the pin costs 14 runs of `status.py`, on a critical path of about 10. On `ubuntu-latest`'s four CPUs it may come to a third or a half less. That is not five-fold, and with fewer CPUs it saves less.

## 3. Who writes, who reads

- **The herald row.** A builder writes it by `transcripts/sessions/maint-herald-build.md`: the herald is in `tools/`, the builder's party (`judge/scope.json`).
- **The replay row.** A reviewer writes it by `transcripts/sessions/maint-replay-build.md`. A reviewer's key may propose only under `pins/` and `spec/vectors/`, and a builder's key may not touch them (`CHARTER.md`, Amendment A2, item 9).
- **The reader.** For each row, a reviewer of a family other than its writer's reads the code cold, by `transcripts/sessions/maint-read.md`.
  - On PASS it adds one commit holding only `transcripts/REVIEW-<branch>-code.md`. That file begins `VERDICT: ACCEPT` (or `… WITH OBLIGATIONS`), then `Reviewed tree: <the writer's head, in full>`, then `Reader: reviewer; model <model>; <time>`.
  - On FAIL it writes nothing, and the writer is filed again to mend.
- **The proposal.** Counsel files the row's build template once more. On an accepting read at the branch's head, it proposes the branch with `tools/jack proposal`, and the review file goes with the row.

## 4. The order

1. This text lands, with its three templates.
2. A model of another family than counsel's reads it cold (`review-brief.md`, window `MAINT-20261220`). A FAIL comes back to counsel.
3. On an accepting read, his grant paste enters his grant of this text, and nothing more.
4. For each row, counsel files the build, then the read by another family, then the build again to propose. The writer of each row is `openai/gpt-6.1-sol` and its reader `google/gemini-4-carbon`. The herald merges the proposals like any others.

Not in this text: the template wording of runners #1988, #2012 (F4), #2017 (F3) and #2029 (F3), the cases of runner #2029's F1 and F2, the prose "Both files are counted", and one run per merge. Each goes in a later text.
