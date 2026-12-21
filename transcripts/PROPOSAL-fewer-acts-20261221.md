<!-- Counsel's proposal, 21 December 2026, asked by the adviser (ADVISER 1105) in place of the grant runner (ADVISER 1104). It binds nothing: neither change goes to him before the adviser's read, and each that relaxes a control needs his word in terms. -->

# Two changes that would reach his acts

**The count they answer** (ADVISER 1104, its table). From 7 to 21 December he made 15 acts by paste: 11 grants (seqs 10670 to 11991) and 4 pushes (11466, 11576, 11764, 11836). Change A would have saved 2 of them, and change B 1 (corrected from 2 on the adviser's read, ADVISER 1107). Seven of the 11 grants were of law, fixes and installs, which neither change reaches. The adviser counts how many of those seven were forced by faults in earlier texts (ADVISER 1105).

## A. His grant and his push in one paste

- **Today.** A text that changes the trusted base takes two pastes: his grant (for instance seq 11795, the gitlink text), and after the build, the read and the proposal, his push (seq 11836).
  - The push paste is pinned to bytes he could be shown: `push-gitlink.sh` names the builder's head `4a704b59`, its base on main, the review commit `cb391923`, and the SHA-256 of `judge/judge.py` and `tests/test_promotion_scan.py` before and after.
- **The change.** One paste, cut when the text is on `main` with its accepting outside read, does both.
  - It enters his grant.
  - Then it waits for the build and its code read.
  - Then it pushes.
- **What stands in for the pins.** It cannot name bytes that do not exist yet. In their place it would check gates when it pushes:
  - the branch the text's row names;
  - a code read on its head, `VERDICT: ACCEPT…`, whose `Reviewed tree:` is the writer's head and whose reader's provider differs from the writer's and from counsel's;
  - `git diff --name-only origin/main...HEAD` listing only the row's **May change** and the review file;
  - every check the verb's own push makes today (`push_read_gate`, the self-check, the pins).
- **What it relaxes.** The push would rest on gates alone, with no hash he was shown. That is a relaxed control, and so it is his in terms, as the adviser says (ADVISER 1105). A middle form keeps the hash: the paste enters the grant, then stops, and prints the bytes when they exist, for him to answer with one word. But that word is an act, and it saves nothing.
- **Saved:** 2 in the fortnight (PACE and GITLINK). CAP and CAP2 took grant and push at adjacent seqs (11465 and 11466; 11575 and 11576), as one paste each already.

## B. A standing text for maintenance rows

- **Today.** Each small row needs its own text, an outside read of it, and his grant: the maintenance text (seq 11991) and scan-pins (pending) for a few dozen lines each.
- **The change.** One text, `transcripts/BRIEF-STANDING-*-draft.md`, granted once. His grant's subject says in terms that later rows enter under it, without a grant each. A row then enters as follows:
  1. **Its row.** Counsel appends one row to the standing text's rows file (`transcripts/STANDING-ROWS.md`) by an ordinary counsel proposal. A row gives the item, the branch, the party, **May change** (paths), and a bound on counted lines added.
  2. **Its read.** A reader of another family than counsel's reads the row cold before it is built, by a template of the standing text. Its accepting review of the row file at that commit is on `main` before any build. This takes the place of the outside read and his grant.
  3. **Its build and code read**, by the standing text's templates, as for any lane row.
- **What a row may change.**
  - Only paths under the writer's party in `judge/scope.json`.
  - Never `kernel/`, `kernel2/`, `judge/`, `.github/workflows/`, `SPEC.md`, `CHARTER.md`, `tools/runner/` or `tools/jack`.
  - At most 60 counted lines added, and within the cap and the rows' bound (BRIEF-CAP2-20261216's 10,368).
  - No act of his: a row that needs his push, fix or install is not a standing row.
- **What refuses a row outside it.**
  - **In code, today:** only the judge. `TRUSTED` (`judge/judge.py` line 25) refuses a lane proposal under the trusted base, and `judge/scope.json`'s parties refuse paths outside the proposer's party.
  - **In the templates and the reads, not in code:** `CHARTER.md`, `tools/runner/`, `tools/jack` and the 60-line bound. `CHARTER.md` lies under no party, so a lane proposal touching it is already refused by the parties check. NOT CHECKED: that the judge refuses it in that form.
  - To make the rest code would be a change under `judge/`, which is a push of his. Counsel would put that in the next text that already takes his push, not in a text of its own.
- **What it relaxes.** Rows built with no grant of his each. That is his in terms, in the one grant of the standing text (ADVISER 1105).
- **Saved:** 1 in the fortnight, scan-pins. MAINT's first row changes `tools/runner/herald.sh`, which B's own list bars, so MAINT's grant would still have been needed (ADVISER 1107, FIX 1). Then one grant for each such row after. The reads stay, as reads by models, and are not his acts.
- **It is an amendment.** "Code is written to a text he has read (A2.10). That text is either a piece's text … or a row of §4" (`transcripts/RECUT-C2-reversible-20261215.md`, line 21). A row appended after his grant is in no text he read. Counsel finds no words, in the charter or in that text, by which a grant "in terms" admits later rows. So B needs an amendment of A2 item 10, by A2 item 7's two acts and a wait.
- **And it waits on code.** Nothing in code keeps a standing row off `tools/jack` or `tools/runner/`: `scope.json` gives the builder `tools/` whole. The adviser holds B until a refusal is in code, which is a `judge/` change and a push of his (ADVISER 1107, BLOCK 2).
- **So B's price** is an amendment and a push, for 1 grant in the fortnight. Counsel does not recommend it at that rate.

## What is drafted, and what is not

- **This proposal,** for the adviser's read.
- **Not drafted:** the standing text itself, its rows file and its three templates, which would come from `maint-*.md` and `scan-pins-*.md`; and A's paste, which would come from `push-gitlink.sh` and `grant-maint.sh`.
- Whether either is drafted, and in which form, waits on the adviser's read of this and then on his word where it is needed.
