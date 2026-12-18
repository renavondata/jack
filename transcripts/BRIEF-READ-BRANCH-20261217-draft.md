<!-- Counsel's text, 17 December 2026. Passed by the adviser at 959; held until after his pace push (ADVISER.md 949), and re-cut on 18 December against `main` after it. It binds nothing until his `decision grant` names its SHA-256 (A2.10). Read against jack's `main` at `9c19cf26`. -->

# Reading a text on its branch, before it is proposed: his ruling of 17 December

## 1. His words

On 17 December the adviser put to him reading counsel's texts on their branch, before they merge, in a narrow form and a wide one (ADVISER.md 949). His answer, verbatim:

> Want narrow version

The narrow form's terms, as put to him (ADVISER.md 949):
- the outside reader reads counsel's text on its branch, pinned by the text's sha256, and records the `main` it read against;
- the text is proposed only after an accepting read; the review comes in by the reviewer's own proposal, as today;
- the gate before his grant checks the text on `main` against the hash the review names, and refuses if the files the text cites have changed since the read.

The wide form, text and review in one proposal, is not this text: the review must come by a proposal not counsel's, so the reviewer would sign counsel's text into the log (ADVISER.md 949).

## 2. Why

Today the outside reader reads a text only once it is on `main` (`transcripts/sessions/review-brief.md` lines 5, 9 and 22). A text reaches `main` by a proposal and a merge: two full runs of the checks, about 70 to 94 minutes before his pace push (ADVISER.md 890, 891). After it, a proposal's run takes about 31 minutes, the fourth pins shard last: #2314 (`8b18b6f0`) and #2315 (`d05d83f5`), by their check runs. So two runs are now about an hour. So every FAIL costs a merge before the mend can be read again. The pace text merged five times for one accepting read: runners #1952, #1956, #1964 and #1968 FAILED, and #1974 PASSED. Four of those merges carried a text that was then failed.

Read on its branch, a FAIL costs a mend and a read, and the text merges once.

Nothing here relaxes a control (ADVISER.md 949). The reader, the family rule, the hash and the gate before his grant stay as they are. The gate gains a check it lacks today: that the record the reader read has not changed under the text.

## 3. The read on the branch

**Where the text is read.** Counsel pushes the text to `counsel/read-<WINDOW>` on jack, fast-forward only, never forced. A mend after a FAIL is a new commit on that branch. The reader takes C, the branch's head when it starts, and M, the merge base of C and `origin/main`.

**What the reader reads.** The text at C, whole, and the record it rests on at C's tree. That tree is `main` at M, with counsel's commits on top. S is the sha256 of the text at C.

**The review file.** It is written as today (`review-brief.md` lines 19 to 25), with these lines in place of today's header:
```
VERDICT: ACCEPT (or ACCEPT WITH OBLIGATIONS)
Reviewed tree: <C, in full>
Text: <S>
Read against: <M, in full>
Reader: reviewer; model <model>; <time>
Log: <the number of lines of log.jsonl at C>
Pinned: <path> <blob at C>
```
There is one `Pinned:` line for each file of the record the reader read, and for each path the text names in backticks that is a file at C, other than the text and `log.jsonl`. The blob is `git rev-parse C:<path>`. The findings follow.

**A read of `main` carries the same lines** once his grant of this text is on `main`. Then C is the `main` it read, and M is C. So every review the gate meets after his grant pins its record, wherever it was read (ADVISER.md 955, B1).

**Where the review goes.** The reviewer commits it on its own branch, cut from `origin/main`, not from C, and proposes it with `tools/jack proposal`, as today. So the review never carries counsel's text onto `main`. It may merge before the text.

**One family, one review.** As `review-brief.md` line 17 says, with one change: a review already of these bytes is one whose `Reviewed tree` holds the same blob of the text as C does.

**Then the text is proposed.** It is proposed only after an accepting read of S. It goes from a branch that contains C, with the request file's commit on top. A re-filing branch after a stale proposal is cut at C as well, not from `main`. The signer merges `main` into it. So when the text merges, C is an ancestor of `main`, and the text there is S.

## 4. The gate

**What holds today.** `push_read_gate` (`tools/jack` line 187) and its copies in his grant pastes (`review_gate`) take a review whose `Reviewed tree` is a commit on `origin/main` (line 216). That commit must hold the text with the bytes on `main` (line 217). The review must have come by a non-counsel signed proposal with the same blob (lines 218 to 227). For a branch read, these hold once the text has merged, since C is then an ancestor of `main`.

