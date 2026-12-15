<!-- Counsel's text, 15 December 2026. It binds nothing until his `decision grant` names its SHA-256 (A2.10). Read against jack's `main` at `e18349b8`. -->

# Reversible work through the lane: his rulings of 13 and 14 December, put into the re-cut

## 1. His words

His word of 15 December, in the adviser's chat (ADVISER.md 793), whole:

> "No to the hold: L1a lands through the lane as proposals do. Here is a note from a Claude Code session on my laptop; it carries my rulings of 13 and 14 Dec. Enter it verbatim. Adviser: read it cold. Counsel: draft the short text in its §5, with no outside reads and no hold, and give me its hash. After L1a, the lane's pace and the host work come before the rest of L1. If that text needs reads or a hold, or isn't with me by tomorrow evening, the ruling hasn't taken."

The note quotes his two rulings of 13 December:

1. "Only the trusted base (kernel, judge/, charter) and irreversible acts get the full law. Everything else lands through the lane with tests and the reviewer, and is priced and scored afterwards."
2. "Host first, landed as reversible engineering through the lane: tests and the reviewer, no counsel text or outside reads."

These words relax controls. This text rests on them.

## 2. Where the full law stays

In counsel's reading, the full law means four things:
- a text of counsel's;
- a cold read of that text by the other family;
- his grant of it by hash;
- his own act.

It applies to two things:
- **(a) The trusted base, as A1.1 names it:** `kernel/`, `kernel2/`, `judge/` (with `judge/scope.json`), `.github/workflows/` and `SPEC.md`, which holds the log's rules, together with `CHARTER.md`, which changes only by amendment. The base changes by his `push`.
- **(b) Some acts that no revert undoes,** by counsel's choice: `key`, `push` and `amend` entries, which change who may act or what the law is, and any act on steel that destroys or discloses a key. A `fix` is permanent too, and zeroes the forecasts then open unless a window registers it (`judge/status.py` lines 112, 129–136), but it is a repair: priced, not gated (principle 4).

A hold of the diary is an option here, never a step.

## 3. Everything else: the lane

What lies outside §2 includes `tools/` (`tools/jack` and `tools/runner/` among it), `tests/`, `pins/`, `transcripts/`, `sim/` and `harness/`. It lands as a proposal, with the judge, the tests and the pins.

**The reader.** Before any code is proposed, a session of the other family from the author's reads it cold. A FAIL blocks the proposal until a read passes. This is H2's read, now for all code, `fix.md`'s included; in L1a it found two BLOCKs that the tests had hidden (ADVISER.md 783). Pins need no reader: their check is a mutant killed with its twin passing (A2.9).

**Texts.** Code is written to a text he has read (A2.10), either a piece's text (re-cut line 42) or an item of §4 below. Counsel's texts and templates for this work take no outside read and no hold.

**Holds.** No proposal under §3 needs a hold. Counsel signs its own proposals just after a merge, and signs again on a new branch when one goes stale.

**Acts on steel.** Changes to steel, and to the runner's workflows (which the push ruleset binds for him too), are his acts, each entered as a `fix`.

**If a proposal touches §2,** it stops and goes to him.

## 4. The order

His word of 15 December governs. L1a comes first, as its text says. Then the lane's pace and the host work, side by side. Then L1b to L1e.

**§4's items.** For each item below, this text is the text he has read. The template `lane-build.md` builds an item on its branch, within its **May change**. The template `lane-read.md` is the reader. Both check his grant of this text by hash. The courier checks a grant only for `fix` templates, so for these the session's check is the only one.

| item | branch | May change |
|---|---|---|
| The herald merges first the open proposal whose resolutions fall due soonest (after L1a is in) | `LANE-20261215-herald-order` | `tools/runner/herald.sh`, `tests/test_runner_herald*.py` |
| opencode 1.19.0 pinned in jack's tree, with a check of steel against it | `LANE-20261215-opencode-pin` | `tools/host/`, `tests/test_host_*.py` |
| steel's units and timers in jack's tree, with the same check | `LANE-20261215-host-units` | `tools/host/`, `tests/test_host_*.py` |

**His acts on steel**, each a `fix`:
- the parties' keys kept apart;
- a user of the lane's own, with the runner's services moved to it;
- the drift check's timer installed.

With no host text, these are his acts by hand, which the note's stop test counts.

**The lane's pace in the trusted base.** The pace's two main causes lie in the trusted base:
- each merge breaks every other proposal's prefix (`judge/judge.py` line 350, `prefix_broken`);
- the checks run again on the merge entry (`.github/workflows/`).

Mending them is §2(a). Counsel's text for it comes next after L1a.

The diary's hold as a file on `main` comes with L1e.

## 5. What it replaces

His grant of this text states that it replaces the following:
- re-cut line 18's "Nothing else of C2 is built before its exit", and the amendment's §3 "L1 first", for §4's items;
- re-cut line 53's start from `transcripts/runner/host.md` and its "Its text follows L1's report": §4's items take their place, and no host text is to be written;
- re-cut line 61's holds, and the amendment's §2 item 3, "Until L1c is in, line 61 stands";
- re-cut lines 57 and 62 (as amended: "The second text orders both"), for the pace's base mend, whose text comes next after L1a;
- the amendment's §2 item 2, "No other piece mends anything", for L1e and the diary's hold;
- COUNSEL-OPEN row 34's cold read before a proposal, and `RULING-20261206-pieces.md` order 4's cold read of templates, both for §3's work;
- L1a line 71's "only by a piece text and `fix-piece.md`", which §3 widens to §4's items.

The rest stands: the re-cut, the amendment, L1a, the charter and his grants. This text lands as counsel's proposal signed just after a merge, which is not a hold (ADVISER.md 793, finding 6), before or after his grant. It enters no forecast and resolves none.

**His grant, to type:** "A2.10 for transcripts/RECUT-C2-reversible-20261215.md: before entering this I read transcripts/RECUT-C2-reversible-20261215.md at sha256 <hash> and approved it unchanged. By its section 5 I replace what that section lists."
