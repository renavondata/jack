<!-- Counsel's text, 21 December 2026, refreshing L1B-20261208-repropose.md (counsel/l1b-repropose-20261208 at 2febcd0b, never on `main`). It binds nothing until the sovereign's `decision grant` names its SHA-256 (A2.10). Read against jack's `main` at `4304b7a6` and opencode-runner's at `8caa253a3e031475be5bdecff372b7f41fbe5926`, where the two files below are as at `e0fef14f`. -->

# L1b: the re-proposer moves into jack

## What it rests on

- **The re-cut,** `RECUT-C2-20261206.md` (seq 10670):
  - line 25: L1b is the re-proposer, signing with the builder's or the reviewer's key, by party;
  - line 42: one text of at most 1,000 words.
- **The reversible re-cut,** `RECUT-C2-reversible-20261215.md` (seq 11447):
  - line 21: code is written to a piece's text, with no outside read;
  - line 23: a change to the runner's workflows is his `fix`;
  - line 29: L1b to L1e come after the pace, host and hkjc rows.
- **L1a,** which is on `main` and installed (seq 11454). This piece copies its shell's form, and L1a's `pins/lane.py` takes this piece's pin.
- **The templates** `fix-piece.md`, `fix-piece-read.md` and `fix-piece-pins.md`.

## The hand

On opencode-runner:
- `.github/workflows/repropose.yml` (56 lines). Its run step is lines 34 to 56, indented ten spaces.
- `.github/scripts/repropose.py` (144 lines, blob `bb5443e477eea908d683e5a0f524c9af233ae2cc`).

## The change

1. **The script,** `tools/runner/repropose.py`: the runner's file, byte for byte.
2. **The body,** `tools/runner/repropose.sh`: the step's script de-indented by ten spaces, with only items 3 and 4 changed. It inherits `N`, `BRANCH`, `PARTY`, `TITLE`, `GITHUB_REPOSITORY` and `RUNNER_TEMP`.
3. **Identity.** Where line 39 fetches `gh-as-app` from the runner into `$RUNNER_TEMP/bin/gh`, the body copies there the file named in `GH_AS_APP`. The rest of the block is as today.
4. **The script it runs** is the file named in `REPROPOSE_PY`, in place of line 45's `$GITHUB_WORKSPACE/.github/scripts/repropose.py`. Its arguments and key are as today.
5. **The shell,** `tools/runner/workflows/repropose.yml`, in the form of L1a's `herald.yml`.
   - It keeps today's name, inputs, permissions, concurrency, labels, timeout and `env`. It has one step and no checkout.
   - The step resolves jack's `main` to C as `herald.yml` does. It fetches `repropose.sh`, `repropose.py` and `gh-as-app` from `tools/runner/` at C into `$RUNNER_TEMP`, and prints C and each file's SHA-256.
   - It runs `bash -e "$RUNNER_TEMP/repropose.sh"`, with `GH_AS_APP` and `REPROPOSE_PY` naming the fetched files, and nothing else.
6. **Tests,** `tests/test_runner_repropose.py`.
   - **The script** runs against a fixture jack repository with a bare `origin`, made as `tests/test_jack.py` makes them, whose `tools/jack` is a stub that records each call and appends its entry to `log.jsonl`.
   - **The body** runs under `bash -e`, with:
     - stub `gh` and `find` on `PATH`;
     - a stub `REPROPOSE_PY`;
     - `HOME` holding such a fixture at `git/jack`, with `transcripts/sessions/repropose.md`.
   - They show:
     - (t1) a forecast whose window has begun, or whose `resolves_by` has passed, is skipped by rule. Any other is re-made with claim, `p`, `resolves_by`, `type` and `args` unchanged.
     - (t2) a resolution of a forecast `main` has resolved is skipped; another is re-made.
     - (t3) an entry other than `forecast` or `resolution` exits 2 and proposes nothing (`proposal` and `merge` are passed over). So does a re-made body that differs from the stale one.
     - (t4) a proposal whose entries are all skipped, and whose other paths lie under `transcripts/`, is not proposed.
     - (t5) the body files the model session from `repropose.md`, with the refusal appended, when the script exits non-zero, and only then. It does nothing for a party other than `builder` or `reviewer`.

## Pin (the reviewer's, by `fix-piece-pins.md`)

`repropose_skips_by_rule`:
- **Mutant:** the script re-makes a forecast whose window has begun.
- **Twin:** (t1), reading neither `transcripts/` nor `.git`.
- **Where:** in `pins/lane.py`, registered as L1a's pins are. `EXPECTED` (`pins/pins.py` line 689) rises by one, to one more than the value on `main` when the build starts.

## Paths

- **May change:**
  - the three files of items 1, 2 and 5;
  - `tests/test_runner_repropose.py`;
  - `transcripts/REVIEW-L1B-20261221-repropose-code.md`, the reader's;
  - `pins/lane.py` and `pins/pins.py`, the reviewer's.
- **Nothing else.** That excludes L1a's files and the trusted base (the reversible re-cut, §2). If the body needs more of L1a's than it has, stop and report.

## Size

- **Counted:** the script's 144 lines, which are exact, plus the tests and pin. Counsel estimates the tests and pin at 175 lines, which is 319 scaled by 1.82, as in BRIEF-CAP2-20261216.
- **Bound:** at most 470 counted lines.
- **Room.** `main` counts 10,330 at `4304b7a6` against a cap of 10,450, and the scan-pins row takes 17 of the 21 left under BRIEF-CAP2's bound. **So this piece does not fit.** A cap text of the full law states its room.

## Acceptance

- (i) `git rev-parse HEAD:tools/runner/repropose.py` prints `bb5443e477eea908d683e5a0f524c9af233ae2cc`.
- (ii) A `diff` of the body against lines 34 to 56 of the runner's `repropose.yml`, de-indented, shows only items 3 and 4.
- (iii) The shell's one step matches `herald.yml`'s, but for the file names.
- (iv) `fix-piece.md`'s checks hold, and (t1) to (t5) are new and pass.
- (v) The pin's mutant is KILLED, with its twin passing, in a `tests` run on `main`.

## Install, and when it is in

- **His install** (re-cut line 35) copies `tools/runner/workflows/repropose.yml`, at the `main` that holds it, to the runner's `.github/workflows/repropose.yml`, as a `decision` of kind `fix`. That `fix` zeroes the forecasts then open, unless a window registers it (reversible re-cut, line 23).
- **The piece is in** when `tools/evidence/runner.py` puts on `main` the installed workflow's SHA-256, equal to the shell's, and the re-cut's other conditions hold.

## What it costs

- **Re-proposals run code from jack's `main`,** under the builder's or the reviewer's key.
  - A bad script stops mechanical re-proposals. The model session is still filed if the script exits non-zero, but not if it hangs.
  - A bad body stops both.
  - The read, the tests and the pin guard against it.
- **Nothing yet compares** the fetched files' SHA-256s with `main`'s (re-cut line 50), and nothing in code confines later changes to `tools/runner/` to a piece text.
