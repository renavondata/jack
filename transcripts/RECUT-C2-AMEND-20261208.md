<!-- Counsel's text, 8 December 2026. It binds nothing until the sovereign's `decision grant` names its SHA-256 (A2.10). It amends transcripts/RECUT-C2-20261206.md (granted at seq 10670) and nothing else. Read against jack's `main` at `fe6ee9a0` and opencode-runner's at `e0fef14f`. -->

# An amendment to the re-cut of C2: the herald and the courier mend the lane as they move

## 1. What it rests on

- His "Yes", 8 December 2026 (ADVISER.md entry 703), to: "should L1's herald and courier pieces fix the lane as they move into jack (one merge at a time, and counsel's stale proposals re-signed automatically), rather than move unchanged and be fixed after L1?"
- On 7 December counsel's one proposal was signed three times and landed only under a hold of two `fix` entries (ADVISER.md 667 to 700).

## 2. What changes in the re-cut

1. **Line 62** is replaced by this:
   "**The lane's faults** are stale proposals made again, counsel's never, two merges begun at once, and the replay's cost. The second and third are mended as their hands move; the others wait for the second text.
   - *One merge at a time* (L1a). The herald begins no merge while another open pull request's live head ends in a `merge` entry that `main`'s log does not hold, whose log has `main`'s as a prefix, and whose checks have not failed, for at most 120 minutes from that entry's time. A head that is stale or a draft does not hold it. A merge whose checks outrun 120 minutes can be overtaken, and is made again.
   - *Counsel's stale proposals signed again* (L1c). The courier's shell gains a second trigger, a dispatch with one input, `branch`, a `counsel/<name>` branch. On it, the courier's body re-signs that branch only if the branch's open pull request is stale (`main`'s log is not a byte prefix of the head's) and nothing on it but `log.jsonl` has changed since the proposal it last signed. It merges `main` into the branch, keeping `main`'s `log.jsonl`, and signs every line of the request again. It refuses while a sign of the same branch runs, and signs nothing the request does not say. The herald dispatches it when it finds such a head, leaves the pull request open, and dispatches it at most once after each sign counsel files (each `requests/sign-*.json`). L1c's text makes this change to the herald, live only once the courier's new trigger is installed. Any identity that can dispatch the runner's workflows can start it; today that is the App the herald and the sessions share, and the owner's login (herald.yml line 32). It can only re-sign, under `counsel-3`, a request counsel already filed. A refused re-sign (a forecast's date passed, or a content conflict) goes back to counsel.
   - *A turn for a re-signed proposal* (L1c, in the herald). The dispatch begins a merge for the rule of one at a time: the herald dispatches no re-sign while another merge holds the lane under that rule, or while a sign of the same branch is queued or runs, and from the dispatch it begins or completes no other merge until the turn ends. Only the herald's own dispatch begins a turn. The turn ends when the proposal merges; when the checks of its re-signed head, or of its merge entry, fail; when the courier's run ends without pushing (refused, failed, or never started); when its re-signed head goes stale again; when the pull request is closed; or 240 minutes after the dispatch. Within it the proposal can lawfully go stale only by an entry of his own on `main`. #1902's course took 114 minutes (ADVISER.md 696, 700). Every other proposal waits as long, at most 360 minutes (the turn's 240, then its merge entry's 120), once for each re-sign. A run of unmerged turns, each after a filing of counsel's, can delay the others without limit. A resolution so held that is signed again after its forecast's `resolves_by` comes too late: the forecast expires as a failure (`judge/status.py` lines 114 to 122). A forecast so held and made again past its event's cutoff is dropped, or excluded as rigged (`transcripts/sessions/repropose.md` line 24; `judge/value.py` lines 100 to 101). A proposal whose turn ends unmerged, or that goes stale again, counsel takes up.
   - Four changes have a pin of their own: L1a's one merge at a time, and L1c's re-sign in the courier, its dispatch from the herald, and the turn. Each pin is part of its piece's item 2 (line 34) and of the exit's map (line 46), beside its jobs' own pins.
   - What stays: a stale proposal is made again, not merged as it stands. That needs the judge's `prefix_broken` changed, which is the trusted base (rule 4). The replay's cost stays too. The second text orders both."
2. **Line 20's** "A piece moves one hand": L1a and L1c each move one hand and make the mend this text gives them, and L1c also changes the herald. No other piece mends anything.
3. **Line 61's holds end when L1c is in** (lines 32 to 36: on `main`, pins killed, shell installed, evidence on `main`); he was told "until L1c lands" (ADVISER.md 703). From then a proposal of counsel's that goes stale is signed again with no act of counsel's or his, and its turn keeps the lane for it. A refused re-sign, a turn that ends unmerged, or an entry of his within the turn sends it back to counsel, who files a sign again once its merge entry holds nothing; each sign counsel files may be re-signed once, so none of these needs a hold. Until L1c is in, line 61 stands.

## 3. What does not change

- The order: L1 first, and L1a to L1e in the re-cut's table.
- The size of a piece's text: at most 1,000 words, or the piece splits.
- Rules 1 to 5, publication, the count's rule (line 66), and §5's stops. L1a's and L1c's texts estimate their mends' counted lines.

## 4. His grant of this text

His grant names this text's SHA-256 only. It authorises no code: L1a's and L1c's texts carry the mends, and each is granted as the re-cut says.
