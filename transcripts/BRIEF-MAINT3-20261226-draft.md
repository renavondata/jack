<!-- Counsel's text, 26 December 2026. It binds nothing until his `decision grant` names its SHA-256 (A2.10). Read against `main` at `aaaf4a00`: `tools/jack` sha256 `8e853d63b88f407b6309de38833a18ef7e88848ab6289fdb20fe719ceb161e07`, and `transcripts/sessions/stream-hkjc.md` sha256 `0a29a84860f22ee39c427d22ecabb4f8a16d85b0fd5ba494fad1f36a1256d3de`. -->

# BRIEF-MAINT3-20261226: one pass of the kernel's check per verb, and batch verbs for a card

## 1. Why

**The first hkjc card was not entered** (runner #2210, ADVISER.md 1181). The session signed 36 of 147 forecasts before `main` moved under it, and none reached `main`.

**Each entry costs two whole passes of the kernel's check over `main`'s log.**
- `begin` folds `check.check_entry` over every line (`tools/jack` line 36).
- `append` then calls `entry.assemble`, which runs `check.check(read_log(a.log) + [line])` (`tools/entry.py` line 72) over every line again.
- One pass took 50.78 s over 13,055 entries (`time -p python3 -m kernel.check log.jsonl`), and the cost grows with the log.
- So a card of 147 takes about three hours, while `main` moves about once an hour.

**The second pass adds nothing when the log is the one `begin` read.** `check` is the same fold and nothing else (`kernel/check.py` lines 103 to 111). So the log with the new line admitted is exactly `check_entry(state, len(lines), line)`, on the state that `begin` holds.

## 2. The row

| item | branch | party | May change |
|---|---|---|---|
| One pass per verb, and batch verbs for forecasts and resolutions | `LANE-20261226-one-pass` | builder | `tools/jack`, `tests/test_jack*.py`, `transcripts/sessions/stream-hkjc.md` |

**The row.**
1. **`append` takes the shortcut only on the log `begin` read.**
   - When the bytes of `log_path` are the bytes `begin` read, `append` checks the new line with `check.check_entry(a.state, len(a.lines), line)`. On `Refuse` it refuses, as `entry.assemble` does today, and appends nothing.
   - Otherwise, today's full check runs: on `v_merge`'s head in its temporary worktree (`tools/jack` line 169), or after an effect has changed the log (`main_ending`, lines 70 to 74).
   - A verb that appends twice carries the state on: after each append, `a.state` and `a.lines` are those of the log as now written.
   - The test of "the bytes `begin` read" compares their SHA-256, taken in `begin`, with that of `log_path`'s bytes at `append`.
2. **Two batch verbs, `tools/jack forecasts FILE` and `tools/jack resolutions FILE`.**
   - FILE holds one JSON object per line, whose keys are the single verb's arguments.
   - One `begin`. Then, for each line in order: build the body as the single verb does, sign it, check it with `check_entry` against the running state, and carry the state on.
   - The log is written only after every line has passed, and then in one write. A refusal of any line writes nothing.
   - One commit for the batch, whose subject is `forecasts: N` or `resolutions: N`, under the same trailer as the single verb.
   - The master key's batch is refused: his entries stay one verb each, on `main`.
3. **`stream-hkjc.md` enters its card with `tools/jack forecasts`.** Its other steps are unchanged: the frozen card, the coverage and cutoff checks before it, and the check of every entry after it. No other template changes in this row.
4. **Nothing else changes.** `tools/entry.py`, `kernel/`, `judge/` and every other template stay as they are.

**Tests,** in `tests/test_jack*.py`, on fixture repositories as `tests/test_jack.py` makes them:
- (t1) the single verbs' entries, and their commits but for `ts`, are byte for byte what they are today;
- (t2) `v_merge` on a fixture where the herald's log and the head's log differ runs the full check, and refuses an entry that the head's log does not admit;
- (t3) a verb that appends twice checks its second entry against the state after the first;
- (t4) a batch whose last line the kernel refuses writes nothing to `log.jsonl` and makes no commit;
- (t5) a batch's entries equal, but for `ts`, the entries that the same lines give through single verbs;
- (t6) the master key's batch is refused.

**The pin** is the reviewer's, in `pins/lane.py`: `append_checks_the_line`. Its mutant appends without the `check_entry` call; its twin is (t4)'s refusal. `EXPECTED` (`pins/pins.py` line 689) rises by one from its value on `main` when the build starts.

**Acceptance.**
- **Size.** About 90 new counted lines, 164 when scaled by 1.82. **Bound: 170 counted lines.** That is this row's line in `BRIEF-CAP3-20261221-draft.md`, within its rows' bound. Until CAP3's push lands, BRIEF-CAP2's 10,368 binds, and the row waits.
- **Speed.** On a fixture log of 10,000 entries, `tools/jack forecasts` with 150 lines makes one whole pass, not 300. The test counts the calls of `check_entry`: at most 10,000 + 150.

## 3. Its templates

`transcripts/sessions/maint3-build.md` and `maint3-read.md` come with this text's proposal, in the form of `maint2-herald-build.md` and `maint2-read.md`. In each, Q is this text, the row is §2's, and M is §2's **May change**. The build's step 5 pins the two SHA-256s in this text's head.

## 4. The order

1. This text lands with its templates. It takes no outside read, under the reversible re-cut's §3; the row's code takes its read by another family.
2. His grant of this text is one entry. So the count to L1's exit becomes 19 to 25.
3. After CAP3's push, counsel files the build, the read, and the build again to propose.
4. While the hkjc filing is suspended (ADVISER.md 1181), it stays suspended until this row is on `main`.
