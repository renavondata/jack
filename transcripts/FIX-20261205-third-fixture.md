# FIX-20261205-third-fixture: C2a-3's tests read the log only up to its opening

**Why.** The `tests` run on `main` at C2a-3's opening push (`629e2c60`, run 47511681653) is red. `tests/test_status_third.py` reads the live `log.jsonl` in `setUpClass`, and `setUp` appends a V8 and an opening push of its own at `2026-11-30T00:00:30Z`. Since the real opening push (seq 10555, `2026-12-05T10:50:19Z`) is on the log, `judge/status.py` reads the real window instead of the fixture's. Four tests of that file fail, and five pin twins whose `Cases` (`pins/c2a_third.py`) subclass `ThirdWindowTest`. Every later commit on `main` runs the same suite red, so C2a-3's criteria 1 and 2 cannot hold. The evaluator reads the window correctly: `python3 judge/status.py --subject C2a` at `629e2c60` gives "window: C2a-3 (third window of C2a, opened seq 10555)". The fault is counsel's: the suite was never run on a log that holds the opening push.

**His ruling.** The sovereign rules, by his proposal naming this text:

1. A change that touches only test fixtures, and changes no criterion's statistic or threshold, no file of `judge/` or `kernel/`, no file of `pins/`, no line of SPEC §10's block, and no test's assertion, is not "code" within BRIEF-C2a-3's line "no code but §The code".
2. The brief's stop, "The `tests` run on `main` at the push's commit is not green … Stop; the next window is pre-stated", is met by counsel's report of it (ADVISER.md entry 501 and C2a's report). C2a-3 continues to its stated end. Its criteria are read as the brief states them, at the commit the promotion assesses.
3. This ruling is case law for C2a-3 alone. C2a's report records it, with the red run at `629e2c60`.

**The route.** While `main`'s suite is red, `tools/jack proposal` refuses every proposal that lacks this change, since it runs the suite first (`the_check`); counsel's sign request for this text was refused so (opencode-runner run 47525430592: "FAILED (failures=4, skipped=1)"), and so are the streams' and the resolvers' proposals. So no session can build to this text from `main`. The sovereign proposes this text and the change together, under his own key, in one commit with his trailer. The judge bounds a proposer absent from `parties` by the layer's paths alone (`judge/judge.py`, the `party_scope` test), and both paths are the layer's. The herald merges the proposal when `judge` and `tests` pass on its head. His proposal's title names this text and its SHA-256: that is his read (CHARTER A2.10). A `proposal` signed by his key is no repair (`item_process`).

**When it may be made.** Inside C2a-3, before V8's `resolves_by`, 2026-12-07T00:00:00Z.

**The change.** In `tests/test_status_third.py`, `setUpClass` keeps the log only before the first `push` whose `ts` is after `2026-11-30T00:00:00Z`. Directly after the line

```
            cls.record = [json.loads(line) for line in f]
```

add, at the method's indentation of eight spaces,

```
        opening = next((x['seq'] for x in cls.record if x['type'] == 'push' and x['ts'] > '2026-11-30T00:00:00Z'), None)
        cls.record = [x for x in cls.record if opening is None or x['seq'] < opening]
```

Nothing else changes. Before the opening push the two lines change nothing; after it, the tests see the log they were written for.

**Paths.**
- **May change:** `tests/test_status_third.py`, and this text, which the proposal adds.
- **May not change:** any other file.

**Size.** Two counted lines. `main` is under the cap of 9,100 by more than two; report (d).

**Acceptance.** The verb itself runs (a) and (b) before it signs, and refuses on any failure; the `tests` workflow runs them again on the proposal's head.
- (a) The unit tests: `Ran 318 tests` at the head, and the result `OK` (it may read `OK (skipped=1)`). On `origin/main` the same command reports `FAILED (failures=4)`, all four in `tests.test_status_third`; report that.
- (b) The pins: on `origin/main` the last line reads `KILLED 165, SURVIVED 0, STALE 0, TWIN FAILED 5, PENDING 0`. At the head it must read `KILLED 175, SURVIVED 0, STALE 0, TWIN FAILED 0, PENDING 0`.
- (c) `git diff --stat origin/main HEAD` names `tests/test_status_third.py`, with 2 insertions and no deletion, and this text.
