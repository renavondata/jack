<!-- Counsel's text, 16 December 2026. It binds nothing until his `decision grant` names its SHA-256 (A2.10). Read against jack's `main` at `d7a3c422`. -->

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

### Part 2: the scan

**What changes.** `promotion_checks` asks `holds()` only of a few commits: those whose log, diffed against at least one parent, adds the promote line as a whole line, and the roots. It finds those commits in one pass of git's own diff over the commits that change the log (`git log --full-history --diff-merges=separate --text -U0 … -- log.jsonl`, the new function `adders`). It passes `-c log.showSignature=false -c log.showRoot=true -c log.follow=false`, so that no user's or system's config changes what that pass prints (ADVISER.md 899, F2). Everything after `carrying` is unchanged, including the replay of the assessment.

**Why the verdicts are the same.** A commit carries a line when its log holds the line and no parent's log does.
- For each parent, the diff from that parent's log to the commit's must then show the line as added. A line of the new file that the diff does not show as added is paired with an equal line of the old file, and the old file has none.
- With `--full-history` and `--diff-merges=separate`, git walks every parent of every merge and shows each changed commit's diff against each parent. `--text`, `--no-textconv`, `--no-ext-diff` and `--no-renames` keep attributes, binary detection and drivers out of it.
- So the carrying commits are a subset of those `adders` names, plus the roots, which have no parent to diff against.
- `holds()` then decides on those exactly as before.
- A commit where `log.jsonl` is a tree, which `git show` lists as names, is passed to `holds()` whatever its diff says.
- The order of `carrying`, and so of `attested`, is the order of `git rev-list --parents`, as before.

One verdict could differ: if `git log` itself fails, the judge now refuses (`promote_unmet`) where it used to scan. That is fail-closed.

**Its memory.** `adders` holds the whole of that pass's output: 67 MB on `main`'s history now, for 12,908 commits that change the log (ADVISER.md 895, 900), about 5 KB each. At today's pace that grows by about 1 MB a day. Reading it as a stream would bound it by one line; that is a later mend, not this one.

**The checks.**
- `tests/test_promotion_judge.py` passes unchanged: 15 tests, including the side branch, the two-parent entry commit and the line anywhere in an ancestor's log.
- `transcripts/PACE-20261216-scan-check.py` puts the old rule and the new to every commit of the union of `main` (`d7a3c422`) and the heads of pull requests #2100 to #2166, for every promote line in their logs, reading each distinct log blob once. 68 heads, 15,091 commits, 12,179 distinct blobs, three promote lines (seq 188, 337, 10624): equal. With `--built`, a fresh repository of the cases no real history has yet (a root holding the line; the line moved, removed and added again; two promote lines; the line entering by two parents at once; the line added by a merge itself; `log.jsonl` as a tree with a file named as the line; a symbolic link; a carriage return; a NUL byte in the log): equal. Five mutants of `adders` each make `--built` unequal: no `--diff-merges=separate`; `--first-parent` for `--full-history`; no tree clause; no `--text`; no line collected. A sixth, `found` left empty at the call site, fails 3 of `tests/test_promotion_judge.py`'s 15 tests.
- The check over 68 heads above, and the end-to-end run below, ran on the first cut, `10777496`, which differs from `b0244cc7a424e2473a3af459cb774d27c3cca1b0`'s `judge/judge.py` only by `-c log.follow=false`. On `b0244cc7a424e2473a3af459cb774d27c3cca1b0`, the promotion tests and `--built` were run again and pass. With `log.follow=true` set in git's environment, `--built` stays equal on both cuts, so the pin is hygiene, not a mend.
- **The whole suite and every pin on `b0244cc7a424e2473a3af459cb774d27c3cca1b0`** (ADVISER.md 903, F3), in a checkout of it here:
  - `python3 -m unittest discover -s tests -t .` ran 345 tests, OK, in 974 s.
  - `pins/run.py`, all 118 pins unsharded, with two workers, gave KILLED 174 and SURVIVED 0, but one TWIN FAILED: `checker_drift`, `IndexError`, while the disk here was nearly full. Run alone with `--only checker_drift`, its twin passes and its mutant is KILLED. `checker_drift` compares `kernel.check` with `kernel2/check`, neither of which this commit touches.
