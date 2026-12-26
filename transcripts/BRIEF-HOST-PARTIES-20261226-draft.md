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
| `jack-builder` | `~/.ssh/jack-builder` and `.pub`; the court App's `~/.config/jack/app-id` and `app.pem`; the model keys' `.env` | the court App | the court App's token | `builder`; a second, `builder` and `build`, if §1's rule allows | sessions whose header names the builder's key; the re-proposer for the builder |
| `jack-reviewer` | the same, with `jack-reviewer` | the court App | the court App's token | `reviewer`; a second, `reviewer` and `build`, if §1's rule allows | the same, for the reviewer |
| `jack-herald` | `~/.ssh/jack-herald` and `.pub`; the court App's two files | the court App; the filer App for its dispatch | the court App's token | `herald` | `herald.yml` |
| `jack-counsel` | `~/.ssh/jack-counsel-3` and `.pub`; counsel's token, `~/.config/jack/gh-counsel` | counsel's token (`assize-reviewer`) | counsel's token | `counsel` | `counsel.yml`, `counsel-sign.yml` |
| `jack-lane` | nothing; it holds a clone of jack to read, over HTTPS with no credential, since jack is public | the filer App | nothing: it pushes nowhere | `lane` | the two clocks; `diary.yml`; `run.yml`'s `route`; `repropose.yml`'s fallback |

