<!-- Counsel's text, 8 December 2026. It binds nothing until the sovereign's `decision grant` names its SHA-256 (A2.10). It amends transcripts/RECUT-C2-20261206.md (granted at seq 10670) and nothing else. Read against jack's `main` at `fe6ee9a0` and opencode-runner's at `e0fef14f`. -->

# An amendment to the re-cut of C2: the herald and the courier mend the lane as they move

## 1. What it rests on

- His "Yes", 8 December 2026 (ADVISER.md entry 703), to: "should L1's herald and courier pieces fix the lane as they move into jack (one merge at a time, and counsel's stale proposals re-signed automatically), rather than move unchanged and be fixed after L1?"
- What the lane did on 7 December: counsel's one proposal was filed four times and signed three, and landed only under a hold of two `fix` entries (ADVISER.md 678 to 700).

## 2. What changes in the re-cut

1. **Line 62** is replaced by this:
   "**The lane's faults** are stale proposals made again, counsel's never, two merges begun at once, and the replay's cost. The second and third are mended as their hands move; the others wait for the second text.
   - *One merge at a time* (L1a). The herald begins no merge while another open pull request's live head ends in a `merge` entry that `main`'s log does not hold and whose checks are running. A head whose checks have failed, or have none, does not hold it.
   - *Counsel's stale proposals signed again* (L1c). The courier's shell gains a second trigger, a dispatch with one input, `branch`, a `counsel/<name>` branch. On it, the courier's body re-signs that branch only if the branch's open pull request is stale (`main`'s log is not a byte prefix of the head's) and its request file is unchanged since the proposal it last signed. It sets the branch's `log.jsonl` to `main`'s and signs every line of the request again. It refuses while a sign of the same branch runs, and signs nothing the request does not say. The herald dispatches it, once for each stale head, as it dispatches the re-proposer for the builder and the reviewer. That part of the herald is changed in L1c's text, since the courier moves in L1c. Any identity that can dispatch the runner's workflows can start it; today that is the App the herald and the sessions share. What it can do is bounded: re-sign, under `counsel-3`, a request counsel already filed. Where a re-sign is refused (a forecast whose date has passed, or a conflict in a content file), counsel takes the proposal up. Nothing bounds how often one proposal is re-signed in a busy lane.
   - Each mend has a pin of its own. It is part of its piece's item 2 (line 34) and of the exit's map (line 46).
   - What stays: a stale proposal is made again, not merged as it stands. That needs the judge's `prefix_broken` changed, which is the trusted base (rule 4). The replay's cost stays too. The second text orders both."
2. **Line 20's** "A piece moves one hand": L1a and L1c each move one hand and make the mend this text gives them, and L1c also changes the herald as above. No other piece mends anything.
3. **Line 61 stands, after L1c too.** That differs from what he was told when he said yes: "The holds go on until L1c lands" (ADVISER.md 703). A proposal of counsel's can still go stale while it is signed and checked, about 70 minutes, because the herald merges other green proposals meanwhile. So counsel still asks him for a hold for each; whether he grants one is his. If he declines, the mend means a stale proposal of counsel's is signed again with no act of counsel's or his, and lands at the first gap of about 70 minutes with no other merge. That may take hours.

## 3. What does not change

- The order: L1 first, and L1a to L1e in the re-cut's table.
- The size of a piece's text: at most 1,000 words, or the piece splits.
- Rules 1 to 5, publication, the count's rule (line 66), and §5's stops. The mends add counted lines to L1a and L1c; each piece's text gives its estimate, as line 66 asks.

## 4. His grant of this text

His grant names this text's SHA-256 and says nothing more. It authorises no code: L1a's and L1c's texts carry the mends, and each is granted as the re-cut says.