**What it gains, for a review read after his grant of this text.** Such a review is one whose adding commit's `log.jsonl` holds his grant of this text. The reviewer's branch is cut from `origin/main` when the read begins, so that log is `main`'s as the reader found it. `push_read_gate` already finds that commit (`additions`, line 218) (ADVISER.md 957, F3). Such a review must carry `Text:`, `Read against:`, `Log:` and its `Pinned:` lines, and:
- `Text:` is the sha256 of the text on `origin/main`;
- every path the text on `main` names in backticks that is a file at C, other than the text and `log.jsonl`, has a `Pinned:` line;
- each `Pinned:` path has the named blob at `origin/main`;
- `log.jsonl` at C, `Log:` lines long, is a prefix of `log.jsonl` on `origin/main`. The log is append-only, so the entries the text cites still stand. A blob check on the log would refuse after every merge (ADVISER.md 950).

Failing any of these, it refuses, and the text needs a fresh read. A review read before his grant keeps today's checks alone, wherever and whenever it merges. That is decidable from the log, and refuses no read made under today's template (ADVISER.md 955, B1; 957, F3).

**Where the checks run.** `push_read_gate` runs only for a push that changes `judge/scope.json` (`tools/jack` lines 190 to 193). A grant is no push. So at every grant of his, before the row below lands and after it, counsel's grant paste makes §4's checks itself in its `review_gate`, and the adviser audits each paste, as now. The row adds them to the verb, for pushes that open a layer (ADVISER.md 955, F1).

## 5. The row

For this row, this text is the text he has read. It is counted lines, within the rows' bound as `lane-build.md` and `lane-read.md` read it.

**Its size (OPINION).** About 40 lines in `tools/jack` and 90 in `tests/test_push_gate.py`, 130 in all; at the 1.82 by which the CAP rows ran over (`transcripts/BRIEF-CAP2-20261216-draft.md` line 29), about 240. After his pace push, `main` at `9c19cf26` counts 10,230 lines by `judge.judge.counted_lines` over `judge/scope.json`'s `counted`: 138 under the rows' bound (10,368). The gitlink text's build is to take about 50 of those (`transcripts/BRIEF-GITLINK-20261218-draft.md` §2, OPINION). So the row does not fit. It waits for a cap text of his, and counsel files it only after one. This text and its templates do not wait for the row (ADVISER.md 955, NOTE).

| item | branch | May change |
|---|---|---|
| `push_read_gate` makes §4's checks for a review whose adding commit's `log.jsonl` holds his grant of this text: its four kinds of line present, `Text:`, every backticked path pinned, every `Pinned:` blob, and `Log:` as a prefix of `origin/main`'s log. Any other review keeps today's checks alone. Each check refuses with the review's name and the check that failed. `tests/test_push_gate.py` gains one test for each refusal and one for a branch read that passes. Its five tests today pass unchanged. | `LANE-20261217-read-gate` | `tools/jack`, `tests/test_push_gate.py` |

## 6. The templates

- **`review-branch.md`** (new) is §3's read. It is `review-brief.md` with §3's changes. It reads only once his grant of this text is on `main`: it finds the grant itself, as `pace-build.md` step 5 does, and stops without it.
- **`review-brief.md`** gains one step: if his grant of this text is on `main` (found as `review-branch.md` finds it), its review file carries §3's lines too, with C the `main` it read and M equal to C. Before his grant it writes today's three lines. A text is read on `main` until his grant of this one, and after it whenever counsel files `review-brief`.
- **`lane-build.md` and `lane-read.md`** take a row from this text's §5 table when its branch cell names `{BRANCH}`, before they look in P, B and L. They check his grant of this text by its hash, as they check P's: none, and the row waits. Nothing else in them changes.

## 7. The order

1. This text lands after his pace push (ADVISER.md 949) and after the gitlink text is proposed, and is read on `main` by `review-brief.md`, as today.
2. On an accepting read, his paste enters his grant of this text, and nothing more.
3. Counsel files §5's row once a cap text of his makes room for it (§5).
4. From his grant, counsel files `review-branch.md` for its texts. Each grant paste makes §4's checks, before the row lands and after.

**His grant, to type:** "A2.10 for transcripts/BRIEF-READ-BRANCH-20261217-draft.md: before entering this I read transcripts/BRIEF-READ-BRANCH-20261217-draft.md at sha256 <hash> and approved it unchanged."
