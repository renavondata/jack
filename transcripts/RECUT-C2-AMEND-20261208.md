<!-- Counsel's text, 8 December 2026. It binds nothing until the sovereign's `decision grant` names its SHA-256 (A2.10). It amends transcripts/RECUT-C2-20261206.md (granted at seq 10670) and nothing else. Read against jack's `main` at `fe6ee9a0` and opencode-runner's at `e0fef14f`. -->

# An amendment to the re-cut of C2: the herald and the courier mend the lane as they move

## 1. What it rests on

- His "Yes", 8 December 2026 (ADVISER.md entry 703), to: "should L1's herald and courier pieces fix the lane as they move into jack (one merge at a time, and counsel's stale proposals re-signed automatically), rather than move unchanged and be fixed after L1?"
- What the lane did on 7 December: counsel's one proposal was filed four times and signed three, and landed only under a hold of two `fix` entries (ADVISER.md 678 to 700).

## 2. What changes in the re-cut

1. **Line 62** is replaced by this:
   "**The lane's faults** are stale proposals made again, counsel's never, two merges begun at once, and the replay's cost. The second and third are mended as their hands move; the others wait for the second text.
   - *One merge at a time* (L1a). The herald begins no merge while another open pull request's live head ends in a `merge` entry that `main`'s log does not hold and whose checks are running. A head whose checks have failed, or have none, does not hold it.
   - *Counsel's stale proposals signed again* (L1c). The courier's shell gains a second trigger, a dispatch with one input, `branch`, a `counsel/<name>` branch. On it, the courier's body re-signs that branch only if the branch's open pull request is stale (`main`'s log is not a byte prefix of the head's) and its request file is unchanged since the proposal it last signed. It sets the branch's `log.jsonl` to `main`'s and signs every line of the request again. It refuses while a sign of the same branch runs, and signs nothing the request does not say. The herald dispatches it, once for each stale head, as it dispatches the re-proposer for the builder and the reviewer. That part of the herald is changed in L1c's text, since the courier moves in L1c. Any identity that can dispatch the runner's workflows can start it; today that is the App the herald and the sessions share. What it can do is bounded: re-sign, under `counsel-3`, a request counsel already filed. Where a re-sign is refused (a forecast whose date has passed, or a conflict in a content file), counsel takes the proposal up. With its turn (below), it can go stale again only by the merge of a pull request opened before it, or by an entry of his own on `main`.
   - *A turn for a re-signed proposal* (L1c, with the herald's part above). From the moment the herald dispatches a re-sign until that pull request merges, or for at most 120 minutes, the herald begins no merge of a pull request opened after it. Older ones go first, as today (the herald takes them oldest first). So a re-signed proposal of counsel's is not overtaken, and its wait is about 70 minutes. Builders' and reviewers' proposals opened later wait behind it, once for each re-sign. If the re-sign is refused, or the 120 minutes pass, the turn ends and counsel takes the proposal up.
   - Each mend has a pin of its own. It is part of its piece's item 2 (line 34) and of the exit's map (line 46).
   - What stays: a stale proposal is made again, not merged as it stands. That needs the judge's `prefix_broken` changed, which is the trusted base (rule 4). The replay's cost stays too. The second text orders both."
2. **Line 20's** "A piece moves one hand": L1a and L1c each move one hand and make the mend this text gives them, and L1c also changes the herald as above. No other piece mends anything.
3. **Line 61's holds end when L1c is in,** as he was told (ADVISER.md 703). From then a proposal of counsel's that goes stale is signed again with no act of counsel's or his, and its turn keeps later merges from overtaking it. Until L1c is in, line 61 stands.

## 3. What does not change

- The order: L1 first, and L1a to L1e in the re-cut's table.
- The size of a piece's text: at most 1,000 words, or the piece splits.
- Rules 1 to 5, publication, the count's rule (line 66), and §5's stops. The mends add counted lines to L1a and L1c; each piece's text gives its estimate, as line 66 asks.

## 4. His grant of this text

His grant names this text's SHA-256 and says nothing more. It authorises no code: L1a's and L1c's texts carry the mends, and each is granted as the re-cut says.
