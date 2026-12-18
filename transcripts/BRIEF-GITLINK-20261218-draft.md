<!-- Counsel's text, 18 December 2026. It binds nothing until his `decision grant` names its SHA-256 (A2.10). Read against `judge/judge.py` with sha256 `9f7e2ca2882538c0ef8bad3d62bd4d8dad4fba832b1c5fb72a5b50f77b467d81` and `tests/test_promotion_scan.py` with sha256 `e194ac2030b8568f562104b1a1758b3bc89bdcafbc01d1e6c3a75301c27be3f4`: the bytes of `PACE-20261216-push` at `ad19b3d606a9339b24eab838cf2341d00f1a1d74`. They reach `main` only if the second code read of that branch accepts them and he pushes it; if a mend there changes either file, this text is cut again before any read of it. It amends `transcripts/BRIEF-PACE-20261216-draft.md` §2, *Part 2: the scan*, and nothing else of it. -->

# The scan's pass, closed against a gitlink at the log's path

## 1. Why

His word, 18 December, about 13:39Z (ADVISER.md 1002), to the question "Do you allow the faster judge to be pushed with this one known crafted-gitlink case open, to be closed by counsel's next text?": "Yes". This is that text.

**The case** (runner #2012, F2; reproduced by the adviser, ADVISER.md 1000). A commit on a side branch puts a gitlink (mode `160000`) at `log.jsonl`, whose id names a blob in the repository holding a promote line. The side branch is merged with `-s ours`.
- `holds()` reads the log with `git show <sha>:log.jsonl`, which prints the object the gitlink names. So the old rule (`holds()` at every commit) finds the side commit carrying the line, and the old judge refuses (`promote_unmet`).
- The pace pass prints `+Subproject commit <id>` for that commit. No clause of *How it reads them* matches it, so `adders` leaves the commit out, and the new judge passes.

**Four more cases**, found by counsel while writing this, each built in a scratch repository with git 2.43.0 and run through the test file's `rules()` against the pace `adders` and against the change below:
- **`diff.submodule=log` in the repository's config.** The pass prints `Submodule log.jsonl …` in place of `+Subproject commit`. Config is not pushed, so this one is local, like F3.
- **A `.gitmodules` naming `log.jsonl` with `ignore = all`, in the head's tree.** A commit that changes one gitlink at `log.jsonl` to another prints no `Subproject` line at all. `.gitmodules` is a file any proposal can add.
- **A gitlink naming a tag object.** `git show` prints a tag's message unindented, so a promote line can sit in it as a whole line. Any other object a gitlink can name is handled the same way below.
- **`i18n.logOutputEncoding=UTF-16` in the repository's config** (runner #2012, F3). The `commit ` lines no longer match, and `adders` raises `UnboundLocalError`. Local, like the first.

With the pace `adders`, the old and new rules differ in the first four of the five, and the fifth raises. With the change below, they agree in all five. Taking out any one of its four parts makes one case differ or raise again: the clause, the first case; `--submodule=short`, the second; `--ignore-submodules=none`, the third; the encoding, the fifth.

## 2. What changes in `judge/judge.py`, and only this

In `adders`, and nowhere else:
1. **The pass** gains `-c i18n.logOutputEncoding=UTF-8` beside its other `-c` settings, and `--ignore-submodules=none --submodule=short` among its diff options. The rest of the command is as P §2 gives it.
2. **A fourth clause** in *How it reads them*: a line beginning `+Subproject commit ` adds the current commit to every line's set. That is a gitlink at the log's path, which `git show` reads through to the object it names.

`holds()`, `promotion_checks` and the other three clauses are unchanged. The candidates are still candidates; only `holds()` decides.

**Why the verdicts are now the same.** P §2's argument stands for a commit whose `log.jsonl` is a file or a symbolic link, and its tree clause for a tree. What is left is a commit whose `log.jsonl` is a gitlink and that carries a line. Then no parent's log holds the line. So no parent's entry at `log.jsonl` names the same object as this gitlink, in any mode: `git show` prints an object by what it is, so that parent's log would show the same lines and hold the line. So each parent's entry is absent or names another object, and the diff from each parent shows this gitlink as new or as changed, and git prints `+Subproject commit <id>` for it. The two options make git print it, and in that form, whatever `diff.submodule`, `diff.ignoreSubmodules` or a `.gitmodules` entry says (§1). The encoding keeps the `commit ` lines in ASCII whatever `i18n.logOutputEncoding` says. A root is a candidate already.

**Acceptance: the builder writes the tests, runs each check and reports it, and the code read runs them again.**
- **Cases**, in `tests/test_promotion_scan.py`, built as its cases are, one test each, the two rules giving the same carrying commits for every promote line in the head's log, and the old rule carrying each:
  - §1's first case: a gitlink to a blob holding the line, on a side branch merged with `-s ours`;
  - the same, with the fixture repository's config `diff.submodule=log`;
  - one gitlink at `log.jsonl` changed to another that names a blob holding the line, with a `.gitmodules` naming `log.jsonl` with `ignore = all` committed in the head and present in the work tree;
  - a gitlink to a tag object whose message is the line;
  - an ordinary commit adding the line, with the fixture repository's config `i18n.logOutputEncoding=UTF-16`.
- **An exception from either rule fails the test, as an assertion, and does not error it.** Otherwise a mutant that raises would show only as an error.
- **The mutant test gains four mutants**, each found by a case where the rules differ or the new rule raises:
  - (6) without the fourth clause;
  - (7) without `--submodule=short`;
  - (8) without `--ignore-submodules=none`;
  - (9) without the encoding setting.

  Its name may change to say nine. P's five stay as they are.
- **Its size.** Both files are counted. `main` at `82e87950` counts 10,045 lines. With the pace commits cherry-picked onto it, counted the same way (`judge.judge.counted_lines` over `judge/scope.json`'s `counted`), it counts 10,230, which leaves 138 under the rows' bound (10,368) and 220 under the cap (10,450), less what open `LANE-` proposals add (none was open at `82e87950`). Counsel's estimate (OPINION): the five cases, the four mutants and the exception rule take about 50 lines, and `judge/judge.py` one or two. The builder prints the room before writing, as `gitlink-build.md` reads it, and keeps within it.
- **The tests leave nothing in the checkout.** After the scan tests and after `unittest discover`, `git status --porcelain --ignored` lists nothing but the session's scratch directory and `__pycache__/` directories. `tools/jack`'s check runs the tests and the pins at once, and a test that wrote under the checkout raced the pins' copy of it (runner #2012, F1).
- Everything else of P §2's acceptance holds unchanged: `tests.test_promotion_judge`, all 15; `tests.test_promotion_scan`, the history test included when `JACK_SCAN_HISTORY` is `1`; `unittest discover`; `pins/run.py`, every mutant KILLED.

## 3. The code, and his push

As for P §2, so here. Both files are in `judge/` and `tests/`, and `judge/` is the trusted base. So the law is P §2's: this text; a cold read of it by the other family; his grant by hash; a builder's code written to it after that grant (CHARTER A2 clause 10; SPEC §10.8); a cold read of that code by a family other than that of any builder on the branch; his push.

**The build.** After his grant of this text is on `main`, and after his pace push, a builder writes §2 on the push branch `GITLINK-20261218-push`, by `transcripts/sessions/gitlink-build.md`:
- only once `main`'s `judge/judge.py` and `tests/test_promotion_scan.py` have the two sha256 above;
- in one or more commits, each with `Proposer: builder <model> runner-issue-<n>`;
- changing `judge/judge.py` and `tests/test_promotion_scan.py`, and nothing else;
- with no `tools/jack` verb and no pull request.

**The code read.** A reader of a family other than that of any builder whose commits are on the branch reads it cold, by `transcripts/sessions/gitlink-code-read.md`, and runs the acceptance checks again. On PASS it adds one commit holding only `transcripts/REVIEW-GITLINK-20261218-code.md`, which begins `VERDICT: ACCEPT` (or `… WITH OBLIGATIONS`), then `Reviewed tree: <the builder's head, in full>`, then `Reader: reviewer; model <model>; <time>`. On FAIL it writes nothing, and the build is filed again to mend.

**His push** is a paste counsel cuts when the read is on the branch, shown to the adviser before it reaches him. It pins the builder's head, the review commit and the two files' sha256 there. With the branch fetched afresh, it checks:
- the branch's head is the review commit, and its parent the builder's head;
- the two files have the named sha256, and the review accepts with `Reviewed tree:` that head;
- `main`'s two files still have the sha256 of this text's header, the bytes the builder started from;
- the branch it builds counts within `judge/scope.json`'s `cap`.

It then builds the local branch `GITLINK-20261218-push` as `origin/main` with the builder's commits cherry-picked onto it, in a detached worktree, leaves his `main` as `origin/main`, and runs `tools/jack push GITLINK-20261218-push --review <the review file>`. `judge/scope.json` does not change, so the push opens no layer.

## 4. The order

1. This text lands, with `transcripts/sessions/gitlink-build.md` and `transcripts/sessions/gitlink-code-read.md`.
2. Once his pace push is on `main`, so that `main`'s two files have the sha256 of this text's header, a model of another family than counsel's reads it cold (`review-brief.md`, window `GITLINK-20261218`): its room is cut from `main`, and the code this text is about must be in it. A FAIL comes back to counsel.
3. On an accepting read, his grant paste checks the read again and enters his grant of this text, and nothing more.
4. When his grant and his pace push are both on `main`, counsel files `gitlink-build.md`, and, when the branch is pushed, `gitlink-code-read.md`. A FAIL of the code read files the build again.
5. When the code read has passed, counsel cuts his push paste, and the adviser reads it before it reaches him.

Not in this text: the template wording of runner #1988's NOTE and runner #2012's F4, and the mutant pins as a reviewer's row (P §3, by 23 December). Each goes in a later text.
