# C2a-3: the test that assumes no V8 on the log, and what follows (counsel's text, 4 December 2026)

The sovereign's opening push of C2a-3 was refused on 4 December at about 09:45Z by the push verb's own check, after his `fix` (seq 10465, 06:22:03Z). Nothing was pushed, and the `fix` stands. BRIEF-C2a-3 §Stop and report if, line 354, made the stop his to hear. He then allowed what this text describes, in these words, put to him by counsel after the adviser's reading (ADVISER.md entries 434 to 439):

> "Will you allow, after your fix, one builder's commit on `opening-c2a-3` that changes only `tests/test_status_third.py`, by the one line, so that the test drops every V8 and not only its own (the evaluator is unchanged byte for byte, and the test still requires a refusal with no V8 before the opening); then a reviewer's addendum to the code read; counsel's opening note on main amended to the new head; and a new opening paste naming it?" His answer: "Yes".

This text is what the builder builds to and the reviewer reads against. His grant on `main` names it by its hash.

## Why the check failed

`tests/test_status_third.py` reads the live `log.jsonl` (`setUpClass`), adds a V8 forecast of its own and an opening push, and in `test_change_1_window_and_acts` forms `no_v8 = self.es[:-2] + self.es[-1:]`, removing only the V8 it added. It asserts that `assess` on that log refuses promotion with `C2a-3 has no promotion forecast before its opening`.

The test was written before counsel entered the real V8 (seq 8250, 2026-11-26T20:46:14Z). Since then the log the test reads holds a V8 of its own, so `no_v8` still holds one, `assess` passes the V8 test, and goes on to `tree_facts(None, None)`, which raises `TypeError`. The code read (tree `68a3221e`, 25 November) and the branch head `82ddc41b` (26 November, 08:19Z) both predate seq 8250. `pins/c2a_third.py` imports the same test class, so the pins fail in the same place.

## The change

In `tests/test_status_third.py`, at `82ddc41b` line 44, the line

```
        no_v8 = self.es[:-2] + self.es[-1:]
```

becomes, with the same eight spaces of indentation,

```
        no_v8 = [x for x in self.es[:-1] if not (x['type'] == 'forecast' and (x['body'].get('args') or {}).get('id') == 'V8')] + self.es[-1:]
```

It removes every V8 forecast before the opening push, the record's and the test's own, and keeps the opening push last. The assertion that follows is unchanged: with no V8 before the opening, `assess` must still refuse.

## Paths

- **May change:** `tests/test_status_third.py`, that line only.
- **May not change:** every other path, `judge/status.py` above all. Its SHA-256 stays `44273c2a53be1fd881ab2880132ac0e7543efe3c66285bbe63e8b1a324901fe0`. `judge/` and `kernel/` are byte for byte as at `82ddc41b`.

## Acceptance

1. `git diff 82ddc41b <the builder's commit>` is the one line above, in that file, and nothing else.
2. At a scratch merge of `origin/main` into the new head, with the `EXPECTED` conflict in `pins/pins.py` set to the count of `Pin(` calls in the merged file (116 on 4 December), each command of the push verb's check succeeds: `python3 -m unittest discover -s tests -t .`, `python3 pins/run.py` (no mutant `SURVIVED`, `STALE`, `TWIN FAILED` or `PENDING`) and `python3 tools/count_kernel.py`. Counsel ran these on 4 December at a scratch merge of `64ef271a`: 318 tests OK, KILLED 175 and nothing else, kernel 450.

## The addendum

The reviewer then reads the change against this text and, on a pass, appends to `transcripts/REVIEW-C2a-3-code.md` on `opening-c2a-3` one section headed `## Addendum, 4 December 2026: the test of V8 (transcripts/C2a-3-TEST-FIX.md)`. It keeps every existing line, the first (`VERDICT: ACCEPT`) and `Evaluator: judge/status.py sha256 44273c2a…` above all. The section names:
- the builder's commit;
- `git diff 82ddc41b <that commit>`;
- that `judge/` and `kernel/` are unchanged;
- the evaluator's hash;
- each Acceptance check's result at a scratch merge of the `origin/main` it ran against.
- and, last, the fixed line `- Addendum verdict: ACCEPT`, written only on a pass. An addendum that records a fail is never written (the reviewer pushes nothing), so the line's presence is the pass.

## The new head

The new head *H′* of `opening-c2a-3` is *H* = `82ddc41b` with exactly two commits after it, in this order:
1. the builder's, touching `tests/test_status_third.py` alone, by the change above, with trailer `Proposer: builder …`;
2. the reviewer's, touching `transcripts/REVIEW-C2a-3-code.md` alone, by appending the addendum, with trailer `Proposer: reviewer …`.

Counsel's opening note on `main` records *H′* in this form. The new opening paste names *H′* by its hash, written into the paste once the reviewer has pushed. It refuses unless `origin/opening-c2a-3` is at that hash and the hash is of this form. Counsel's pre-read and the adviser read that paste before it goes to him.
