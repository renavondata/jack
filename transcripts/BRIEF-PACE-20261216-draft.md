<!-- Counsel's text, 16 December 2026. It binds nothing until his `decision grant` names its SHA-256 (A2.10). Read against jack's `main` at `99eb5beb`. Re-cut after its first four outside reads FAILED (runners #1952, #1956, #1964, #1968), and after ADVISER.md 939. -->

# The lane's pace, first part: the checks back to their size before 5 December

## 1. Why

A merge takes about 94 minutes: seven merges on 16 December from 01:23Z to 10:46Z (ADVISER.md 890). Each one waits for two full runs of the checks, one after the other: first the proposal's head, then its merge entry's (ADVISER.md 891). A run is as slow as its slowest job.

On 4 December a run took about 12 minutes. On 16 December it takes about 42. The jobs on GitHub's hosted runners, measured as whole jobs (ADVISER.md 893):

| head | opened | judge | sample | pins | unit |
|---|---|---|---|---|---|
| #1870 | 4 Dec 17:54Z | 240 s | 358 s | 595 s | 705 s |
| #2159 | 16 Dec 10:55Z | 1,502 s | 2,038 s | 2,230 s | 2,493 s |

Three causes, each measured (ADVISER.md 894 and 895):
- **`unit`: two tests in `tests/test_status_third.py`.**
  - In the CI log of #2159 (job 153360690219, lines 2838–2841), `test_change_1_window_and_acts` takes 548 s and `test_change_3_names_and_real_process_unchanged` takes 1,106 s. That is 1,654 s of the step's 2,315 s.
  - Neither was among the slow tests on #1870.
  - Locally they are still the two slowest (147 s and 106 s, `unittest --durations`).
- **`judge` and `sample`: the scan in `promotion_checks`** (`judge/judge.py`, SPEC §10.15).
  - Since the promotion at seq 10624 (6 Dec 08:57Z), the scan has read `log.jsonl` at every commit in history: 14,475 at #2159, about 10 MB each, on every run of the judge.
  - `sample`'s "Judge self-check" runs the same path.
  - Profiled on #2159 with full history, the judge takes 1,380 s here. `promotion_checks` is 1,243 s of that, and `holds()`, which is the scan, is 780 s.
  - On the laptop the same profile gave 1,336 s, with the scan at 672 s and the replay of C2a's assessment at 468 s (ADVISER.md 894).
  - The cost grows with commits times log size.
- **`pins`:** measured here pin by pin (each twin's time times one plus its mutants, `pins.run.run_one`), about 1,442 s in all, spread: `late_report_in_its_window` 221 s, `window_fix_is_decision` 158 s, `unattributed_proposal_admitted` 93 s, `promote_names_committed_table` 80 s, `checker_drift` 79 s, then a long tail. The dearest run C2a-prime's and C2a-3's fixtures in a subprocess (`pins/pins.py` lines 1139–1141, 1208–1211), which, like the two tests, write and read the whole record; part of that is `judge/status.py` `carrying_commit` (lines 344–365) reading the log at each commit it walks. No one pin is the cause, so no one mend in `pins/` moves the job; shards do (part 3).

## 2. Parts 2 and 3, in the trusted base

Both are code in the trusted base (`judge/`, `.github/workflows/`). So they take the full law of the short text's §2:
- this text;
- a cold read of it by the other family;
- his grant by hash;
- a builder's code written to it after that grant (CHARTER A2 clause 10; SPEC §10.8: "code enters from a builder, written to a text Guy has read");
- a cold read of that code by a family other than that of any builder whose commits are on the branch;
- his push.

`transcripts/sessions/move-promotion-judge.md` and his grant at seq 6851 did the same for the promotion evaluator. A prototype of counsel's, written ahead of his read and withdrawn on this text's first outside read (runner #1952, F1 and F2), measured the design. Its figures are §1's and the checks below. Its code is not used, and the builder does not read `counsel/push-pace-20261216` or `counsel/push-pace-20261216-b`.

### Part 2: the scan

**What changes in `judge/judge.py`, and only this.**

1. **A new function, `adders(repo, heads, wanted)`.**
   - **What it returns: candidates, not a verdict.** `wanted` is a set of lines, as bytes without their newline. For each line in `wanted`, it returns a set of commits, as 40-hex strings, reachable from any of `heads`. The set holds every commit whose `log.jsonl`, diffed against at least one of the commit's parents, shows that line added whole. It may hold others besides: every commit whose diff touches a path under `log.jsonl/`, whatever line is asked (runner #1964, F2). Only `holds()` decides.
   - **How it finds them.** It reads one pass of the module's own `git()` helper with `binary=True`, running:
     `-c log.showSignature=false -c log.showRoot=true -c log.follow=false log --full-history --diff-merges=separate --no-renames --text --no-textconv --no-ext-diff --no-color -U0 --format=commit %H <heads…> -- log.jsonl`
   - **How it reads them.** It splits that output on `\n`:
     - a line beginning `commit ` sets the current commit to the rest of that line;
     - a line equal to `+` followed by a wanted line adds the current commit to that line's set;
     - a line beginning `diff --git ` that contains `log.jsonl/` adds the current commit to every line's set. That is a tree at the log's path, which `git show` lists as names.
   - Why these options and clauses: so that no config, attribute, driver, binary detection or rename changes what the pass prints (ADVISER.md 899, 900).
2. **`promotion_checks` asks `holds()` only of the candidates.**
   - **Reading the head's lines.** After the shallow check, it reads the head's log lines once. It collects the wanted lines, those at each promotion's `seq` in the head's log. An index that raises `IndexError` or `TypeError` is skipped while collecting, so that the loop meets the same error at the same promotion, as before.
   - **The candidates.** It calls `adders(repo, [head], wanted)` once. For each promotion, the candidates are that line's set together with the roots, the commits of `rev-list --parents` that have no parent.
   - **Who carries the line.** `carrying` keeps, in the order of `git rev-list --parents <head>`, exactly the commits that are candidates, whose log holds the line, and none of whose parents' logs does, using `holds()` unchanged.
   - Everything after `carrying` stays as it is, the replay of the assessment included.

**Why the verdicts are the same.** A commit carries a line when its log holds the line and no parent's log does. Then, for each parent, the diff from that parent's log to the commit's must show the line as added. A line of the new file that the diff does not show as added is paired with an equal line of the old file, and the old file has none.

With `--full-history` and `--diff-merges=separate`, git walks every parent of every merge and shows each changed commit's diff against each parent. So the carrying commits are among those `adders` names, plus the roots, which have no parent to diff against, and `holds()` then decides as before. The one verdict that can differ: if `git log` itself fails, the judge refuses (`promote_unmet`) where it used to scan. That is fail-closed.

**Its memory.** `adders` holds the whole of the pass's output: 67 MB on `main`'s history now, for 12,908 commits that change the log (ADVISER.md 895, 900), about 5 KB each. At today's pace that grows by about 1 MB a day. Reading it as a stream would bound it by one line; that is a later mend.

**Acceptance: the builder writes the tests, runs each check and reports it, and the code read runs them again.** The builder also writes `tests/test_promotion_scan.py` on the push branch: the old rule (`holds()` over every commit of `rev-list --parents`) against the new (`adders` and the roots, then `holds()`), commit by commit.
- **Cases built in a fresh repository, one test each, the two rules giving the same carrying commits for every promote line in its heads' logs:**
  - a root holding the line;
  - the line moved, removed and added again;
  - two promote lines;
  - the line entering by two parents at once;
  - the line added by a merge itself;
  - `log.jsonl` as a tree with a file named as the line;
  - a symbolic link;
  - a carriage return;
  - a NUL byte in the log.
- **A test that applies five mutants, in turn, to a copy of `judge/judge.py` loaded as a module apart, and finds for each a case where the rules differ:**
  - (1) without `--diff-merges=separate`;
  - (2) `--first-parent` in place of `--full-history`;
  - (3) without the tree clause;
  - (4) without `--text`;
  - (5) no line ever added to a set.
- **A test of the two rules on the checkout's own history**, for every promote line in its head's log. It runs only when the environment variable `JACK_SCAN_HISTORY` is `1`, and is skipped, saying why, when it is not or in a shallow clone. `.github/workflows/tests.yml` does not set it: on every run of `unit` it would be the very scan this push removes from `judge` (ADVISER.md 939, F1). The build and the code read set it, so the agreement over the whole history is shown twice, at the bytes he pushes, and not on every run.
- **Its size.** `tests/test_promotion_scan.py` is counted (`tests/` is in `judge/scope.json`'s `counted`). With the herald order's row merged, about 394 lines are left under the rows' bound (ADVISER.md 938). The builder prints the room before writing, and keeps within it.
- `python3 -m unittest tests.test_promotion_judge` passes unchanged, all 15 tests, and `python3 -m unittest tests.test_promotion_scan` passes.
- `python3 -m unittest discover -s tests -t .` passes, and `python3 pins/run.py` gives every mutant KILLED, with no twin failed and none surviving.

The script `transcripts/PACE-20261216-scan-check.py` was counsel's executable code. It was admitted before any builder wrote to this text, against SPEC §10.8 (runner #1964, F1), so it is withdrawn from `main` with this text, and no check uses it.

Counsel's prototype, with that script, passed checks like these but one (ADVISER.md 898, 905). Its single full run of `pins/run.py`, with two workers while the disk was nearly full, gave KILLED 174, SURVIVED 0 and TWIN FAILED 1 (`checker_drift`, an `IndexError`). Run alone, that pin's twin passed and its mutant was killed. So no clean full run of the pins stands for it (runner #1956, F3). It gave a report byte-identical to the old judge's on #2159, with full history (sha256 `44dfcc10eeda0a639775bf7f949ab684842fc9b0d7093da95a0006efd49d3503`). The new judge took 14 minutes there against 23 for the old.

### Part 3: the pins in four shards

**What changes in `.github/workflows/tests.yml`, and only this.**
- The `pins` job keeps its name, and gains a matrix `shard: [0, 1, 2, 3]` with `fail-fast: false`.
- Its run step takes, from `pins.PINS` in the checked-out tree, the names of the pins whose index is k mod 4, for k the shard.
- It stops the job:
  - if any name is not letters, digits and `_`;
  - if a name appears twice in `pins.PINS`;
  - if the shard is empty.
- Then it runs `python3 pins/run.py --only <those names>`.
- The step's name says the shard.
- `tests` still needs `pins`, and a matrix job is green only when all four shards are.
- Nothing else in the file changes.

Why the workflow guards itself: `run.py` drops an unknown name without a word, and runs every pin when given none (line 166). So every pin's running, and running once, rests on the workflow's own guard (ADVISER.md 900).

**The property, as a reader tests it:** the four shards' names, taken together, are exactly `pins.PINS`'s names, each once. Run the step's selector for k = 0 to 3 and compare:

`for k in 0 1 2 3; do <the selector> $k; done | tr ' ' '\n' | LC_ALL=C sort | uniq -c`

This prints each name with the count 1. `pins.PINS`'s names, one a line through the same `LC_ALL=C sort`, are the same list. Without `LC_ALL=C`, a locale's order of `_` can make two equal lists look different (ADVISER.md 904).

`main`'s branch protection requires the contexts `judge` and `tests` (`gh api repos/renavondata/jack/branches/main/protection`), and the herald reads only those two. So `tests` must keep its name.

### The code, and his push

**The build.** After his grant of this text is on `main`, a builder writes parts 2 and 3 on the push branch `PACE-20261216-push`, by `transcripts/sessions/pace-build.md`:
- in one or more commits, each with `Proposer: builder <model> runner-issue-<n>`;
- changing `judge/judge.py`, `.github/workflows/tests.yml` and `tests/test_promotion_scan.py`, and nothing else;
- with no `tools/jack` verb and no pull request.

**The code read.** A reader of a family other than that of any builder whose commits are on the branch then reads it cold (runner #1964, F3), by `transcripts/sessions/pace-code-read.md`, and runs the acceptance checks again.
- On PASS it adds one commit to the branch, holding only `transcripts/REVIEW-PACE-20261216-code.md`. That file begins `VERDICT: ACCEPT` (or `… WITH OBLIGATIONS`), then `Reviewed tree: <the builder's head, in full>`, then `Reader: reviewer; model <model>; <time>`.
- On FAIL it writes nothing. The builder's template is filed again to mend, and the read after it.

As with C2b's opening, the file rides the push branch and is the push's review, not a gate review.

**How a reader knows the builder did not work from the prototype** (ADVISER.md 914, 916): `pace-build.md` fetches `main`, the push branch, and the heads of open pull requests whose head branch begins `LANE-` (as `pull/<n>/head`), the last only to count their lines for the room and check (d). It forbids reading counsel's branches, and no `LANE-` branch is counsel's. That fetch list is the control; nothing in the code can show it (runner #1968, F2).

**Whose hand, on a push branch.** The builder's and the reader's identities on the push branch rest on unsigned `Proposer:` trailers and the `Reader:` line, as they did for `move-promotion-judge.md` and `c2b-code-review.md`. So his push does not take the branch as it finds it (ADVISER.md 916, F1 and F2). When the code read is on the branch, counsel cuts his push paste. It names:
- the builder's head commit;
- the review commit;
- the three files' sha256 at the builder's head.

The law's steps here are the code read by another family and his own push. The pin is what makes his push an act on known bytes, not on the trailers. The paste is also shown to the adviser before it reaches him, as everything put to him is (R19). That is an audit, not a step of the law (ADVISER.md 918).

**His push** is that second paste. Just before it pushes, it checks all of the following with the branch fetched afresh:
- the branch's head is the named review commit;
- its parent is the named builder's head;
- the three files there have the named sha256;
- the review file accepts, with `Reviewed tree:` that head;
- `main`'s `judge/judge.py` and `.github/workflows/tests.yml` still have the bytes the builder started from, and `main` has no `tests/test_promotion_scan.py`;
- the branch it builds, below, counts within `judge/scope.json`'s `cap` by `judge.judge.counted_lines` (ADVISER.md 942), since a lane proposal may have merged after the build.

It then builds the local branch `PACE-20261216-push` as `origin/main` with the builder's commits cherry-picked onto it, in a detached worktree, and leaves his `main` as `origin/main`, since the verb refuses otherwise (`tools/jack` line 47: "main is not up to date: HEAD must equal origin/main"). It runs `tools/jack push PACE-20261216-push --review <that file>`, so the entry's `review` is the file's hash (runner #1956, F1).

`judge/scope.json` does not change, so the push opens no layer. It adds the counted lines of `tests/test_promotion_scan.py`. The builder's head, with the lines of the open lane proposals added, counts within the rows' bound as `lane-build.md` reads it (BRIEF-CAP2's 10,368), or the build stops (`pace-build.md` check (d)).

## 3. Rows of the pace text

For the row below, this text is the text he has read. It is counted lines, within the rows' bound (ADVISER.md 903, F2). The scan's tests come with part 2, on the push branch. The five mutants as pins in `pins/pins.py`, killed by `tests/test_promotion_scan.py`, are a reviewer's row: counsel puts them in the next text that has one, by 23 December. `lane-build.md` builds it within its **May change**, `lane-read.md` reads it, and the rows' bound is as those templates read it.

| item | branch | May change |
|---|---|---|
| `test_change_1_window_and_acts` and `test_change_3_names_and_real_process_unchanged` keep every assertion, on the same inputs, and the record that FIX-20261205-third-fixture gave them: the log up to C2a-3's opening. The diff adds or removes no line that contains `assert`, and changes nothing outside the test file: a memo inside the test class, if that is the mend, lives only as long as one process. Measured in the same session, before and after, the two together take at most a fifth of their time on `main`. The report gives both times. | `LANE-20261216-third-tests` | `tests/test_status_third.py` |

## 4. Part 4: the re-proposer reads the clock before each forecast

`.github/scripts/repropose.py` on the runner reads the clock once (line 48) and decides every skip against that instant (line 64). Each forecast verb then takes about 65 s, so a re-proposal that starts a few minutes before a window enters some of that window's forecasts after it has begun. The judge then excludes those as rigged (ADVISER.md 889; seq 11538–11540 on `ops-stream-358-r`).

The change: just before each forecast is entered, read the clock again, and skip the forecast if its window begins within 90 s, saying so on its own line. The patch below has sha256 `303a7ef5a4e8c416a564626f31356bd6272cc969aff5caee2ab0cc5cf6210714`, against `opencode-runner`'s `main` at `8caa253`.

It is his act on the runner, so it is a `fix`, and a `fix` zeroes the forecasts then open unless a window registers it (the short text's §3). The loss it mends is a few forecasts a day: 49 of 4,591 freshness forecasts on `main`, from all causes (ADVISER.md 889). So it is not made alone. It rides his next `fix` on the runner, which is L1c-2's install or the host work, and his grant of this text is its text.

```diff
diff --git a/.github/scripts/repropose.py b/.github/scripts/repropose.py
index bb5443e..d3966c4 100644
--- a/.github/scripts/repropose.py
+++ b/.github/scripts/repropose.py
@@ -106,6 +106,11 @@ def main():
         done = []
         for t, b in plan:
             if t == "forecast":
+                w = (b.get("args") or {}).get("window_utc")
+                soon = (dt.datetime.now(dt.timezone.utc) + dt.timedelta(seconds=90)).strftime("%Y-%m-%dT%H:%M:%SZ")
+                if w and w[0] <= soon:  # the clock again, before each forecast: a verb takes about a minute (ADVISER.md 889)
+                    print(f"  skip forecast {b['claim'][:60]}: its window begins at {w[0]}, before it could be entered")
+                    continue
                 cmd = jv + ["forecast", b["claim"], "--p", str(b["p"]), "--by", b["resolves_by"]]
                 cmd += ["--type", b["type"]] if "type" in b else []
                 cmd += ["--args", json.dumps(b["args"], separators=(",", ":"))] if "args" in b else []
```

## 5. The order

1. This text lands, signed by counsel just after a merge. The templates of §6 come with it.
2. A model of another family than counsel's reads this text cold (`review-brief.md`, window `PACE-20261216`). A FAIL comes back to counsel.
3. On an accepting read, his first paste, `grant-pace.sh`, checks the read again and enters his grant of this text, and nothing more. He runs it only after the cap paste (`grant-push-cap2.sh`) has printed `Done`: the pace paste will not start beside the cap paste, but the cap paste would start beside it (ADVISER.md 904).
4. When his grant is on `main`, counsel files `pace-build.md` and, when the branch is pushed, `pace-code-read.md`. A FAIL of the code read files the build again, to mend.
5. When the code read has passed on the branch, counsel cuts his second paste, pinned as §2 says. It is shown to the adviser before it reaches him. That paste is his push.
6. After his grant, counsel files §3's row. Part 4 waits for his next `fix` on the runner.

Not in this text, each waiting for the figures after this one lands and for his word or its own argument:
- rows 2 and 4 of ADVISER.md 892: one run of the checks per merge, and `prefix_broken`;
- the replay of only the promotions a proposal appends (ADVISER.md 893, 894);
- `carrying_commit` in `judge/status.py`.

**Estimate (OPINION).** After parts 1 to 3:
- `pins` takes about 12 minutes a shard with checkout;
- `judge` about 16;
- `unit` about 19;
- `sample` about 21. It sets the gate, because its self-check keeps the replay of C2a's assessment.

So a merge takes about 52 minutes, against 94.

## 6. The templates

- **`lane-build.md` and `lane-read.md`** take a row from this text's §3 table when its branch cell names `{BRANCH}`, before they look in B and L.
  - They check his grant of this text by its hash, as they check B's: none, and the row waits.
  - Their titles, the law's paragraph, step 2, step 3 (`lane-build.md`) and *What you read* (`lane-read.md`) now name this text as P.
  - Nothing else in them changes.
- **`pace-build.md`** (new) is the builder's for parts 2 and 3, on the push branch, in the pattern of `move-promotion-judge.md`. It builds only once his grant of this text is on `main`.
- **`pace-code-read.md`** (new) is the code read's, by a model of a family other than that of any builder on the branch, in the pattern of `c2b-code-review.md`.

## 7. What it replaces

His grant replaces nothing in the short text. It fills, in part, that text's §4 last paragraph: "Counsel's text for them comes next after L1a, under §2." Of the mends that paragraph names, `judge/judge.py` line 350 (`prefix_broken`) is not in this one, and of `.github/workflows/` only the pins' shards are.

**L1c-2's lines do not come in this push (runner #1952, F4).**
- `transcripts/BRIEF-CAP-20261215-draft.md` line 23 says L1c-2's lines, "about 750 counted", "come in the pace push".
- `transcripts/BRIEF-CAP2-20261216-draft.md` line 43 says "its lines come in the pace push, as its text says".
- L1c-2's lines are not in this push either. Of counted lines, this push carries only the scan's tests.
- His grant of this text replaces "the pace push" in those two sentences with "the push of L1c-2's own text", which raises the cap for them in that push.

His two rulings of 16 December (ADVISER.md 897 and 901), which let counsel write parts 2 and 3 before his read, are not used. The code is written after his grant, by a builder, as the charter and SPEC say.

**His grant, to type:** "A2.10 for transcripts/BRIEF-PACE-20261216-draft.md: before entering this I read transcripts/BRIEF-PACE-20261216-draft.md at sha256 <hash> and approved it unchanged."
