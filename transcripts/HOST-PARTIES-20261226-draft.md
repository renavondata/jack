<!-- Counsel's text, 26 December 2026. It binds nothing until the sovereign's `decision grant` names its SHA-256 (A2.10). Read against jack's `main` at `80bd538e` and opencode-runner's at `b2f8fdaa41cdac4718a1bda17236981e0072d54b`. -->

# HOST-PARTIES-20261226: each party's key in a user of its own, and who may start a run

## What it rests on, and what it replaces

- **The reversible re-cut** (seq 11447):
  - line 40 lists his acts: the parties' keys kept apart; a user of the lane's own, with the runner's services moved to it; the check's timer;
  - line 29 puts the host work before L1b to L1e, as his ruling 2 of 13 December does ("Host first").
- **Re-cut line 49:** today every job can read every party key.
- **His grant of this text:**
  - replaces, for this text alone, reversible re-cut line 48's "no host text is to be written";
  - adds §3's row to the table at its line 33.
- **Not here:**
  - the check's timer, which is the host-units row's;
  - the diary's filing of the hkjc stream: the courier files it by rule until a lane row after L1e (ADVISER.md 1162).

## 1. The users

There are five system users, each with no password, a `nologin` shell and a home of mode 700. Each home holds only what its row names.

| user | key | `gh` as | git pushes with | runner label | its jobs |
|---|---|---|---|---|---|
| `jack-builder` | `~/.ssh/jack-builder` | the court App | the court App's token | `builder` | sessions whose `key:` is the builder's; the re-proposer for the builder |
| `jack-reviewer` | `~/.ssh/jack-reviewer` | the court App | the court App's token | `reviewer` | the same, for the reviewer |
| `jack-herald` | `~/.ssh/jack-herald` | the court App; the filer App for its dispatch | the court App's token | `herald` | `herald.yml` |
| `jack-counsel` | `~/.ssh/jack-counsel-3` | counsel's token (`assize-reviewer`) | counsel's token | `counsel` | `counsel.yml`, `counsel-sign.yml` |
| `jack-lane` | none | the filer App | nothing | `lane` | `diary.yml`; the re-proposer's fallback filing |

- **Clones and sessions.** Each user holds its own clone of jack. Only the builder and the reviewer hold `opencode`, its configuration and `.env`, each with a throwaway data directory per job (STEEL.md line 409).
- **His login stays off the jobs.** No user but `g` holds his SSH key or his `gh` login. `g`'s home keeps mode 700 and runs no runner. So no job on steel pushes as his login, which today they do (ADVISER.md 1166).
- **The keys are moved, not copied.** The installer checks each moved file's hash. The keys of `builder-1`, `reviewer-1` and `counsel-1` are placed in no home; the exit's text revokes them.
- **The runners.** Five runners replace today's three (`steel-opencode`, `steel-opencode-2` and `steel-herald`). The units of `jack-herald`, `jack-counsel` and `jack-lane` are capped at 1 GB each.

## 2. Who may start a run

- **The filer App** is a second GitHub App, with issues and actions write, installed on the runner only. Its key lies only in the homes of `jack-herald` and `jack-lane`, where no session runs.
- **`run.yml` runs an issue only if:**
  - the label's sender (`github.event.sender.login`) and the issue's opener (`github.event.issue.user.login`) are each either the filer App or `assize-reviewer`;
  - its body was never edited after it was opened. S1 refuses when GraphQL's `lastEditedAt` is not null. That also covers the courier's interval between filing and `then_labels` (`counsel-act.py` lines 142 to 145).
- **S1 also:**
  - takes the prompt from the event's payload, which reaches its script only through `env:`, never inline in a `run:`;
  - refuses a `key:` that is not its own user's.
- **`repropose.yml`** runs only when its `github.actor` is the filer App. Its fallback filing becomes a second job on the `lane` runner, `if: failure()`.
- **`diary.yml`** files as the filer App, and **`herald.sh`** dispatches as the filer App.
- **`counsel-requests` gains a ruleset that only his login may push.** That closes the route to counsel's acts only because §1 keeps his login off steel.
- **Left open:** a merged proposal that changes another party's template under `transcripts/`, which is in all three parties' paths (`judge/scope.json`). It is signed on `main`'s log and so seen, but not refused. That is not this text's.