- **Moved, in the end.** Each key and token is first copied to its new home, and each copy's hash is checked against the original. The court App's two files go to the three homes that use them.
  - Only at the installer's last step, once the check's gate has passed (§3), are the originals removed from `g`'s home, today's three runner units stopped and unregistered, and `g`'s two timers disabled.
  - So until that step, everything the installer has done can be undone by removing what it added (§4 item 4's way back), and today's lane is untouched.
- **Not moved anywhere.** The keys of `builder-1`, `reviewer-1` and `counsel-1` go to no home; the exit's text revokes them.
- **The filer App's two files** come from the staging directory, not from `g`'s home. They go to `~/.config/jack-filer/` in `jack-herald` and `jack-lane`, and are read through `gh-as-app`'s `JACK_APP_DIR` (its line 7).
- **Clones and sessions.** Each user holds its own clone of jack over HTTPS. `jack-lane`'s is for reading `main`'s log and the templates, which `diary.yml` (its lines 47 to 50 and 111) and `repropose.yml`'s fallback (its line 52) read. Only the builder and the reviewer hold `opencode` and its configuration, each with a throwaway data directory per job.
- **The pushes.** `git-credential-app` and `git-credential-counsel`, in `tools/host/parties/`, are installed by root to `/usr/local/libexec/jack/` with mode 755. They run as the user that calls them, and each user's `~/.gitconfig` names its helper for `https://github.com`.
  - `git-credential-app` mints an installation token from that user's court App files, as `gh-as-app` lines 7 to 14 do.
  - `git-credential-counsel` gives counsel's token as it lies.
  - Neither holds anything of its own, and nothing new runs as root.
  - Two other ways were weighed, and the text does not take them:
    - a root service handing out tokens, which would add privileged code for nothing that a session needs;
    - a write deploy key per user, whose pushes GitHub attributes in a way NOT CHECKED here.
- **The clocks move to `jack-lane`.**
  - Today they are two user timers under `g`, set out in the runner's README, lines 16 to 21: `herald-tick.timer` every two minutes, and `jack-diary.timer` at :10 of every hour and at :20 of every third hour (UTC).
  - Each tick dispatches as the court App from `g`'s home, and falls back to his login (`host/herald-tick.service.d/app.conf` and `host/jack-diary.service.d/app.conf` at `b2f8fdaa`). `diary.yml` runs only when ticked.
  - **In their place,** `tools/host/parties/units/` holds `herald-tick.service`, `herald-tick.timer`, `jack-diary.service` and `jack-diary.timer`, system units with `User=jack-lane`, on today's two schedules.
  - Each tick dispatches its workflow as the filer App, through `gh-as-app` with `JACK_APP_DIR` set to `jack-lane`'s `~/.config/jack-filer`, and with no fallback. A tick that cannot dispatch fails, and is seen in the unit's status.
  - The installer copies `gh-as-app` from jack's `tools/runner/gh-as-app` to `/usr/local/libexec/jack/`, installs the four units without starting them. `g`'s two user timers are stopped by §4's paste and disabled by the installer's last step. §4's paste starts the new timers last. It leaves their files, which are in gfrmin/ops, alone.
  - NOT CHECKED: the units in gfrmin/ops themselves. The schedules are the README's.
- **His login stays off the jobs.** No user but `g` holds his SSH key or his `gh` login, and `g` runs no runner. So no job on steel pushes as his login.
- **The staging directory** holds exactly three files, which he puts there:
  - `filers`, the filer App's bot login and `assize-reviewer`, one to a line;
  - `filer-app/app-id`;
  - `filer-app/app.pem`.
- **The runners.**
  - **Their caps.** These are today's caps, read by the first run of the installer before it stops today's units (`systemctl show -p MemoryMax`), and kept in `/etc/jack/caps` (root, mode 644), which a later run reads instead.
    - The builder's runner that carries `build` takes `steel-opencode-2`'s cap, today's build lane: 12 GB (STEEL.md line 272).
    - Every other session runner takes `steel-opencode`'s cap: 10 GB (STEEL.md entry 13, part A). That covers the reviewer's runners, whatever their labels, and the builder's second.
    - **That is a price for the reviewer.** Its reads and pins run the same heavy checks as the builder's: `unittest discover`, the build's checks again, and `pins/run.py`. Today they run on `steel-opencode-2` at 12 GB, which "reaches its 12 GB cap when it runs the tests" (STEEL.md line 272). Under 10 GB they may not finish, and that is NOT CHECKED.
    - A read stopped by its cap fails and is seen. If the first one is, counsel says so, and he may raise the reviewer's cap to 12 in `/etc/jack/caps` and rerun the installer. Then the two session runners come to 24 GB, and 34.8 of 31 with ollama and the desktop.
    - The herald takes `steel-herald`'s cap. If that unit has none, it takes the unit's `MemoryPeak`, rounded up to a whole GB, and at least 1 GB.
    - The counsel and lane runners get no cap, since their jobs ran inside the session units and have no figure of their own.
  - **Their number.**
    - The builder, reviewer, herald, counsel and lane runners are always registered.
    - The second runners are tried in a fixed order, the builder's and then the reviewer's. Each is registered only if `MemTotal` is at least the sum of the caps of every runner registered so far plus its own. An uncapped runner counts as nothing.
    - A party with no second runner has its one runner carry both of its labels.
    - The installer prints `MemTotal`, each cap and the sum. It also prints `MemoryCurrent` of a unit named `ollama`, if there is one, without counting it.
  - **What that gives on steel as recorded:** 31 GB (STEEL.md entry 12).
    - The builder's runner is 12 GB, the reviewer's 10 and the herald about 1: 23 GB. The builder's second, at 10 GB more, makes 33, which is over 31, so the rule refuses it, and the reviewer's second too.
    - So, as steel stands, each party has one runner, and §5's second row is the price.
    - The builder's second comes only if the sum fits: if `MemTotal` grows, or if he lowers a cap. The caps are kept in `/etc/jack/caps`, which he may edit as root, and a rerun of the installer reads that file and applies the rule again.
    - ollama is not in the sum, and stopping it changes neither figure. With ollama (7.8 GB) and the desktop (about 3 GB), the two session runners at their caps come to 32.8 of 31 GB, the same sum as today's. STEEL.md line 282 calls that "too little with it running". The caps keep a runaway inside its own unit.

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
  - Its first job's `runs-on` is an expression that can give only `builder`'s or `reviewer`'s labels: the reviewer's when `inputs.party` is `reviewer`, the builder's otherwise. Its script then refuses a `party` other than `builder` or `reviewer`, and one that is not its own user's. So a dispatch naming another party reaches no other user's runner.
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
  - **The installer** can be run again safely. It has a `--root` mode for its tests, and a `--preflight` mode that runs its first, second and fourth refusals below and changes nothing. It refuses:
    - a staged file other than §1's three, or one of them missing;
    - a file §1 moves that is missing from `g`'s home;
    - any running `Runner.Worker`;
    - a local branch of `g`'s checkout that is ahead of `origin`.
  - **The check** prints `ok` or `FAIL` for each item. It runs in two modes.
    - **`--gate`,** run by the installer before its last step, on what the steps before it made. The last step runs only if every item is `ok`:
      - each new runner unit's `User=`, and each new runner `online` (`gh api …/actions/runners`, with his login);
      - each new home's files, exactly as §1's row names them, with their modes;
      - `gh auth status` as each new user, which should show no login;
      - that `g`'s `gh` hosts file is unreadable to each new user;
      - as each new user but `jack-lane`, a `git fetch` and a `git push --dry-run`;
      - `/etc/jack`, `/etc/jack/filers` and `/etc/jack/caps`, each with its owner and mode;
      - the filer App's files in `jack-herald` and `jack-lane`. A `FAIL` there matters most: after §4 item 5 the court App cannot dispatch, so without them the herald's first re-proposal stops its run, and no tick dispatches;
      - `jack-lane`'s four units installed and not started, and `g`'s two timers inactive.
    - **Full,** run by §4's paste after "Live again". It runs every `--gate` item, and then:
      - today's three units are gone;
      - the originals are gone from `g`'s home;
      - `g`'s two timers are disabled;
      - `jack-lane`'s two timers are active.
- **The workflows as changed** go in `tools/runner/host/workflows/`: `run.yml`, `repropose.yml`, `counsel.yml`, `counsel-sign.yml` and `diary.yml`. Each is read from the runner only at `b2f8fdaa…`, and differs from it only as §1 and §2 say. `tools/runner/workflows/` stays the pieces' own path, and L1b to L1e are cut again from these files.
- **The tests** run `route`'s, S1's and `repropose.yml`'s scripts and the installer on fixtures. Each refusal of §2 and §3 has a fixture that it refuses and a twin that passes:
  - a sender not in `filers`;
  - an opener not in `filers`;
  - a header with no `key:`;
  - a `key:` of another party;
  - a `key:` of neither the builder nor the reviewer, such as `~/.ssh/jack-herald`;
  - an edited body;
  - an unlisted actor in both of `repropose.yml`'s jobs;
  - a `party` other than the builder or the reviewer;
  - each of the installer's four refusals;
  - `--preflight` on each of its three refusals, with the fixture tree byte for byte the same after it;
  - a `--gate` item that fails, after which the last step has not run and the originals are still in the fixture home; its twin is a clean gate, after which they are gone;
  - §1's rule for the second runners: a sum of caps over `MemTotal`, where the runner is not registered, and its twin under it, where it is;
  - a second run of the installer, which reads `/etc/jack/caps` and reads no unit.
- That is 19 cases with their twins, counting `repropose.yml`'s two jobs as two. Each script's cases sit in one table, with one harness per script.
- **No pin.** The tests stand alone, as for the maintenance rows. No session of this row writes under `pins/`.
- **Size, estimated again for this cut.**
  - The cases: 19 rows of about 5 lines, about 95.
  - The harnesses and fixtures: about 90, for `route` and S1 from the workflow's own scripts, `repropose.yml`'s two jobs, and the installer's fixture homes and `/etc/jack` under `--root`.
  - That is about 185 lines, and 337 when scaled by 1.82, as BRIEF-CAP2 scales. The helpers and units are shell or plain text, so not counted.
  - **Bound: 340 counted lines.**
- **Its room.** CAP3 counts this row at 280 (its table, from the first cut), within its rows' bound of 12,928. The other 60 come out of CAP3's margin of 289, which BRIEF-ONERUN-20261226's rows have already drawn on by 20. That leaves 209. CAP3 is not changed for it. Until CAP3's push lands, BRIEF-CAP2's 10,368 binds, and the row waits.

## 4. His acts, in order

1. **His `decision grant` of this text.**
2. **In GitHub's settings, at one sitting off the log:**
   - create the filer App, install it on the runner only, and put its two files and `filers` in the staging directory;
   - add §2's ruleset, and confirm that neither App and not `assize-reviewer` holds the Organization admin role.
3. **His `decision grant` of the filer App,** a capability grant, as seq 2131's was.
4. **After the row merges, one paste, from a quiet start.** It goes in this order, each step tested before the next:
   - **First, what can be tested with the lane still on.** It runs the installer's `--preflight` mode: the three refusals that depend on nothing the later steps change, which are the staged files, the files §1 moves from `g`'s home, and `g`'s checkout against `origin`. It stops there on any of them, with nothing switched off.
   - **Quiet.**
     - It stops `g`'s two timers.
     - It disables `diary.yml`, `herald.yml`, `counsel.yml` and `counsel-sign.yml` on the runner, with his login. Counsel also holds its pushes until the paste reports.
     - It prints the forecasts open on `main` whose `resolves_by` falls in the next three hours, since those will expire.
     - It waits until the runner has no run queued or in progress, which can take up to a session's 180 minutes (`run.yml` line 29), and prints the runs it waits on.
   - **The workflows.** The five go to the runner's `main`, and `counsel.yml` and `counsel-sign.yml` go to `counsel-requests` as well, since a push there runs that branch's copies (re-cut line 50). This is done under a pause of ruleset 29485726.
   - **The install.** As root on steel, the installer at `main`'s hash, with the staging directory. It fetches the runners' registration tokens with his login: five, six or seven, as §1's rule gives. It runs the check's `--gate`, and only then its last step (§1).
   - **Live again.** It enables the four workflows, starts `jack-lane`'s two timers, and runs the full check. A `FAIL` there comes after the last step, so it is reported for counsel to read, with no way back by the paste.
   - **If the install stops after the workflows have gone,** it has stopped before its last step, so today's units and `g`'s files are as they were (§1). The paste then puts the lane back as it was before it began, and says so:
     - the new runners unregistered, and their units stopped;
     - the runner's five workflows at `b2f8fdaa` again, on `main` and on `counsel-requests`;
     - the four workflows enabled;
     - `g`'s two timers started.
     - The new users, homes and `/etc/jack` files stay. The installer's steps are re-runnable (§3), so a later paste can begin again from them.
   - **Once the installer's last step has begun,** there is no way back by the paste. A stop there is reported with what it had done, for counsel to read and a later run of the installer to finish.
   - From a quiet start nothing is queued under today's labels. So no job runs as a user other than its own, and no re-proposal is dispatched as the court App and then refused.
   - While it waits and installs, the diary does not tick and the herald does not merge. A forecast whose `resolves_by` falls in the interval expires (§5), even though the diary lists its writ for two days more (`due.py`'s line 29). The paste prints how many those are before it waits. A stream's window that falls in the interval has no forecasts.
5. **In GitHub's settings again:** read what the court App holds, and set its `issues` and `actions` write to read.
   - This comes last, since until item 4 the diary, the re-proposer and the herald file and dispatch as the court App.
   - From then on, GitHub itself refuses routes 1 to 3 to the court App, and also a session's dispatch of `diary.yml`.
   - On jack, the hands call `gh pr` `checks`, `close`, `comment`, `merge`, `view`, `create`, `edit` (titles only) and `list`, and they read `actions/runs` (`tools/runner/herald.sh`, `tools/jack`). GitHub allows issue comments under pull-request write, and the herald's dispatch is now the filer's. NOT CHECKED: a session's calls outside the verbs. They would be refused, and seen.
6. **In gfrmin/ops,** the two user units `herald-tick` and `jack-diary` leave `hosts/steel-legend/systemd/`, so that no deploy of that repository enables `g`'s timers again. It is an act of his outside the log.
7. **One `fix`** stating items 2, 4, 5 and 6. A `fix` zeroes the forecasts then open, unless a window registers it (re-cut line 23). So it is one `fix`, not three, and item 4's paste prints how many are open before he enters it.

That is three entries: his grant of this text, his grant of the filer App, and the `fix`. The check's timer is one more, under host-units. So the count to L1's exit stays MAINT3's 19 to 25 (its line 59).

## 5. What it costs

- **Memory.** As steel stands, two session runners at 12 and 10 GB, as today (§1).
- **Lateness.**
  - **What the log shows.** Of the 314 forecasts whose `resolves_by` fell in 11 to 17 December, 138 had their first resolution signed after it, and one has none. For `world.renavon` alone it is 120 of 294 (`main`'s `log.jsonl`, `ts` against `resolves_by`; ADVISER.md 1210). Each is an expiry.
  - **What the runners add.** A replay of that week's sessions models only the wait for a runner. Each session runs first in first out, at its own duration, on the runners each layout gives, and a merge is taken as 60 minutes after its session. It does not model the rest of what made those 138 (ADVISER.md 1208):

    | layout | of 319 forecasts in the replay, resolved after `resolves_by` | of 53 reviewer streams, ending over 100 min after filing |
    |---|---|---|
    | two shared runners, as today | 22 | 1 |
    | one runner per party | 46 | 8 |
    | the builder with a second runner, the reviewer without | 22 | 8 |
    | a second runner each | 22 | 1 |

  - So one runner per party adds about 24 expiries a busy week to the log's 138. The builder's second runner takes them away, and as steel stands (§1) it does not fit.
  - **What an expiry costs.** A forecast still open past its `resolves_by` becomes an expiry with Y = 0 (`judge/status.py` lines 114 to 119), which counts against liveness (CHARTER line 102). A late stream leaves a window with no forecasts.
- **Counsel's own sessions.** A body filed without a template's header no longer runs (§2, `route` step 3). That covers counsel's raw filings (`counsel-act.py` lines 132 and 133) too.
- **Disk:** five clones of about 1.45 GB each, and two `opencode` stores.
- **Each runner workflow is installed twice:** once by item 4, and again by L1b to L1e's installs.
- **A stale header.** `counsel-sign.yml` line 8 calls its job heavy: "a proposal's check (tests, pins, count) takes minutes". That is stale. `tools/jack` calls `the_check` only at its line 245, in `v_push`, and not in `v_proposal` (line 132).

## 6. Counsel's interest

- Counsel's key moves into a user that runs only counsel's jobs.
- Counsel's request branch gains a ruleset that counsel's own pushes pass, since they are made as his login from outside steel.
- Route 4 was open to every session, in counsel's name.
