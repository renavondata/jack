<!-- Counsel's text, 8 December 2026. It binds nothing until the sovereign's `decision grant` names its SHA-256 (A2.10). Read against jack's `main` at `bb53c2fe` and opencode-runner's at `e0fef14f03e0ae258623ebba572e40768261f8fb`. -->

# L1b: the re-proposer moves into jack

## What it rests on

- The re-cut, `transcripts/RECUT-C2-20261206.md` §3 (granted at seq 10670): piece L1b moves the re-proposer, which signs with the builder's or the reviewer's key, by party.
- L1a (`transcripts/L1A-20261208-herald.md`), on `main` first: its body dispatches this job, and its `pins/lane.py` takes this pin.
- The templates `transcripts/sessions/fix-piece*.md`.

## The hand

On opencode-runner at commit `e0fef14f03e0ae258623ebba572e40768261f8fb`:
- `.github/workflows/repropose.yml` (56 lines; its run step's script is lines 34 to 56, indented ten spaces);
- `.github/scripts/repropose.py` (144 lines);
- `.github/scripts/gh-as-app`, which L1a moves.

## The change

1. **The script,** `tools/runner/repropose.py`: the runner's file, byte for byte.
2. **The body,** `tools/runner/repropose.sh`: the step's script, de-indented by ten spaces, with only the changes in items 3 and 4. It inherits `N`, `BRANCH`, `PARTY`, `TITLE`, `GITHUB_REPOSITORY` and `RUNNER_TEMP` from the shell.
3. **Its identity block** fetches nothing from the runner's repository. Where today it fetches `gh-as-app` into `$RUNNER_TEMP/bin/gh` (line 39), it copies the file the shell names in `GH_AS_APP` there instead, then `chmod +x` and the rest of the block as today.
4. **The script it runs** is the file the shell names in `REPROPOSE_PY`, where today it is `$GITHUB_WORKSPACE/.github/scripts/repropose.py` (line 45). Its arguments and key are as today.
5. **The shell,** `tools/runner/workflows/repropose.yml`: today's name, `workflow_dispatch` inputs, permissions, concurrency, runner labels, timeout and `env`, and one step, with no checkout. That step resolves jack's `main` to a commit C. It fetches `tools/runner/repropose.sh`, `tools/runner/repropose.py` and `tools/runner/gh-as-app` at C from jack (public) into `$RUNNER_TEMP`, and prints C and each file's SHA-256. Then it runs `bash -e "$RUNNER_TEMP/repropose.sh"` (as today's step does) with `GH_AS_APP` and `REPROPOSE_PY` naming the fetched files. It runs nothing else.
6. **Tests,** `tests/test_runner_repropose.py`. The script's run against a fixture jack repository with a local bare `origin`, made as `tests/test_jack.py` makes them, whose `tools/jack` is a stub that records each call and appends the entry it names, with a `seq`, to `log.jsonl`. The body's run under `bash -e` with stub `gh` and `find` first on `PATH`, a stub script named by `REPROPOSE_PY`, `HOME` a temporary directory holding such a fixture at `git/jack` whose `origin/main` has `transcripts/sessions/repropose.md`, and the shell's variables set. They show:
   - (t1) a forecast whose window has begun (its `resolves_by` still ahead), or whose `resolves_by` has passed, is skipped by rule and not re-made; one with neither is re-made with its claim, `p`, `resolves_by`, `type` and `args` unchanged;
   - (t2) a resolution of a forecast `main` has resolved is skipped; another is re-made;
   - (t3) an entry of a type other than `forecast` or `resolution` (`proposal` and `merge` are passed over), or a re-made body that differs from the stale one, exits 2 and proposes nothing;
   - (t4) a proposal whose entries are all skipped and whose other paths all lie under `transcripts/` is not proposed;
   - (t5) the body files the model session from `transcripts/sessions/repropose.md`, with the refusal appended, when the script exits other than 0, and only then; and it does nothing for a party other than `builder` or `reviewer`.

## Pin (the reviewer's, by `fix-piece-pins.md`)

- `repropose_skips_by_rule`: its mutant makes the script re-make a forecast whose window has begun; its twin is (t1), which reads neither `transcripts/` nor `.git` (`pins/run.py`'s copy has neither). It goes in `pins/lane.py`, which L1a makes, registered as L1a's are, `EXPECTED` rising by one (`tests/test_pins.py` line 40).

## Paths

- **May change:**
  - `tools/runner/repropose.py`, `tools/runner/repropose.sh` and `tools/runner/workflows/repropose.yml`;
  - `tests/test_runner_repropose.py`;
  - `transcripts/REVIEW-L1B-20261208-repropose-code.md`, the reader's;
  - `pins/lane.py` and `pins/pins.py`, the reviewer's.
- **May not change:** anything else, including L1a's body, helper and shell, `kernel/`, `kernel2/`, `judge/`, `.github/workflows/` and `SPEC.md` (rule 4). If the body needs anything of L1a's it does not have, stop and report.

## Size

The body (23 lines of shell) is not counted. **Bound: at most 340 counted lines:** the script's 144, and tests and pin of at most 196. Counsel's estimate is 319 (tests 150, pin 25).

Free of 9,100 counted lines (8,698 used at `bb53c2fe`), with 82 kept by seq 7615, after FIX-20261207-proposal-check (9), FIX-20261208-evidence-runner (110) and L1a: 41 at L1a's estimate of 160, none at its bound. **So it does not fit.** Before the builder's session is filed, a proposal deletes counted code or his push states a new cap (`judge/scope.json` and SPEC §10): one question for him (re-cut line 66). This text settles neither.

## Acceptance

- (i) The script is the runner's file, byte for byte: `git rev-parse HEAD:tools/runner/repropose.py` prints `bb5443e477eea908d683e5a0f524c9af233ae2cc`.
- (ii) `diff` of the body against lines 34 to 56 of the runner's `repropose.yml`, de-indented by ten spaces, shows only items 3 and 4.
- (iii) The shell has the one step of item 5.
- (iv) `fix-piece.md`'s checks hold, and (t1) to (t5) are new and pass.
- (v) The pin's mutant is KILLED, with its twin passing, in a `tests` run on `main`.

## Install, and when it is in

His install (re-cut line 35, H6) is to copy `tools/runner/workflows/repropose.yml` at the `main` that holds it to the runner's `.github/workflows/repropose.yml`, and to enter a `decision` of kind `fix` stating it. Until then the runner's own copy runs; after it, the runner's `repropose.py` is unused. **"At `main`'s bytes by hash"** (re-cut line 50) is not checked by this piece: the shell prints C and each file's SHA-256 on every run, and nothing yet compares them with `main`'s.

**The piece is in** when evidence on `main` gives the installed workflow's SHA-256, equal to the shell's, by `tools/evidence/runner.py` (`transcripts/FIX-20261208-evidence-runner.md`), and the re-cut's other three conditions hold.

## What it costs

- **The re-proposer runs code from jack's `main`,** under the builder's or the reviewer's key. A bad script stops mechanical re-proposals; the model session is still filed if it exits non-zero, not if it hangs. A bad body stops both. The read, tests and pin guard against it.
- **`tools/runner/` is a builder's path** (`judge/scope.json`), and the job runs what stands there on `main`. Later changes go only by a piece text and `fix-piece.md`, with a read; nothing in code enforces that until a path rule does.
