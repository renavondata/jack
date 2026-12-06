# Study: where the lane comes under the law (counsel, 6 December 2026)

For ADVISER.md 541's request, before one question goes to him. One page. Facts are checked at `main` `87d91995` unless marked *estimate* or *opinion*. "Under the law" here means: the job's code is in jack's tree, it changes only by a judged proposal, and the runner executes `main`'s code by hash.

## The courses

- **(A) As recorded:** C2b (its own amendment first: rebuild, code read, cap), then C2c-1, C2c-2, C2c-3, then C3 (RESEARCH-meta-jack §3).
- **(B) As (A), with C2b and C2c-1 as one window:** one amendment of his, one build, one read cycle.
- **(C) Re-cut:** what remains of C2 goes in small pieces, each with a brief of about 1,000 words, the lane first. **L1** is the runner's jobs in the court, plus lane items 1, 2, 16 and 17. Then the remaining content of C2b, C2c-1, C2c-2 and C2c-3 (the election, windows as data, `wish` entries, the bootstrap) goes in pieces, in an order for him to approve.

## Each lane job, by course

| Job | (A) | (B) | (C) |
|---|---|---|---|
| Counsel courier (sign, act) | C2c-1 (BRIEF-C2c-1 line 69; B6) | the combined window | L1 |
| Herald (merge) | stays a `hand: sessions` row in C2c-1's map (line 69); no window moves it before C3 | same as (A) | L1 |
| Diary (files sessions; timer on steel) | same as the herald | same | L1 |
| Session runner (`run.yml`) | same | same | L1 |
| Re-proposer (`repropose.yml`) | same | same | L1, which also re-proposes counsel's pull requests (lane item 16) |
| His holds of the diary | unrecorded hand acts; C2c-1 prices his repairs (B5) but does not record holds | same | L1: a hold file on `main` that the diary reads (lane item 1) |
| Stale log appends | in no brief | same | L1 (lane item 2) |
| Steel's units, and his restarts | outside; C2c-2's monitor (B7) observes `HASHES` | same | L2, with the monitor: unit files in the tree and a drift check; *to design* |

## Wall-clock, from this period's actuals

- C1b promoted 1 Nov (seq 337); C2a opened 1 Nov (seq 367); its fix came 17 Nov (seq 5563).
- C2a-prime opened 17 Nov 12:50 and was dead in 42 minutes; its veto came 18 Nov, its fix 4 Dec (seq 10465).
- C2a-3 opened 5 Dec 10:50 and was promoted 6 Dec 08:57: **22 hours in the window, 35 days from C1b's promotion.**
- The time went in preparation, waiting out dead windows' stated ends, amendments, reads and lane faults, not in windows that ran. RESEARCH §3.8 had priced C2b to C2c-3 at "about three weeks"; C2a alone took five.
- ***Estimates.*** **(A):** four sub-windows at one to five weeks each, so the bootstrap in roughly 1–5 months. The courier comes under the law at C2c-1 (~3–10 weeks); the other jobs get no date. **(B):** saves one preparation cycle (~1–2 weeks); a failure re-runs both halves. **(C):** L1 in about two weeks (one short brief, one read, one build, one code read, a window of at most 7 days). The rest is unpriced until it is re-cut.

## What a re-cut touches

1. **Forecasts.**
   - Counsel's X2, X3, X6, X7, N2 and N11 are on C2b's exit or timing (seqs 638, 639, 815, 1559, 2553, 2562), and N3 is on C2c-1's end (2554); CHARTER lines 445–446 list them as interests.
   - They resolve by their own texts; a re-cut will likely make most of them lose. That is a cost to counsel's score, honestly booked, not a reason to keep the cut.
   - N7, N8 and N10 read "some window" and are untouched.
2. **Code.** `judge/status.py` line 284 has `WINDOW_NAMES = (… "C2a-3", "C2b")`, so a new window's name is a code change under the law. `transcripts/windows/C2c-1.json` is superseded or reused.
3. **Texts.** BRIEF-C2b-draft (14,622 words, Amendments 1–13) and BRIEF-C2c-1-draft (17,874 words, v20) are superseded, kept in history, not deleted. RESEARCH §3 is the plan he accepted on 7 Nov, and his decision replaces it.
4. **The charter.**
   - §8 names only C2, with its exit (line 119), and that is unchanged.
   - The sub-windows appear in the charter only inside A6's text: as places named for later items (lines 422 and 424, C2c and C2c-3) and as forecast interests (445–446).
   - *Opinion, to be checked:* a re-cut is his decision, recorded as a `decision grant` naming the re-cut text, and needs no amendment. Unchecked: whether a pure lane move like L1 needs a window at all or only a `push` with reads (SPEC §10), and whether A6's references bind.

## Opinion

His priority, "everything under the law", and the recorded cut pull apart. Under (A) the jobs that failed this weekend have no date. (C) puts them first and is the only course of the three that answers his priority within weeks. Its cost is counsel's forecasts and a re-plan; its risk is a new plan drafted by the same counsel whose last plan ran five weeks behind. That risk argues for capping each piece's brief, not for keeping (A).
