VERDICT: ACCEPT
Reviewed tree: 68a3221e6428cd56ae613c7f87f6c9ead5ad61e8
Evaluator: judge/status.py sha256 44273c2a53be1fd881ab2880132ac0e7543efe3c66285bbe63e8b1a324901fe0
Reader: reviewer; model google/gemini-4-argon; 2026-11-25T07:11:15Z

F1 [NOTE] tests/test_status_third.py:125 — in the C2a-prime case of the late-report test, check() computes s from self.es (whose opening is C2a-3's self.op) before overwriting s['window'] = 'C2a-prime', rather than from self.es[:-1] (whose opening is C2a-prime's seq 5564), though both seq 1 and seq 5877 are counted (expected == 2) and the rule_for_every_window mutant is killed either way — "on C2a-prime, a late report whose `seq` is below C2a-prime's opening still refuses criterion 6, as the evaluator on `main` reads it. The fixture places one there, since the record's three are all above that opening." / "check(self.es, 'C2a-prime', [1, 5877], 2)"
F2 [NOTE] judge/status.py:605 — exit_procedure's already-promoted check exempts only s["window"] == "C2a-prime" from matching a promote at or before s["start"], which cannot affect C2a-3 when no promote C2a precedes C2a-3's opening push — "A `decision promote` with subject `C2a`, or a `decision veto` with subject `C2a` or `C2a-3`, names C2a-3 when both hold: - its `ts` is after C2a-3's opening; - no `promote C2a` has `ts` at or before 2026-11-30T00:00:00Z." / "exit_procedure = s[\"procedure\"] + int(not any(promotes(e, subject) and (s[\"window\"] != \"C2a-prime\" or instant(e[\"ts\"]) > instant(s[\"start\"])) for e in s[\"prefix\"]))"

## Addendum, 4 December 2026: the test of V8 (transcripts/C2a-3-TEST-FIX.md)

- Builder's commit: 4a3448aed260d1092eefb941d0c0bf84a771e107, parent 82ddc41bc6a12171729ddab1176bc0bdb7da10f4; tests/test_status_third.py, one line, as the text's The change quotes.
- Acceptance 1: git diff 82ddc41bc6a12171729ddab1176bc0bdb7da10f4 4a3448aed260d1092eefb941d0c0bf84a771e107 is that one line of tests/test_status_third.py and nothing else (stat: one file, one insertion, one deletion; summary: empty; one hunk, at line 44; the file's blob 41b789804d0f55098570667b58d70d04e4553a29, mode 100644; the removed and added lines equal the text's, byte for byte). Holds.
- judge/ and kernel/ unchanged from 82ddc41b; judge/status.py sha256 44273c2a53be1fd881ab2880132ac0e7543efe3c66285bbe63e8b1a324901fe0.
- Acceptance 2: at a scratch merge of origin/main e8165ab299d75ca388fd6a15b23fb089380e6fb3 with EXPECTED 116: unittest Ran 318 tests in 1197.750s OK; pins KILLED 175, SURVIVED 0, STALE 0, TWIN FAILED 0, PENDING 0; kernel total 450. Holds.
- Reader: reviewer; model google/gemini-4-carbon; 2026-12-04T22:45:17Z
- Addendum verdict: ACCEPT
