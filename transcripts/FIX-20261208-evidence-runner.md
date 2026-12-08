# FIX-20261208-evidence-runner: the tool that lists the installed workflows by hash

Counsel's text, 8 December 2026, for the sovereign's read (CHARTER A2.10). The builder makes it under `transcripts/sessions/fix.md`, on branch `FIX-20261208-evidence-runner`, and proposes it. It adds one tool and its test, and one argument in one session template. It was written against jack's `main` at `bb53c2fe`, and its citations of the private runner, `renavondata/opencode-runner`, are at `e0fef14f`.

**Why.**
- **No piece of L1 is in without it.** The re-cut's fourth condition (`transcripts/RECUT-C2-20261206.md` line 36) is evidence on `main` giving the installed workflow's SHA-256, equal to the shell's, "by the tool `transcripts/sessions/evidence.md` step 3 names, unbuilt". That tool is `tools/evidence/runner.py`. No file under `tools/evidence/` is on `main` today (`git ls-tree origin/main tools/evidence/` prints nothing).
- **L1a's text says this text orders it** (`transcripts/L1A-20261208-herald.md`, "Install, and when it is in").
- **It is not a piece.** It moves no hand, so the piece templates do not apply. Like the FIX before it, it is built under `fix.md`, and his grant of this text is the gate the courier checks.

**What it does, and does not.**
- It reads the runner's `.github/workflows/` at the runner's `main`, by read-only `gh api`, as the session's `gh` login. It writes one file, `transcripts/evidence/runner-<stamp>.json`, in the form `transcripts/windows/C2c-1.json`'s `evidence.runner` gives: "a JSON list of {workflow: name, sha256: hex64}", one per file, over the bytes GitHub returns. It prints the runner's commit it read, for the session's report; the file does not hold it. If any read fails it exits non-zero and writes nothing.
- **It decides nothing.** A piece's fourth condition is read by comparing the newest such file on `main` (as that entry says it is read) with the SHA-256 of the piece's shell on `main`. No judge rule, pin or status line makes that comparison yet. The file is the evidence builder's word, unreviewed, and only someone who can read the private runner can check it against the runner.
- **What it cannot show.** It shows what GitHub serves as the runner's `main`, not what a job ran. A run of the workflow from another ref, or a change made and undone between two evidence files, is not seen. The re-cut's "at `main`'s bytes by hash" (line 50) is about the body a run fetches, and this tool does not touch it.
- **Steps 1, 2 and 4 of `evidence.md` stay unbuilt.** Their scripts are not on `main`. An `evidence` session filed now runs them, each refuses for want of its file, and the session proposes what was produced, as the template already says ("If a script refuses, report its output verbatim and propose what was produced"). For a piece's evidence counsel files it with the window `C2c-1`, the one window file on `main`. Step 3 does not read the window; the session's title and the other steps' files carry its name.

**The change.**
1. **A new file, `tools/evidence/runner.py`,** exactly these 41 lines:

```
"""The runner's workflows by hash (transcripts/sessions/evidence.md step 3; RECUT-C2-20261206 line 36).

Reads .github/workflows/ of renavondata/opencode-runner at its main, by read-only `gh api`, and writes
transcripts/evidence/runner-<stamp>.json as transcripts/windows/C2c-1.json's `evidence.runner` describes it: a JSON
list of {workflow: name, sha256: hex64}, one per file, over the bytes GitHub returns. It prints the file's path and
the runner's commit it read. It decides nothing, and exits non-zero if any read fails. Usage: runner.py [stamp]."""
import datetime
import hashlib
import json
import os
import subprocess
import sys

REPO = "renavondata/opencode-runner"
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def gh(path, raw=False):
    accept = ["-H", "Accept: application/vnd.github.raw"] if raw else []
    return subprocess.run(["gh", "api", *accept, path], check=True, capture_output=True).stdout


def main(argv):
    stamp = argv[1] if len(argv) > 1 else datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M")
    commit = json.loads(gh("repos/%s/commits/main" % REPO))["sha"]
    rows = []
    for item in sorted(json.loads(gh("repos/%s/contents/.github/workflows?ref=%s" % (REPO, commit))), key=lambda i: i["name"]):
        if item["type"] == "file":
            body = gh("repos/%s/contents/%s?ref=%s" % (REPO, item["path"], commit), raw=True)
            rows.append({"workflow": item["name"], "sha256": hashlib.sha256(body).hexdigest()})
    out = os.path.join(ROOT, "transcripts", "evidence", "runner-%s.json" % stamp)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w") as f:
        json.dump(rows, f, indent=1, sort_keys=True)
        f.write("\n")
    print(out, commit)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
```

2. **A new file, `tests/test_evidence_runner.py`,** exactly these 62 lines:

