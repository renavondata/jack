VERDICT: ACCEPT
Reviewed tree: 03bb6125b46bdbc914d54d05f480e9f2becd096f
Reader: reviewer; model openai/gpt-6.1-sol; 2026-12-21T09:00:53Z

F1 [NOTE] tests/test_promotion_scan.py:35 — The encoding mutant is killed by the helper's explicit assertion that the carrying rule must not raise: its UnboundLocalError becomes AssertionError, reported by unittest as FAIL, not ERROR. This is not an old/new inequality failure or the excluded test_nine_mutants target-count guard. — Q §2: "each makes at least one of the fourteen fail by assertion, not by error" / code: `raise AssertionError(f'carrying rule raised {type(error).__name__}: {error}') from error`.

## Scope and exactness

Q: `transcripts/BRIEF-SCAN-PINS-20261219-draft.md`, SHA-256
`39cc7df005e40fba341f4b54b51930431364750464bf8fdca0a1858a8b81ddc7`.
Its grant on origin/main is seq 12010, timestamp 2026-12-21T06:25:01Z.
Q is unchanged between origin/main and the reviewed tree.

The sole branch commit carries `Proposer: reviewer google/gemini-4-carbon runner-issue-2085`
and changes only `pins/pins.py`. The reader's provider, openai, differs from google.
No previous review file exists at the reviewed head. Read-only GitHub issue queries
found no closed prior cold-read issue with the requested title prefix.

The complete diff raises EXPECTED from 118 to 119 and appends promotion_scan at
the end of pins/pins.py. The fourteen fixture_tests arguments match Q §2 exactly,
in order. The nine Mutant names, paths, find strings and replacement strings match
main's MUTANTS character for character, in order. All mutant arguments are string
literals; the pin neither imports the test module nor reads its MUTANTS. The
preceding file content is unchanged apart from EXPECTED. No BLOCK or FIX found.

## Checks

Completed checks ran sequentially under nohup, with output in .read-scratch/.
The initial unit-suite launches were interrupted by tool timeouts; the complete
rerun below supplied the reported result. The hand-check log parser was corrected
to count exception lines rather than occurrences in displayed source code, then
the complete hand check was rerun.

| Check | Result | Wall time |
|---|---|---:|
| (b) Fourteen named cases, then full unit discovery under the 4 GiB address-space limit | PASS; fourteen pass in 0.415 s; full suite runs 385 tests in 675.874 s, two skipped, including tests.test_pins | 676.572 s |
| (c) Control, then nine independent judge/ and tests/ scratch copies | PASS; control green; every mutant produces assertion failures and no unittest ERROR; neither excluded test runs | 4.861 s |
| (d) Full pins/run.py under the 4 GiB address-space limit, after removing every hand-check copy | PASS; KILLED 186, SURVIVED 0, STALE 0, TWIN FAILED 0, PENDING 0; all nine promotion_scan mutants KILLED | 869.024 s |
| (e) counted_lines at HEAD plus open-lane additions | PASS; 10,303 + A 44 = 10,347 <= rows' bound 10,368 and cap 10,450 | 5.070 s |
| (f) Triple-dot changed paths | PASS; pins/pins.py alone | 0.007 s |
| (g) Status including ignored paths | PASS; .read-scratch/ and ignored __pycache__/ directories only | 0.017 s |

The bound comes from `transcripts/BRIEF-CAP2-20261216-draft.md`, grant seq 11575,
also limited to cap less 82. A was read afresh: open PR #2424,
LANE-20261220-replay-rows-r, adds 30 counted lines; open PR #2423,
LANE-20261220-herald-due-r, adds 14. Each delta was measured at its fetched head
against its merge base with origin/main using judge.judge.counted_lines.

## By-hand assertion failures

Every listed method belongs to `tests.test_promotion_scan.PromotionScan`.
All failures other than the encoding observation in F1 occur at
`self.assertEqual(old, new)` in test_promotion_scan.py:162.

| Mutant | Failing methods |
|---|---|
| merge-diffs | test_merge_adds_line |
| first-parent | test_two_parents, test_merge_adds_line, test_gitlink_blob, test_gitlink_submodule_config, test_gitlink_tag |
| tree | test_tree |
| binary | test_nul |
| no-additions | test_moved_removed_readded, test_two_promotions, test_two_parents, test_merge_adds_line, test_symbolic_link, test_carriage_return, test_nul, test_gitlink_blob, test_gitlink_submodule_config, test_gitlink_tag, test_log_output_encoding |
| gitlink | test_gitlink_blob, test_gitlink_submodule_config, test_gitlink_ignored, test_gitlink_tag |
| submodule | test_gitlink_submodule_config |
| ignored | test_gitlink_ignored |
| encoding | test_log_output_encoding (F1) |
