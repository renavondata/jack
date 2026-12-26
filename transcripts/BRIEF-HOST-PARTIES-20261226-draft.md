<!-- Counsel's text, 26 December 2026, cut again after runner #2224's read (ADVISER.md 1204 to 1208). It binds nothing until the sovereign's `decision grant` names its SHA-256 (A2.10). Read against jack's `main` at `26acae4c` and opencode-runner's at `b2f8fdaa41cdac4718a1bda17236981e0072d54b`. -->

# BRIEF-HOST-PARTIES-20261226: each party's key in a user of its own, and who may start a run

## What it rests on, and what his grant sets aside

- **His ruling 2 of 13 December**, as he had it entered (ADVISER.md 793, the note's §1, choice 2): "Host first, landed as reversible engineering through the lane: tests and the reviewer, no counsel text or outside reads."
- **This is a counsel text for host work, read by another family.** So his grant sets that ruling aside for this text alone. It also sets aside three parts of the reversible re-cut:
  - line 48, "no host text is to be written";
  - line 31's templates, `lane-build.md` and `lane-read.md`, for this row, which has its own (§3);
  - the table at line 33, which this text extends by §3's row.
- **Why a text.** The re-cut's line 40, which he granted, lists among his acts "the parties' keys kept apart; a user of the lane's own".
  - Keeping the keys apart takes code: each run must reach its party's runner, and only the filers may start one.
  - The re-cut's line 21 has code "written to a text he has read", and no row of its §4 covers this.
- **If he does not grant it,** his paste alone can give one user of the lane's own for every job, with his login kept off steel. That closes route 5 of ADVISER.md 1166, under which sessions push as his login.
  - The keys stay together, so that is short of line 40's first act.
  - Routes 1 to 3 of ADVISER.md 1165 stay open. Every session could then read the court App's key and file a run as the App, whatever its prompt (`run.yml` lines 50 to 54).
- **Not here:**
  - the check's timer, which is the host-units row's;
  - the hkjc stream, which stays suspended until MAINT3's row is on `main` (ADVISER.md 1181).

## 1. The users

There are five system users. Each has no password, a `nologin` shell and a home of mode 700, and each holds only what its row names. `g` is his own user on steel.

| user | from `g`'s home | `gh` as | git pushes with | runners | its jobs |
|---|---|---|---|---|---|
| `jack-builder` | `~/.ssh/jack-builder` and `.pub`; the court App's `~/.config/jack/app-id` and `app.pem`; the model keys' `.env` | the court App | the court App's token | `builder`; a second, `builder` and `build` | sessions whose header names the builder's key; the re-proposer for the builder |
| `jack-reviewer` | the same, with `jack-reviewer` | the court App | the court App's token | `reviewer`; a second, `reviewer` and `build`, if §1's rule allows | the same, for the reviewer |
| `jack-herald` | `~/.ssh/jack-herald` and `.pub`; the court App's two files | the court App; the filer App for its dispatch | the court App's token | `herald` | `herald.yml` |
| `jack-counsel` | `~/.ssh/jack-counsel-3` and `.pub`; counsel's token, `~/.config/jack/gh-counsel` | counsel's token (`assize-reviewer`) | counsel's token | `counsel` | `counsel.yml`, `counsel-sign.yml` |
| `jack-lane` | nothing | the filer App | nothing: it pushes nowhere | `lane` | `diary.yml`; `run.yml`'s `route`; `repropose.yml`'s fallback |

- **Moved, not copied.** Each key and token is moved, and each file's hash is checked after the move. The court App's two files go to the three homes that use them and then leave `g`'s.
- **Not moved anywhere.** The keys of `builder-1`, `reviewer-1` and `counsel-1` go to no home; the exit's text revokes them.
- **The filer App's two files** come from the staging directory, not from `g`'s home. They go to `~/.config/jack-filer/` in `jack-herald` and `jack-lane`, and are read through `gh-as-app`'s `JACK_APP_DIR` (its line 7).
- **Clones and sessions.** Each user but `jack-lane` holds its own clone of jack over HTTPS. Only the builder and the reviewer hold `opencode` and its configuration, each with a throwaway data directory per job.
- **The pushes.** `git-credential-app` and `git-credential-counsel`, in `tools/host/parties/`, are installed by root to `/usr/local/libexec/jack/` with mode 755. They run as the user that calls them, and each user's `~/.gitconfig` names its helper for `https://github.com`.
  - `git-credential-app` mints an installation token from that user's court App files, as `gh-as-app` lines 7 to 14 do.
  - `git-credential-counsel` gives counsel's token as it lies.
  - Neither holds anything of its own, and nothing new runs as root.
  - Two other ways were weighed, and the text does not take them:
    - a root service handing out tokens, which would add privileged code for nothing that a session needs;
    - a write deploy key per user, whose pushes GitHub attributes in a way NOT CHECKED here.
- **His login stays off the jobs.** No user but `g` holds his SSH key or his `gh` login, and `g` runs no runner. So no job on steel pushes as his login.
- **The staging directory** holds exactly three files, which he puts there:
  - `filers`, the filer App's bot login and `assize-reviewer`, one to a line;
  - `filer-app/app-id`;
  - `filer-app/app.pem`.
- **The runners.**
  - **Their caps.**
    - The first run of the installer reads `MemoryPeak` (`systemctl show -p MemoryPeak`) of today's units `steel-opencode`, `steel-opencode-2` and `steel-herald`, before it stops them. It writes the readings to `/etc/jack/caps` (root, mode 644).
    - A later run reads that file and reads the units again never.
    - Each builder and reviewer runner is capped at the higher of the two session units' peaks, and at least 4 GB.
    - The herald is capped at its own peak, and at least 1 GB.
    - Each cap is rounded up to a whole GB.
    - The counsel and lane runners get no cap, since their jobs ran inside the session units and have no peak of their own.
  - **Their number.**
    - The builder, reviewer, herald, counsel and lane runners are always registered.
    - The second runners are tried in a fixed order, the builder's and then the reviewer's. Each is registered only if `MemTotal` is at least the sum of the caps of every runner registered so far plus its own. An uncapped runner counts as nothing.
    - A party with no second runner has its one runner carry both of its labels.
    - The installer prints `MemTotal`, each cap and the sum. It also prints `MemoryCurrent` of a unit named `ollama`, if there is one, without counting it.

## 2. Who may start a run

- **The filer App** is a second GitHub App, with issues and actions write, installed on the runner only. Its files lie only in `jack-herald` and `jack-lane`, where no session runs.
- **`/etc/jack/filers`** lists the logins that may start a run. It is outside jack's tree and every home: the directory is owned by root with mode 755, and the file by root with mode 644. The installer writes it from the staging directory's `filers`, so neither a proposal nor a session can change it.
- **`run.yml` has two jobs.** Its `if:` keeps the label test alone, and each test below is in a script, so that a test can run it.
  - **`route`,** on the `lane` runner:
    1. It reads the label's sender and the issue's opener from the event, through `env:`, and goes on only if each is listed in `/etc/jack/filers`.
    2. It takes the body from the event's payload, through `env:`. The header is the lines before the first blank line, at most four.
    3. It refuses a header with no `key:` line, and a `key:` other than `~/.ssh/jack-builder` or `~/.ssh/jack-reviewer`.
    4. It sets the session job's labels: `self-hosted` and the party, with `build` beside them when the issue carries `build`.
  - **The session job** needs `route`, and its `runs-on` is `route`'s labels. Its first step, S1, does three things:
    - it repeats the filers test and the header test;
    - it refuses a `key:` that is not its own user's, and an issue whose body was ever edited (GraphQL's `lastEditedAt`, which covers the courier's interval between filing and `then_labels`);
    - it takes the prompt from the event's payload, through `env:`, never inline in a `run:`.
- **`repropose.yml`.**
  - Its first job runs on the runner of `inputs.party`, refused unless that is `builder` or `reviewer`.
  - Its script goes on only if the actor, read through `env:`, is listed in `/etc/jack/filers`.
  - It sets the output `fallback` to `yes` only once the actor has passed and `repropose.py` has refused.
  - The fallback filing moves to a second job on the `lane` runner. That job runs only if `fallback` is `yes`, and its own script checks the actor against `/etc/jack/filers` again before it files.
- **`diary.yml`** runs on the `lane` runner and files as the filer App.
- **`herald.sh` dispatches as the filer App** when `~/.config/jack-filer/app-id` and `app.pem` are in its home, and as today otherwise. So between the row's merge and his install, the herald runs as it does now.
- **`counsel.yml` and `counsel-sign.yml`** run on the `counsel` runner.
- **`counsel-requests` gains a ruleset.** It restricts creation, update and deletion, with Organization admin as its only bypass. That closes route 4 only because §1 keeps his login off steel.
- **Left open:** two routes, each signed on `main`'s log, and so seen, but not refused.
  - A merged proposal that changes another party's template under `transcripts/`, which is in all three parties' paths.
  - A merged proposal that changes the filers' own code. That is `herald.sh` after this row, and the diary's body after L1e. It is lane code in a builder's path (`judge/scope.json`), so such a change can file a run as the filer.

## 3. The row

| item | branch | May change |
|---|---|---|
| each party's user and runners, and who may start a run, as §1 and §2 | `LANE-20261226-host-parties` | `tools/host/parties/`, `tools/runner/host/workflows/`, `tools/runner/herald.sh`, `tests/test_host_parties*.py`, `tests/test_runner_herald*.py` |

- **Its templates.** `transcripts/sessions/host-parties-build.md` and `host-parties-read.md` come with this text's proposal, in the form of `maint2-herald-build.md` and `maint2-read.md`. The first builds the row, and proposes it only after the second passes. Each checks his grant of this text by its hash.
- **The installer and its check** are `tools/host/parties/install.sh` and `check.sh`, in the form of `transcripts/runner/host.md` §2.
  - **The installer** can be run again safely, and has a `--root` mode for its tests. It refuses:
    - a staged file other than §1's three, or one of them missing;
    - a file §1 moves that is missing from `g`'s home;
    - any running `Runner.Worker`;
    - a local branch of `g`'s checkout that is ahead of `origin`.
  - **The check** prints `ok` or `FAIL` for each item. A `FAIL` on the filer App's files in `jack-herald` matters most: after §4 item 5 the court App cannot dispatch, so without them the herald's first re-proposal stops its run.
    - each unit's `User=`;
    - each home's files, exactly as §1's row names them, with their modes;
    - `gh auth status`, which should show no login;
    - that `g`'s `gh` hosts file is unreadable;
    - as each user but `jack-lane`, a `git fetch` and a `git push --dry-run`;
    - `/etc/jack`, `/etc/jack/filers` and `/etc/jack/caps`, each with its owner and mode.
- **The workflows as changed** go in `tools/runner/host/workflows/`: `run.yml`, `repropose.yml`, `counsel.yml`, `counsel-sign.yml` and `diary.yml`. Each is read from the runner only at `b2f8fdaa…`, and differs from it only as §1 and §2 say. `tools/runner/workflows/` stays the pieces' own path, and L1b to L1e are cut again from these files.
- **The tests** run `route`'s, S1's and `repropose.yml`'s scripts and the installer on fixtures. Each refusal of §2 and §3 has a fixture that it refuses and a twin that passes:
  - a sender not in `filers`;
  - an opener not in `filers`;
  - a header with no `key:`;
  - a `key:` of another party;
  - an edited body;
  - an unlisted actor in both of `repropose.yml`'s jobs;
  - each of the installer's four refusals.
- **No pin.** The tests stand alone, as for the maintenance rows. No session of this row writes under `pins/`.
- **Size.** The tests are estimated at 150 lines, 273 when scaled by 1.82, and the helpers are shell. **Bound: 280 counted lines.**
  - That is the host row's line in `BRIEF-CAP3-20261221-draft.md`, within its rows' bound of 12,928.
  - Until CAP3's push lands, BRIEF-CAP2's 10,368 binds, and the row waits.

## 4. His acts, in order

1. **His `decision grant` of this text.**
2. **In GitHub's settings, at one sitting off the log:**
   - create the filer App, install it on the runner only, and put its two files and `filers` in the staging directory;
   - add §2's ruleset, and confirm that neither App and not `assize-reviewer` holds the Organization admin role.
3. **His `decision grant` of the filer App,** a capability grant, as seq 2131's was.
4. **After the row merges, two pastes back to back, the runner's first.**
   - **To the runner:** the five workflows to its `main`, and `counsel.yml` and `counsel-sign.yml` to `counsel-requests` as well, since a push there runs that branch's copies (re-cut line 50). It goes under a pause of ruleset 29485726.
     - From then until the next paste, every job but the herald's queues, since no runner yet carries the labels the new workflows ask for.
     - The herald runs on today's unit, as today. Its filer App files are not yet in a home, so it dispatches as the court App, and the re-proposals it dispatches queue with the rest.
   - **On steel, as root:** the installer at `main`'s hash, with the staging directory, and then the check. It fetches the runners' registration tokens with his login: five, six or seven, as §1's rule gives. Once the new runners are up, the queued jobs run, each as its own user.
   - In this order no job ever runs as a user other than its own. In the other order, a job queued under today's `build` label would run on the builder's second runner as `jack-builder`.
5. **In GitHub's settings again:** read what the court App holds, and set its `issues` and `actions` write to read.
   - This comes last, since until item 4 the diary, the re-proposer and the herald file and dispatch as the court App.
   - From then on, GitHub itself refuses routes 1 to 3 to the court App, and also a session's dispatch of `diary.yml`.
   - On jack, the hands call `gh pr` `checks`, `close`, `comment`, `merge`, `view`, `create`, `edit` (titles only) and `list`, and they read `actions/runs` (`tools/runner/herald.sh`, `tools/jack`). GitHub allows issue comments under pull-request write, and the herald's dispatch is now the filer's. NOT CHECKED: a session's calls outside the verbs. They would be refused, and seen.
6. **One `fix`** stating items 2, 4 and 5, or one for each.

That is three to five entries, and the check's timer is one more, under host-units. So the count to L1's exit stays MAINT3's 19 to 25 (its line 59).

## 5. What it costs

- **Memory.** The heavy jobs run on up to four capped runners, where today there are two. The caps keep a runaway job inside its own unit.
- **Lateness, from the busy week of 11 to 17 December, replayed for each layout** (ADVISER.md 1208):

  | layout | of 319 forecasts, resolved after `resolves_by` | of 53 reviewer streams, ending over 100 min after filing |
  |---|---|---|
  | as it ran: two shared runners | 22 | 1 |
  | one runner per party | 46 | 8 |
  | the builder with a second runner, the reviewer without | 22 | 8 |
  | a second runner each | 22 | 1 |

  - **What a miss costs.** A forecast still open past its `resolves_by` becomes an expiry with Y = 0 (`judge/status.py` lines 114 to 119), which counts against liveness (CHARTER line 102). A late stream leaves a window with no forecasts.
  - So the builder's second runner is what keeps the resolutions as they are. If §1's rule refuses the reviewer's, the price is the streams.
- **Counsel's own sessions.** A body filed without a template's header no longer runs (§2, `route` step 3). That covers counsel's raw filings (`counsel-act.py` lines 132 and 133) too.
- **Disk:** five clones of about 1.45 GB each, and two `opencode` stores.
- **Each runner workflow is installed twice:** once by item 4, and again by L1b to L1e's installs.
- **A stale header.** `counsel-sign.yml` line 8 calls its job heavy: "a proposal's check (tests, pins, count) takes minutes". That is stale. `tools/jack` calls `the_check` only at its line 245, in `v_push`, and not in `v_proposal` (line 132).

## 6. Counsel's interest

- Counsel's key moves into a user that runs only counsel's jobs.
- Counsel's request branch gains a ruleset that counsel's own pushes pass, since they are made as his login from outside steel.
- Route 4 was open to every session, in counsel's name.