- End to end on #2159 with full history, the new judge prints the same report as the old one, byte for byte. Both reports hash to `44dfcc10eeda0a639775bf7f949ab684842fc9b0d7093da95a0006efd49d3503`; the old judge took 23m00s here, the new 14m03s, on two cores with the runs overlapping.

### Part 3: the pins in four shards

`.github/workflows/tests.yml`'s `pins` job becomes four by matrix. Shard k runs `pins/run.py --only` on the pins whose index in `pins.PINS` is k mod 4. Every pin's name falls in exactly one shard, by its index. `run.py` drops an unknown name without a word and runs every pin when given none (line 166), so the guard is the workflow's own: the job stops on an empty shard, on a name that is not letters, digits and `_`, or on a name given twice (ADVISER.md 900). **The property, as a reader tests it:** the four shards' names, taken together, are exactly `pins.PINS`'s names, each once. In a checkout of `b0244cc7a424e2473a3af459cb774d27c3cca1b0`, run the workflow's own selector for k = 0 to 3 and compare: `for k in 0 1 2 3; do python3 -c '<the selector in tests.yml>' $k; done | tr ' ' '\n' | LC_ALL=C sort | uniq -c` prints 118 names, each with the count 1, and `pins.PINS`'s names, one a line through the same `LC_ALL=C sort`, are the same list. Without `LC_ALL=C`, a locale's order of `_` can make two equal lists look different (ADVISER.md 904). On `main` it holds.
- Every mutant still runs and must be killed, and every twin must pass, as before.
- `tests` still needs `pins`, and a matrix job is green only when all four shards are.
- The herald reads only `judge` and `tests`. `main`'s branch protection requires the contexts `judge` and `tests` (`gh api repos/renavondata/jack/branches/main/protection`, ADVISER.md 900), and no ruleset requires a check. The gate job keeps its name `tests`: a layout that renamed it would leave `main` unmergeable.
- Split by index, the shards have 30, 30, 29 and 29 pins of 118 on `main`.
- It changes no check; it only spreads one job over four runners.

### The code, and his push

One commit, `b0244cc7a424e2473a3af459cb774d27c3cca1b0`, on `counsel/push-pace-20261216-b`, whose parent is `d7a3c422`. The first cut, `10777496` on `counsel/push-pace-20261216` (part 2 alone, without the `log.follow` pin), is superseded and is not pushed to `main`. It changes `judge/judge.py` (part 2) and `.github/workflows/tests.yml` (part 3), and nothing else.
- It takes `judge/judge.py` from blob `e5259ba23d248484c4f9a5f61b3f8690cc0f635b` to blob `c65aee96497393b1244fc38a4c42692e92aa9c07` (sha256 of the file `9591277c79b9ffb18e189248bc22e71a4947ed428aabecd7e6c337ef13eeaa4f`).
- It takes `.github/workflows/tests.yml` from blob `0c57e31df521451d68ff723502a01fb329ce1876` to blob `82b8d9a1233efe314ff7e438610d458cefb2b87d` (sha256 of the file `ed704b619964de7ea3064dbe642bbc00e7cfc1491f2827d47d5254403a0c2d1f`).
- `git diff --full-index b0244cc7a424e2473a3af459cb774d27c3cca1b0~1 b0244cc7a424e2473a3af459cb774d27c3cca1b0 | sha256sum` gives `3cc692180bba0652988f712958d26509ba6e4aa5abbac8c21b2af5eb03a66a95`. Without `--full-index`, the `index` lines follow the clone's abbreviation (ADVISER.md 899, F1).
- Counsel wrote it before his grant, by his Yes in ADVISER.md 897 (part 2) and 901 (part 3), so the outside read is by a model of another family. It reads this text and that diff together. **An accepting read names `b0244cc7a424e2473a3af459cb774d27c3cca1b0` in full, and says that it read `git diff --full-index b0244cc7a424e2473a3af459cb774d27c3cca1b0~1 b0244cc7a424e2473a3af459cb774d27c3cca1b0` whole and ran the checks above that it can.** A read that does not is not an accepting read of this text.
- `transcripts/PACE-20261216-scan-check.py` lands with this text. It is run in a checkout of `b0244cc7a424e2473a3af459cb774d27c3cca1b0`, with the script copied into it.

