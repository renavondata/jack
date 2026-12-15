# Session prompts

The texts the runner on steel hands to a session, kept in the record so that a change to how a party is asked
to act is a proposal like any other (counsel's path, read by anyone, merged by the herald) rather than a file
on a machine. `renavondata/opencode-runner`'s `diary.yml` and `herald.yml` read them from `origin/main` of this
repository at dispatch time. Placeholders in braces are filled by the dispatcher: `{N}` the stream number,
`{STAMP}` the UTC stamp `YYYYMMDDTHHMM`, for `repropose.md` `{BRANCH}`, `{KEY}`, `{PARTY}`, `{TITLE}`, and for
`due-resolve.md` `{PARTY}`, `{MODEL}`, `{NOW}`, `{COUNT}` and `{LIST}` (the writs the dispatcher computed as due).

- `stream-forecast.md` — the reviewer forecasts the freshness window two hours ahead for the six datasets of
  BRIEF-C2a §Scope (Amendment 2: hourly, at twenty past).
- `due-resolve.md` — a party resolves every writ the diary computed as due at the tick: freshness windows that
  have ended, races run, proposals whose first tests run has finished, any claim within two hours of its
  deadline — each by the procedure for its type; the diary lists them in the issue with their UTC instants and
  routes the builder's to the reviewer and everyone else's to the builder (hourly, at ten past). It supersedes
  `stream-resolve.md`, which is kept for the record: on 2 and 3 November sessions asked to work out what was due
  found nothing against a live window, and four writs expired while `status.py` printed ESCALATED and nothing was
  filed. A line that is not decided by evidence the session produces is left undecided and reported, never guessed.
- `stream-resolve.md` — the builder resolves the freshness forecasts whose window has ended (hourly, at ten past;
  superseded by `due-resolve.md`).
- `repropose.md` — a party re-enters a stale pull request's content and entries on a fresh prefix.
- `build.md` — the builder builds to named texts on `main` on a named branch (`{TEXTS}`, `{BRANCH}`, `{MODEL}`,
  `{WINDOW}`); filed by counsel through the courier's acts job in its template form, so that a builder-keyed
  session's prompt is always a text on `main` and never a body counsel wrote (C2c-1). Before the window opens the
  branch is pushed and not proposed: the deliverables ride the opening push (BRIEF-C2c-1 §2); after it, a proposal.
The templates in this directory are procedure (the sovereign's ruling of 9 November, 14:02 HKT): counsel proposes changes to them with readers' reads, and no read of the sovereign's precedes a session filed from them; what the sovereign reads before a build is a deliverable text — a brief, a window file, a runner text. For the lane's rows, `transcripts/RECUT-C2-reversible-20261215.md` §3 has counsel's templates take no outside read and no hold.

- `pins.md` — the reviewer writes the pins the named texts name, each twin passing on the builder's pre-built
  branches merged into the reviewer's worktree, each mutant the present code or the variant the text names; the
  same placeholders and the same rule on where the branch goes (C2c-1; filed by counsel through the courier's
  template form).
- `review.md` — the reviewer reads the named texts on `main` and, on PASS, writes and proposes the review file the
  opening gate reads (`VERDICT:` first, `Reviewed tree:` a commit on `main`; BRIEF-C2c-1 §2, precondition 3), under
  the reviewer's key; always a proposal, the file being a transcript (C2c-1; the same placeholders; filed by counsel
  through the courier's template form).
- `assemble.md` — the builder assembles a window's opening push branch `push-<window>` once the decision its window file's
  `opens` names is on `main`'s log: `reviewer-<window>-pins` — checked to hold every `builder-<window>-*` head — brought in as one trailered commit, conflicts under the merge rule, the
  one trusted-base change the brief allows (`judge/scope.json`'s `cap` at the file's `numbers.counted_cap`, SPEC §10's block and the
  cap's history clause), the opening note `transcripts/PUSH-<window>-opening.md`, tests, pins and the count against the cap; pushed,
  never proposed — the sovereign's `jack push <branch> --opens <window>` moves `main` (BRIEF-C2c-1 §2, §7; the same placeholders;
  filed by counsel through the courier's template form).
- `code-review.md` — the reviewer reads the assembled push branch cold against the texts and, on PASS, commits
  `transcripts/REVIEW-<window>-code.md` on that branch for the sovereign's `--review` (RUNBOOK, `jack push`; C2a-prime's precedent);
  not proposed (the same placeholders; filed by counsel through the courier's template form).
- `review-brief.md` — the reviewer's gate review of `transcripts/BRIEF-<window>-draft.md` for a window that has a brief and no
  window file (C2a-prime, C2b): on PASS, `transcripts/REVIEW-<window>-<stamp>-<family>.md` proposed under the reviewer's key
  (placeholders `{WINDOW}`, `{MODEL}`, `{BRANCH}`, `{STAMP}`, `{NOW}`; no texts list, so the courier needs no window file).
- `review-reland.md` — a review already written by `{MODEL}` is re-landed byte for byte under a file name of its own, when
  `main` does not hold it as the commit that added it left it (13 November: two reviews given one name, one written over the
  other). One script, no read and no judgement; the same placeholders, and the session's own model is the template's.
- `c2b-build.md`, `c2b-pins.md`, `c2b-code-review.md` — C2b's window code on its opening push (BRIEF-C2b Amendment 10 clause 5):
  counsel's base `push-c2b-base` is C2a-prime's opening branch with the two trusted-base changes in one commit (the precedent of
  `1c1b27f`); the builder merges it, integrates the pre-built code on `builder-c2b-push-2` and makes it say the amended criteria,
  within its own paths (the first cut, `builder-c2b-push`, rewrote the tests workflow and is abandoned); the reviewer writes the
  pins on `reviewer-c2b-pins`; counsel cuts `push-c2b` from that with the opening note; the reviewer reads `push-c2b` cold and
  commits `REVIEW-C2b-code.md` on it. Pushed, never proposed; used once.
- `c2a-prime-build.md`, `c2a-prime-pins.md`, `c2a-prime-code-review.md` — the rebuild of C2a-prime's window code, its tests and its pins after the
  sovereign's read (his choice of 11 November; COUNSEL-OPEN row 54): the first build was written on 4 November before his read (seq 3432), and no
  session of these templates reads the branches that hold it. Each session first prints the sovereign's own `decision` entries from seq 3432 on and
  checks that the texts' bytes are those of draft v7 (`8a70dc8a`), and writes nothing to a text no entry of his states he read — the check row 53
  owed. Counsel's base `push-c2a-prime-base` is `main` and the one trusted-base commit (the cap at 8400, SPEC §10's block and clause); the builder
  merges it and builds §The code on `builder-c2a-prime-rebuild`; a reviewer of another family writes §Pins' pins on `reviewer-c2a-prime-rebuild-pins`;
  counsel sets `opening-c2a-prime-rebuild` at that branch's head; a reviewer of another family than the builder's reads it cold and commits
  `REVIEW-C2a-prime-code.md` on it. Pushed, never proposed; used for this rebuild only.
- `c2b-rebuild.md`, `c2b-rebuild-pins.md`, `c2b-rebuild-code-review.md` — the rebuild of C2b's window code, its tests and its pins after the
  sovereign's read (his entry after seq 4634): the first build was written from 3 November before his read of the brief, and no session of these
  templates reads the branches that hold it. Each session first prints the sovereign's own `decision` entries from seq 4634 on and checks the
  brief's SHA-256 (`4fc0422a…`), and writes nothing to a text no entry of his states he read. The base is `builder-c2b-3`: C2a-prime's opening
  branch `opening-c2a-prime-3` and the trusted-base change applied by his own hand (`826a5ad8`, seq 4634); the builder builds
  there, merging no `main` (the opening paste brings it in); a reviewer of another family writes the pins on `reviewer-c2b-3-pins`; counsel sets `opening-c2b-3` at that branch's head; a
  reviewer of another family than the builder's reads it cold, the read gate on `main` among it, and commits `REVIEW-C2b-code.md` on it.
  Pushed, never proposed; used for this rebuild only. `c2b-build.md`, `c2b-pins.md` and `c2b-code-review.md` built on the first build and are
  not used again.
- `fix.md`, `fix-reviewer.md` — the builder, or the reviewer, makes the fix a named counsel text on `main` specifies (`{BRANCH}` names both the branch and the text, `transcripts/{BRANCH}.md`), within its party's paths and the text's own **Paths**, and proposes it. Before anything else the session looks for a `grant` of his on `main` that reads the text at its SHA-256 (A2.10), and stops without one. Today nothing but the session checks this: a gate in the courier is drafted on the runner (`counsel/fix-gate`) and is not merged. Every fix runs the same four checks: unit tests, pins, the kernel count and the counted lines. His read of the text is the only read before the herald merges the fix on green: no reader reads its code, and the tests and pins are its check. So a text for these templates names its **Paths** narrowly and says what its checks must show. Filed by counsel through the courier's template form, with `branch` and `model` (23 November: no template on `main` fitted a small fix, so FIX-20261122 had to go into the trusted base instead).
- `fix-propose.md` — the builder proposes, unchanged, a fix that a `fix.md` session built and pushed without proposing (`{BRANCH}` names the branch and the text, as for `fix.md`). It checks his grant of the text by its hash, that the branch's change lies within the text's **Paths**, that the text's **Acceptance** fixes every changed path by its blob identifier (it stops for a text whose Acceptance does not), that every finished identifier the Acceptance gives holds at the branch's head, and that each changed path keeps its mode (or is `100644` if new). It checks that no proposal of the branch exists, merges `main` if it must, and runs the verb at the branch's own `HEAD`; if an earlier session of it pushed the proposal and did not open the pull request, it opens it (`OPENED`). It runs no test of its own: counsel files it only on the `fix.md` session's report that every check held. First used for FIX-20261207-proposal-check, whose session (runner #1719) reported every check held and pushed without proposing.
- `fix-piece.md`, `fix-piece-read.md`, `fix-piece-pins.md` — the lane's pieces L1a to L1e (re-cut `transcripts/RECUT-C2-20261206.md` §3; ruling `transcripts/RULING-20261206-pieces.md` order 4). `{BRANCH}` names the piece's text, `transcripts/{BRANCH}.md` (the hands' code may be public by his grant at seq 10670, order 5); the courier files each template only on his grant of that text, by its hash, as for every `fix-` template. `fix-piece.md`: the builder builds the hand's body under `tools/runner/` and its shell, reading the runner's files only by `gh api` at the commit the text names, merges `main` before the read, pushes and does not propose; mends a failed read; opens the pull request if its proposal entry was pushed without one; proposes only when the branch's last commit is a passing review, by a reviewer of another family, of the commit before it. `fix-piece-read.md`: that reviewer reads the body, shell and tests cold and commits `transcripts/REVIEW-{BRANCH}-code.md`, PASS or FAIL, to the branch (worktree `{BRANCH}-read`). `fix-piece-pins.md`: once the body is on `main`, the reviewer writes the text's pins and proposes them (worktree `{BRANCH}-pins`); counsel's reading of H2, from re-cut lines 20, 33 and 42, is that its read covers the body, the shell and the builder's tests, and the pins' check is their mutant killed (line 34, item 2). Counsel files a reader after each `fix-piece` session whose report ends `PUSHED`, and no new `fix-piece` session until that reader's report ends `READ PASS` or `READ FAIL`. After `UNFINISHED`, counsel files the builder again, not a reader. A reader that stops is filed again only when what stopped it can change; one that stops with `no build`, or because the branch's text is not `main`'s, sends counsel back to the builder, and one that stops with `same family` sends counsel to a reader of another family. After `STOPPED`, counsel reads the reason before filing anything. After the builder's `PROPOSED` or `OPENED`, the herald has the piece, and counsel files `fix-piece-pins.md` once it is on `main`. For `fix-piece-pins.md`: after `PROPOSED` or `OPENED` the herald has the pins; after `UNFINISHED`, counsel files the pins session again; after `STOPPED`, counsel reads the reason. Each session removes its scratch directory first and last, and resumes from what a cut-off session pushed, discarding what it left uncommitted or unpushed.
- `lane-build.md`, `lane-read.md` — the lane's rows (`transcripts/RECUT-C2-reversible-20261215.md` §3 and §4, with the two rows `transcripts/BRIEF-CAP-20261215-draft.md` gives): the builder builds one row within its **May change** and proposes it only after a reader of another family passes its code; `{BRANCH}` names the row's branch. Each checks his grant of the text its row is in, by its hash; the courier checks grants only for `fix` templates.
- `c2a-3-table.md` — the reviewer computes the second promotion replay table, `spec/vectors/promotion-replay-c2a-3.json`,
  that BRIEF-C2a-3's §The code orders, with the marked rows' second runs, and proposes it with its driver (`{BRANCH}`,
  `{MODEL}`; one session, filed by counsel through the courier's template form; the adviser recomputes the table).
- `c2a-3-build.md` — the builder builds the code of C2a's third window for the sovereign's push branch: the six changes
  to `judge/status.py` that BRIEF-C2a-3's §The code orders, and their tests (`{BRANCH}`, a branch of the session's own;
  `{MODEL}`). It runs no verb and proposes nothing: it publishes its commits to `opening-c2a-3`, which he published.
- `c2a-3-pins.md` — the reviewer writes the eight pins of BRIEF-C2a-3 §Pins and re-aims the pin `replay_drift`, on the
  sovereign's push branch (`{BRANCH}`, a branch of the session's own; `{MODEL}`). It runs no verb and proposes nothing: it
  publishes its commits to `opening-c2a-3`, after the builder's.
- `c2a-3-code-review.md` — the reviewer, of another family than the builder's, reads the code, tests and pins on
  `opening-c2a-3` against BRIEF-C2a-3 and, on a pass, publishes `transcripts/REVIEW-C2a-3-code.md` to that branch, the
  file the opening push names (`{BRANCH}`, `{MODEL}`, `{NOW}`). It runs no verb and changes no code.
- `c2a-3-replay.md` — the reviewer replays the changed evaluator on `opening-c2a-3` against every row of the second
  table and every commit of `main`'s first-parent chain after it, and extends the record
  `transcripts/evidence/promotion-replay-c2a-3-check.jsonl` on that branch, which the opening note reads (`{BRANCH}`,
  `{MODEL}`). A later session continues the record; it runs no verb and changes no code.
- `evidence.md` — the builder produces a window's evidence files (acts, escalations, runner) with the scripts
  under `tools/evidence/` and proposes them (C2c-1; counsel files it through the courier's acts job, daily and
  before a promotion — an issue on the runner, within the grant of seq 2131; `{WINDOW}`, `{STAMP}`, `{NOW}`,
  `{MODEL}`).