## 3. The row

| item | branch | May change |
|---|---|---|
| each party's user and runner, and who may start a run, as §1 and §2 | `LANE-20261226-host-parties` | `tools/host/parties/`, `tools/runner/host/workflows/`, `tools/runner/herald.sh`, `tools/runner/gh-as-app`, `tests/test_host_parties*.py`, `tests/test_runner_herald*.py` |

- **The installer and its check** are `tools/host/parties/install.sh` and `check.sh`, in the form of `transcripts/runner/host.md` §2. The installer can be run again safely, and has a `--root` mode for its tests. It refuses:
  - a staged file that §1 does not name, or a missing one;
  - any running `Runner.Worker`;
  - a local branch of `g`'s checkout that is ahead of `origin`.

  The check gives `ok` or `FAIL` for each home's files, owners and modes; for no user but `g` holding his login or key; and for each unit's user and label.
- **The five workflows as changed** go in `tools/runner/host/workflows/`. They are `run.yml`, `repropose.yml`, `counsel.yml`, `counsel-sign.yml` and `diary.yml`, each read from the runner's `main` only by `gh api … ?ref=b2f8fdaa…`, and each differing from it only as §1 and §2 say. `tools/runner/workflows/` stays the pieces' own path. L1b to L1e are cut again from these five files, not from today's.
- **The pin** is the reviewer's, in `pins/lane.py`: `run_only_from_filer`. Its mutant drops the sender test from `run.yml`'s `if`; its twin is a fixture event labelled by the court App, which is refused.
- **Size.** The installer, check and workflows are not counted. Counsel estimates the tests at 150 lines, 273 when scaled by 1.82 (BRIEF-CAP2-20261216). **Bound: 280 counted lines,** inside CAP3's rows' bound of 13,818: the read-branch row's 240, which no text now builds, and the margin's 289 cover it.

## 4. His acts, in order

1. His `decision grant` of this text.
2. **In GitHub's settings, off the log, at one sitting:**
   - create the filer App, install it on the runner only, and put its key in the staging directory;
   - add the ruleset on `counsel-requests`;
   - read what the court App holds on the runner, and say it.
3. His `decision grant` of the filer App, a capability grant as seq 2131's was.
4. **After the row merges,** one paste on steel as root. It runs the installer at `main`'s hash with the staging directory he fills, and then the check. It fetches the five runners' registration tokens with his login.
5. **One paste to the runner:** the five workflows, under a pause of ruleset 29485726.
6. **One `fix`** stating items 2, 4 and 5, or one for each.

That is three to five entries, and the check's timer is one more, under the host-units row. So the count to L1's exit becomes 17 to 23, or 16 to 22 without MAINT2's grant.

## 5. What it costs

- **Memory.** The heavy jobs stay on two runners, as today. STEEL.md gives steel 31 GB (line 272) and shows a test run reaching its 12 GB cap (line 179). With the three light units at 1 GB each, the lane's ceiling is 25 GB, against 22 today. NOT MEASURED: the light jobs' peaks.
- **The two-lane rule is given up.** `run.yml` lines 24 to 27 keep long work away from the deadline work; now each party's long work holds that party's own deadline work.
  - **Replayed** on 18 to 26 December's 204 builder and reviewer runs, with one runner per party, first in first out, and the durations as they ran:
    - 1 of 62 reviewer streams would have ended more than 100 minutes after its filing, which is its window's start; as they ran, none did;
    - the builder's resolutions would have waited at most 42 minutes.
  - **Keeping the rule** needs four heavy runners, which steel cannot hold (STEEL.md line 262).
- **Disk.** Five clones of about 1.45 GB each; two `opencode` stores.
- **Each runner workflow is installed twice:** once by item 5, and again by L1b to L1e's installs.
- **The court App is in every session's home still.** It can file, edit and label issues on the runner, but it can start no run.

## 6. Counsel's interest

- Counsel's key moves into a user that runs only counsel's jobs.
- Counsel's request branch gains a ruleset that counsel's own pushes pass, since they are made as his login from outside steel.
- Route 4 of ADVISER.md 1165 was open to every session, in counsel's name.