**The read, enforced.** `tools/jack`'s `push_read_gate` checks no read for this push, because `judge/scope.json` does not change (its lines 190–192). His paste checks the read instead (ADVISER.md 903, F1). The review must:
- accept;
- have a `Reviewed tree:` that is a commit on `main` with this text at its hash;
- have been proposed by a signed party other than counsel, and merged with the same blob, as `push_read_gate` checks for a layer;
- name `b0244cc7a424e2473a3af459cb774d27c3cca1b0` in full.

A review that fails any of these does not count, and without one the paste enters nothing.

His push is `tools/jack push counsel/push-pace-20261216-b --review transcripts/<that REVIEW-PACE-20261216-*.md>`. It is built afresh as `origin/main` with `b0244cc7a424e2473a3af459cb774d27c3cca1b0` cherry-picked onto it, and its diff against `main` must be exactly the commit's. `judge/scope.json` does not change, so the push opens no layer, and it adds no counted line.

## 3. Rows of the pace text

For each row below, this text is the text he has read. Both rows are counted lines, within the rows' bound (ADVISER.md 903, F2). `lane-build.md` builds it within its **May change**, `lane-read.md` reads it, and the rows' bound is as those templates read it.

| item | branch | May change |
|---|---|---|
| `test_change_1_window_and_acts` and `test_change_3_names_and_real_process_unchanged` keep every assertion, on the same inputs, and the record that FIX-20261205-third-fixture gave them: the log up to C2a-3's opening. The diff adds or removes no line that contains `assert`, and changes nothing outside the test file: a memo inside the test class, if that is the mend, lives only as long as one process. Measured in the same session, before and after, the two together take at most a fifth of their time on `main`. The report gives both times. | `LANE-20261216-third-tests` | `tests/test_status_third.py` |
| `tests/test_promotion_scan.py` holds the cases of `transcripts/PACE-20261216-scan-check.py --built` as unit tests of `judge.judge.adders` and the old rule, one test a case. It also has a test that applies, in turn, each of the five mutants of §2 to a copy of `judge/judge.py` and finds a case that fails. The report lists each mutant and the test that failed. Built after part 2 is on `main`. The five mutants as pins in `pins/pins.py`, killed by these tests, are a reviewer's row: counsel puts them in the next text that has one, by 23 December. | `LANE-20261216-scan-tests` | `tests/test_promotion_scan.py` |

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

1. This text lands, signed by counsel just after a merge. The templates' change in §6 and the script of part 2 come with it.
2. A model of another family than counsel's reads this text and the code of parts 2 and 3 cold (`review-brief.md`, window `PACE-20261216`), and names the commit it read, as §2 says. A FAIL comes back to counsel.
3. On an accepting read, one paste of his enters his grant of this text and pushes parts 2 and 3 (`grant-push-pace.sh`). He runs it only after the cap paste (`grant-push-cap2.sh`) has printed `Done`: the pace paste will not start beside the cap paste, but the cap paste would start beside it (ADVISER.md 904).
4. After his grant, the first row of §3 is filed through the courier. After his push, the second is. Part 4 waits for his next `fix` on the runner.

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

`lane-build.md` and `lane-read.md` take a row from this text's §3 table when its branch cell names `{BRANCH}`, before they look in B and L. They check his grant of this text by its hash, as they check B's: none, and the row waits. Their titles, the law's paragraph, step 2, step 3 (`lane-build.md`) and *What you read* (`lane-read.md`) now name this text as P. Nothing else in them changes.

## 7. What it replaces

His grant replaces nothing in the short text. It fills, in part, that text's §4 last paragraph: "Counsel's text for them comes next after L1a, under §2." Of the mends that paragraph names, `judge/judge.py` line 350 (`prefix_broken`) is not in this one, and of `.github/workflows/` only the pins' shards are.

**His grant, to type:** "A2.10 for transcripts/BRIEF-PACE-20261216-draft.md: before entering this I read transcripts/BRIEF-PACE-20261216-draft.md at sha256 <hash> and approved it unchanged."