```
"""tools/evidence/runner.py: the runner's workflows by hash, read through a stub `gh` first on PATH. No network."""
import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
C = "c" * 40
GH = """#!%s
import json, os, sys
with open(os.environ["STUB_FILES"]) as f:
    files = json.load(f)
path = sys.argv[-1]
if path == "repos/renavondata/opencode-runner/commits/main":
    print(json.dumps({"sha": "%s"}))
elif path == "repos/renavondata/opencode-runner/contents/.github/workflows?ref=%s":
    print(json.dumps([{"name": n, "path": ".github/workflows/" + n, "type": "file"} for n in files] + [{"name": "d", "path": "x", "type": "dir"}]))
elif sys.argv[2:4] == ["-H", "Accept: application/vnd.github.raw"] and path.endswith("?ref=%s") and files[path.split("?")[0].rsplit("/", 1)[1]] is not None:
    sys.stdout.write(files[path.split("?")[0].rsplit("/", 1)[1]])
else:
    sys.exit("unexpected: %%r" %% sys.argv)
""" % (sys.executable, C, C, C)


class RunnerEvidence(unittest.TestCase):
    def run_tool(self, files):
        tmp = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, tmp)
        tree, stub = os.path.join(tmp, "tree"), os.path.join(tmp, "bin")
        os.makedirs(os.path.join(tree, "tools", "evidence"))
        os.makedirs(stub)
        shutil.copy(os.path.join(ROOT, "tools", "evidence", "runner.py"), os.path.join(tree, "tools", "evidence"))
        with open(os.path.join(stub, "gh"), "w") as f:
            f.write(GH)
        os.chmod(os.path.join(stub, "gh"), 0o755)
        with open(os.path.join(tmp, "files.json"), "w") as f:
            json.dump(files, f)
        env = dict(os.environ, PATH=stub + os.pathsep + os.environ["PATH"], STUB_FILES=os.path.join(tmp, "files.json"))
        r = subprocess.run([sys.executable, os.path.join(tree, "tools", "evidence", "runner.py"), "S1"], env=env, capture_output=True, text=True)
        out = os.path.join(tree, "transcripts", "evidence", "runner-S1.json")
        if not os.path.exists(out):
            return r, None
        with open(out) as f:
            return r, json.load(f)

    def test_each_workflow_by_hash(self):
        r, got = self.run_tool({"run.yml": "on: issues\n", "herald.yml": "on: push\n"})
        self.assertEqual((r.returncode, r.stdout.split()[-1]), (0, C), r.stderr)
        h = lambda t: hashlib.sha256(t.encode()).hexdigest()
        self.assertEqual(got, [{"workflow": "herald.yml", "sha256": h("on: push\n")}, {"workflow": "run.yml", "sha256": h("on: issues\n")}])

    def test_a_failed_read_writes_nothing(self):
        r, got = self.run_tool({"run.yml": "on: issues\n", "herald.yml": None})
        self.assertEqual((r.returncode != 0, got), (True, None))


if __name__ == "__main__":
    unittest.main()
```

3. **In `transcripts/sessions/evidence.md`, step 3 passes the session's stamp,** so that the file's name carries the same stamp as the session's others. Line 13's opening words `` 3. **The runner.** `python3 tools/evidence/runner.py`, which `` become `` 3. **The runner.** `python3 tools/evidence/runner.py {STAMP}`, which ``. Nothing else in that file changes.

4. **Nothing else.**

**Paths.**
- **May change:** `tools/evidence/runner.py` (new), `tests/test_evidence_runner.py` (new), `transcripts/sessions/evidence.md` (point 3 only).
- **May not change:** any other file.

**Size.** Counted as the judge counts them (item 10), this adds 103 lines: 41 and 62. `main` has 8,698 of 9,100 counted lines, and his grant at seq 7615 keeps 82. After FIX-20261207-proposal-check (9 lines) and this, 208 of the 311 that L1a's text counts on are free. At L1a's estimate of 160, 48 remain. At L1a's bound of 250, the two would take 42 of the 82 that seq 7615 keeps, and still stand below the cap.

**Acceptance.** The code is given line for line so that its readers have read it before it is built. The identifiers below test the bytes.
- **(i) Before any change,** `git ls-tree origin/main tools/evidence/` prints nothing, and `git rev-parse origin/main:transcripts/sessions/evidence.md` prints `110be45bff8183ba5d44369cad45127f7fac6b80`. If either differs, stop and report: this text was written against other bytes.
- **(ii) At your head,** `git rev-parse HEAD:tools/evidence/runner.py` prints `d3e1c2ca0d40a0d9d05a6ec10594f2f2c618eb10`, `git rev-parse HEAD:tests/test_evidence_runner.py` prints `6651b69281484d09fb2ea826fd000cad2a505d59`, and `git rev-parse HEAD:transcripts/sessions/evidence.md` prints `cdedf90a9bdf736f701e1f667ebbb942fa13f777`. A change that does not give these three is not this change: do not propose it.
- **(iii) The unit tests** pass, with two tests more than on `origin/main`: `test_each_workflow_by_hash` and `test_a_failed_read_writes_nothing`.
- **(iv) The pins** end with the same line as on `origin/main`.
- **(v) Run the tool once,** from the worktree's top, as `python3 tools/evidence/runner.py TRIAL`. Report what it printed, and the file's count of rows, or its error verbatim. Then delete that file: it is not committed. A failure here is reported and does not hold the proposal back, since the session's `gh` login may not read the runner.

**Counsel's trial.** Counsel made this change on a copy of `main` at `bb53c2fe`, under Python 3.13. The two new tests pass, with no `ResourceWarning`. Each of five mutants of the tool fails them: a directory listed as a workflow; rows not sorted by name; a failed read ignored; the path written for the name; a key added to each row. An earlier draft of the tool passed the whole suite (319 tests). Run against GitHub as `gfrmin`, the tool wrote six rows, one per workflow, at the runner's `e0fef14f`, and its row for `herald.yml` gave `ca6f8e73…`, the SHA-256 of `git show e0fef14f:.github/workflows/herald.yml`. Counsel did not run the pins.
