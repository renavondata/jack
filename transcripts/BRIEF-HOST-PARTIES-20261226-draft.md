<!-- Counsel's text, 26 December 2026. It binds nothing until the sovereign's `decision grant` names its SHA-256 (A2.10). Read against jack's `main` at `80bd538e` and opencode-runner's at `b2f8fdaa41cdac4718a1bda17236981e0072d54b`. The figures behind §5 are in ADVISER.md 1165 to 1169. -->

# BRIEF-HOST-PARTIES-20261226: each party's key in a user of its own, and who may start a run

## What it rests on, and what his grant sets aside

- **His ruling 2 of 13 December**, as he had it entered (ADVISER.md 793, the note's §1, choice 2): "Host first, landed as reversible engineering through the lane: tests and the reviewer, no counsel text or outside reads."
- **This is a counsel text for host work.** So his grant sets that ruling aside for this text alone. It also sets aside the reversible re-cut's line 48, "no host text is to be written", and adds §3's row to its table at line 33.
- **An outside read.** This text also departs from the ruling's "no … outside reads": a reader of another family reads it before his grant, as a §2 text is read. Nothing forbids it, and it is no act of his.
- **Why a text.** §2's checks are code: the workflows, the installer and the herald's dispatch. The reversible re-cut's line 21 has code "written to a text he has read", which is a piece's text or a row of its §4. No row there covers this code.
- **If he does not grant it,** he has line 40's acts as they stand, made by his paste with no text: one user of the lane's own for every job, with his login kept off steel.
  - That alone closes route 5 of ADVISER.md 1166, under which sessions push as his login. With §2's ruleset it also closes route 4.
  - The keys stay together (re-cut line 49), and routes 1 to 3 of ADVISER.md 1165 stay open.
- **Not here:** the check's timer, which is the host-units row's; and the diary's filing of the hkjc stream, which the courier makes by rule until a row after L1e (ADVISER.md 1162).

## 1. The users

There are five system users, each with no password, a `nologin` shell and a home of mode 700. Each holds only what its row names. `g` is his own user on steel.

| user | key | `gh` as | git pushes with | runner label | its jobs |
|---|---|---|---|---|---|
| `jack-builder` | `~/.ssh/jack-builder` | the court App | the court App's token | `builder` | sessions keyed to the builder; the re-proposer for the builder |
| `jack-reviewer` | `~/.ssh/jack-reviewer` | the court App | the court App's token | `reviewer` | the same, for the reviewer |
| `jack-herald` | `~/.ssh/jack-herald` | the court App; the filer App for its dispatch | the court App's token | `herald` | `herald.yml` |
| `jack-counsel` | `~/.ssh/jack-counsel-3` | counsel's token (`assize-reviewer`) | counsel's token | `counsel` | `counsel.yml`, `counsel-sign.yml` |
| `jack-lane` | none | the filer App | nothing | `lane` | `diary.yml`; the re-proposer's fallback filing |

- **Clones and sessions.** Each user holds its own clone of jack. Only the builder and the reviewer hold `opencode`, its configuration and `.env`, each with a throwaway data directory per job.
- **His login stays off the jobs.** No user but `g` holds his SSH key or his `gh` login, and `g` runs no runner. So no job on steel pushes as his login.
- **The keys are moved, not copied,** and each moved file's hash is checked. The keys of `builder-1`, `reviewer-1` and `counsel-1` go to no home; the exit's text revokes them.
- **The runners.** Five runners replace today's three.
- **Their memory caps.** The installer, as root, reads each of today's units' `MemoryPeak` (`systemctl show -p MemoryPeak`) before it stops them, and prints the readings. It sets the caps, each rounded up to a whole GB, by this rule:
  - `jack-builder` and `jack-reviewer` each get the higher of the peaks of `steel-opencode` and `steel-opencode-2`, since both of today's session units run both parties' jobs;
  - `jack-herald` gets `steel-herald`'s peak;
  - `jack-counsel` and `jack-lane` get no cap, since their jobs run today inside the session units and have no peak of their own. The check prints their peaks once they have run.

  No act of his is needed for this.
- **A second runner for a party.** The installer registers a second runner for the builder or the reviewer, labelled with the party and `build`, for its long work, only if steel's `MemTotal` less the sum of all the caps is still at least 9 GB (STEEL.md line 282). An uncapped unit counts as nothing in that sum, which flatters it. A party without one has its single runner carry both labels.

## 2. Who may start a run

- **The filer App** is a second GitHub App, with issues and actions write, installed on the runner only. Its key lies only in the homes of `jack-herald` and `jack-lane`, where no session runs.
- **`run.yml`'s `runs-on`** asks for the party's label, with `build` beside it when the issue carries `build`, as line 28 does today.
- **`run.yml`'s `if:` keeps its label test alone.** S1's script does the rest, so that a test can run it. It reads the label's sender and the issue's opener from the event, through `env:`, and runs only if each is a login listed in `/etc/jack/filers`. That file is outside jack's tree and outside every home: the directory is owned by root with mode 755, and the file by root with mode 644. So neither a proposal nor a session can change it, and the check asserts both owners and modes. The installer writes it from the staging directory, where he puts two lines: the filer App's bot login, as GitHub gives it when he creates the App, and `assize-reviewer`.
- **S1 also refuses:**
  - an issue whose body was ever edited. This is GraphQL's `lastEditedAt`, and it covers the courier's interval between filing and `then_labels`;
  - a `key:` that is not its own user's.
- **S1 takes the prompt** from the event's payload, through `env:`, never inline in a `run:`.
- **`repropose.yml`'s script** runs only when its actor, read through `env:`, is a login listed in `/etc/jack/filers`. The test is in the script so that a test can run it, as for S1. Its fallback filing moves to a second job on the `lane` runner.
- **`diary.yml`** files as the filer App, and **`herald.sh`** dispatches as the filer App.
- **`counsel-requests` gains a ruleset.** It restricts creation, update and deletion, with Organization admin as its only bypass. That closes route 4 only because §1 keeps his login off steel.
- **Left open:** two routes, each signed on `main`'s log, and so seen, but not refused.
  - A merged proposal that changes another party's template under `transcripts/`, which is in all three parties' paths.
  - A merged proposal that changes the filers' own code. That is `herald.sh` after this row, and the diary's body after L1e. It is lane code in a builder's path (`judge/scope.json`), so such a change can file a run as the filer.

## 3. The row

| item | branch | May change |
|---|---|---|
| each party's user and runner, and who may start a run, as §1 and §2 | `LANE-20261226-host-parties` | `tools/host/parties/`, `tools/runner/host/workflows/`, `tools/runner/herald.sh`, `tools/runner/gh-as-app`, `tests/test_host_parties*.py`, `tests/test_runner_herald*.py` |

- **Its templates** are `transcripts/sessions/host-parties-build.md` and `host-parties-read.md`, which come with this text's proposal. The first builds the row and proposes it only after the second passes. Each checks his grant of this text by its hash, in the form of `maint2-herald-build.md`.
- **The installer and its check** are `tools/host/parties/install.sh` and `check.sh`, in the form of `transcripts/runner/host.md` §2. The installer can be run again safely, has a `--root` mode for its tests, and refuses:
  - a staged file that §1 does not name, or a missing one;
  - any running `Runner.Worker`;
  - a local branch of `g`'s checkout that is ahead of `origin`.
- **The workflows as changed** go in `tools/runner/host/workflows/`: `run.yml`, `repropose.yml`, `counsel.yml`, `counsel-sign.yml` and `diary.yml`. Each is read from the runner only at `b2f8fdaa…`, and differs from it only as §1 and §2 say. `tools/runner/workflows/` stays the pieces' own path. L1b to L1e are cut again from these files.
- **The tests** run S1's script and the installer on fixtures. The builder also records one live GraphQL read of `lastEditedAt` for the build's own issue, and the reader checks that it is null.
- **The pin** is the reviewer's, in `pins/lane.py`: `run_only_from_filer`. Its mutant drops S1's sender test; its twin feeds S1 a fixture event labelled by a login not in a fixture `filers` file, which is refused.
- **Size.** The tests are estimated at 150 lines, 273 when scaled by 1.82. **Bound: 280 counted lines.** That is the host row's line in `BRIEF-CAP3-20261221-draft.md` as cut again on 26 December, within its rows' bound of 12,758. Until CAP3's push lands, BRIEF-CAP2's 10,368 binds, and the row waits.

## 4. His acts, in order

1. His `decision grant` of this text.
2. **In GitHub's settings, at one sitting off the log:**
   - create the filer App, install it on the runner only, and put its key in the staging directory;
   - add §2's ruleset, and confirm that neither App and not `assize-reviewer` holds the Organization admin role;
   - read what the court App holds, and set its `issues` and `actions` write to read. Then GitHub itself refuses routes 1 to 3, and also a session's dispatch of `diary.yml`.
   - **This loses no call the hands make.** On jack, the hands call `gh pr` `checks`, `close`, `comment`, `merge`, `view`, `create`, `edit` (titles only) and `list`, and they read `actions/runs` (`tools/runner/herald.sh`, `tools/jack`). GitHub allows issue comments under pull-request write. The herald's one other call, `gh workflow run` on the runner, becomes the filer's. NOT CHECKED: a session's calls outside the verbs. They would be refused, and seen.
3. His `decision grant` of the filer App, a capability grant as seq 2131's was.
4. **After the row merges,** one paste on steel as root: the installer at `main`'s hash, with the staging directory he fills, and then the check. It fetches the runners' registration tokens with his login: five, or six or seven with §1's second runners.
5. **One paste to the runner:** the five workflows to its `main`, and `counsel.yml` and `counsel-sign.yml` to `counsel-requests` as well, since a push there runs that branch's copies (re-cut line 50). It goes under a pause of ruleset 29485726.
6. **One `fix`** stating items 2, 4 and 5, or one for each.

That is three to five entries, and the check's timer is one more, under host-units. So the count to L1's exit is 17 to 23, or 16 to 22 without MAINT2's grant.

## 5. What it costs

- **Memory:** the heavy jobs stay on two runners, as now.
- **The two-lane rule** (`run.yml` lines 24 to 27) is kept where memory allows: a party with a second runner keeps its long work off its deadline work. Where memory does not allow it, the cost is this replay, with one runner per party:
  - **in the quiet week of 18 to 26 December:** 1 of 62 reviewer streams ends more than 100 minutes after filing;
  - **in the busy week of 11 to 17 December:** 4 of 53 streams do, and so do 4 of the builder's 83 resolutions, against 1 and 1 as they ran.
  - **What lateness costs.**
    - A late stream leaves a window with no forecasts.
    - A forecast still open past its `resolves_by` becomes an expiry with Y = 0 (`judge/status.py` lines 112 to 119).
    - C2's exit is read from that score (CHARTER line 119).
- **Disk:** five clones of about 1.45 GB each, and two `opencode` stores.
- **Each runner workflow is installed twice:** once by item 5, and again by L1b to L1e's installs.
- **A stale header.** `counsel-sign.yml` line 8 calls its job heavy: "a proposal's check (tests, pins, count) takes minutes". That is stale. `tools/jack` calls `the_check` only at its line 245, in `v_push`, and not in `v_proposal` (line 132).

## 6. Counsel's interest

- Counsel's key moves into a user that runs only counsel's jobs.
- Counsel's request branch gains a ruleset that counsel's own pushes pass, since they are made as his login from outside steel.
- Route 4 was open to every session, in counsel's name.
