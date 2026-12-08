# FIX-20261208-evidence-runner: the tool that shows a piece's shell installed

Counsel's text, 8 December 2026, for the sovereign's read (CHARTER A2.10). The builder makes it under `transcripts/sessions/fix.md`, on branch `FIX-20261208-evidence-runner`, and proposes it. It adds one tool and its test, and one argument in one session template. It was written against jack's `main` at `bb53c2fe`, and its citations of the private runner, `renavondata/opencode-runner`, are at `e0fef14f`.

**Why.**
- **No piece of L1 is in without it.** The re-cut's fourth condition (`transcripts/RECUT-C2-20261206.md` line 36) is evidence on `main` giving the installed workflow's SHA-256, equal to the shell's, "by the tool `transcripts/sessions/evidence.md` step 3 names, unbuilt". That tool is `tools/evidence/runner.py`. No file under `tools/evidence/` is on `main` today (`git ls-tree origin/main tools/evidence/` prints nothing).
- **L1a's text says this text orders it** (`transcripts/L1A-20261208-herald.md`, "Install, and when it is in").
- **It is not a piece.** It moves no hand, so the piece templates do not apply. Like the FIX before it, it is built under `fix.md`, and his grant of this text is the gate the courier checks.

**What it does, and does not.**
- It reads the runner's `.github/workflows/` at the runner's `main`, by read-only `gh api`, as the session's `gh` login. It writes one file, `transcripts/evidence/runner-<stamp>.json`: the runner's commit, and one row per workflow with its SHA-256 over the bytes GitHub returns.
- Where jack's tree holds a shell of the same name under `tools/runner/workflows/`, the row also gives the shell's SHA-256, and `equal`, which is true when the two are the same. Before L1a lands no such shell exists, and no row has them.
- **It decides nothing.** Whether a piece is in is read from the file on `main` by whoever asks. No judge rule, pin or status line reads it.
- **What it cannot show.** It shows what GitHub serves as the runner's `main`, not what a job ran. A run of the workflow from another ref, or a change made and undone between two evidence files, is not seen. The re-cut's "at `main`'s bytes by hash" (line 50) is about the body a run fetches, and this tool does not touch it.
- **Steps 1, 2 and 4 of `evidence.md` stay unbuilt.** Their scripts are not on `main`. An `evidence` session filed now runs them, each refuses for want of its file, and the session proposes what was produced, as the template already says ("If a script refuses, report its output verbatim and propose what was produced"). For a piece's evidence counsel files it with the window `C2c-1`, the one window file on `main`, whose name only labels the files.

**The change.**
1. **A new file, `tools/evidence/runner.py`,** exactly these 50 lines:

```
"""The runner's workflows by hash (transcripts/sessions/evidence.md step 3; RECUT-C2-20261206 line 36).

Reads .github/workflows/ of renavondata/opencode-runner at its main, by read-only `gh api`, and writes
transcripts/evidence/runner-<stamp>.json: the commit read, and one {workflow, sha256} per file over the bytes
GitHub returns, with the SHA-256 of jack's shell for that job (tools/runner/workflows/<name>) where this tree
has one, and whether the two are equal. It decides nothing. Usage: runner.py [stamp]."""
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


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def main(argv):
    stamp = argv[1] if len(argv) > 1 else datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M")
    commit = json.loads(gh("repos/%s/commits/main" % REPO))["sha"]
    rows = []
    for item in sorted(json.loads(gh("repos/%s/contents/.github/workflows?ref=%s" % (REPO, commit))), key=lambda i: i["name"]):
        if item["type"] != "file":
            continue
        row = {"workflow": item["path"], "sha256": sha256(gh("repos/%s/contents/%s?ref=%s" % (REPO, item["path"], commit), raw=True))}
        shell = os.path.join(ROOT, "tools", "runner", "workflows", item["name"])
        if os.path.isfile(shell):
            row["shell_sha256"] = sha256(open(shell, "rb").read())
            row["equal"] = row["shell_sha256"] == row["sha256"]
        rows.append(row)
    out = os.path.join(ROOT, "transcripts", "evidence", "runner-%s.json" % stamp)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w") as f:
        json.dump({"repo": REPO, "commit": commit, "stamp": stamp, "workflows": rows}, f, indent=1, sort_keys=True)
        f.write("\n")
    print(out)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
```

2. **A new file, `tests/test_evidence_runner.py`,** exactly these 53 lines:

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
files, path = json.load(open(os.environ["STUB_FILES"])), sys.argv[-1]
if path == "repos/renavondata/opencode-runner/commits/main":
    print(json.dumps({"sha": "%s"}))
elif path == "repos/renavondata/opencode-runner/contents/.github/workflows?ref=%s":
    print(json.dumps([{"name": n, "path": ".github/workflows/" + n, "type": "file"} for n in files] + [{"name": "d", "path": "x", "type": "dir"}]))
elif sys.argv[2:4] == ["-H", "Accept: application/vnd.github.raw"] and path.endswith("?ref=%s"):
    sys.stdout.write(files[path.split("?")[0].rsplit("/", 1)[1]])
else:
    sys.exit("unexpected: %%r" %% sys.argv)
""" % (sys.executable, C, C, C)


class RunnerEvidence(unittest.TestCase):
    def test_each_workflow_by_hash_with_its_shell(self):
        files = {"run.yml": "on: issues\n", "herald.yml": "on: push\n", "diary.yml": "on: schedule\n"}
        shells = {"herald.yml": "on: push\n", "run.yml": "on: issue_comment\n"}
        with tempfile.TemporaryDirectory() as tmp:
            tree, stub = os.path.join(tmp, "tree"), os.path.join(tmp, "bin")
            for d in (os.path.join(tree, "tools", "evidence"), os.path.join(tree, "tools", "runner", "workflows"), stub):
                os.makedirs(d)
            shutil.copy(os.path.join(ROOT, "tools", "evidence", "runner.py"), os.path.join(tree, "tools", "evidence"))
            for name, text in shells.items():
                open(os.path.join(tree, "tools", "runner", "workflows", name), "w").write(text)
            open(os.path.join(stub, "gh"), "w").write(GH)
            os.chmod(os.path.join(stub, "gh"), 0o755)
            json.dump(files, open(os.path.join(tmp, "files.json"), "w"))
            env = dict(os.environ, PATH=stub + os.pathsep + os.environ["PATH"], STUB_FILES=os.path.join(tmp, "files.json"))
            r = subprocess.run([sys.executable, os.path.join(tree, "tools", "evidence", "runner.py"), "S1"], env=env, capture_output=True, text=True)
            self.assertEqual(r.returncode, 0, r.stderr)
            got = json.load(open(os.path.join(tree, "transcripts", "evidence", "runner-S1.json")))
        h = lambda t: hashlib.sha256(t.encode()).hexdigest()
        self.assertEqual(got, {"repo": "renavondata/opencode-runner", "commit": C, "stamp": "S1", "workflows": [
            {"workflow": ".github/workflows/diary.yml", "sha256": h("on: schedule\n")},
            {"workflow": ".github/workflows/herald.yml", "sha256": h("on: push\n"), "shell_sha256": h("on: push\n"), "equal": True},
            {"workflow": ".github/workflows/run.yml", "sha256": h("on: issues\n"), "shell_sha256": h("on: issue_comment\n"), "equal": False}]})


if __name__ == "__main__":
    unittest.main()
```

3. **In `transcripts/sessions/evidence.md`, step 3 passes the session's stamp,** so that the file's name carries the same stamp as the session's others. Line 13's opening words `` 3. **The runner.** `python3 tools/evidence/runner.py`, which `` become `` 3. **The runner.** `python3 tools/evidence/runner.py {STAMP}`, which ``. Nothing else in that file changes.

4. **Nothing else.**

**Paths.**
- **May change:** `tools/evidence/runner.py` (new), `tests/test_evidence_runner.py` (new), `transcripts/sessions/evidence.md` (point 3 only).
- **May not change:** any other file.

**Size.** Counted as the judge counts them (item 10), this adds 103 lines: 50 and 53. `main` has 8,698 of 9,100 counted lines, and his grant at seq 7615 keeps 82. After FIX-20261207-proposal-check (9 lines) and this, 208 are free, before L1a's estimate of about 160.

**Acceptance.** The code is given line for line so that its readers have read it before it is built. The identifiers below test the bytes.
- **(i) Before any change,** `git ls-tree origin/main tools/evidence/` prints nothing, and `git rev-parse origin/main:transcripts/sessions/evidence.md` prints `110be45bff8183ba5d44369cad45127f7fac6b80`. If either differs, stop and report: this text was written against other bytes.
- **(ii) At your head,** `git rev-parse HEAD:tools/evidence/runner.py` prints `b74606dce9c6414ec295b63ffa0c3325a59bbe65`, `git rev-parse HEAD:tests/test_evidence_runner.py` prints `8771d1ced0b1eef3ff7d2d394c62275b0f4612e5`, and `git rev-parse HEAD:transcripts/sessions/evidence.md` prints `cdedf90a9bdf736f701e1f667ebbb942fa13f777`. A change that does not give these three is not this change: do not propose it.
- **(iii) The unit tests** pass, with one test more than on `origin/main`: `test_each_workflow_by_hash_with_its_shell`.
- **(iv) The pins** end with the same line as on `origin/main`.
- **(v) Run the tool once,** from the worktree's top, as `python3 tools/evidence/runner.py TRIAL`. Report whether it wrote `transcripts/evidence/runner-TRIAL.json`, and the file's `commit` and its count of rows, or its error verbatim. Then delete that file: it is not committed. A failure here is reported and does not hold the proposal back, since the session's `gh` login may not read the runner.

**Counsel's trial.** Counsel made this change on a copy of `main` at `bb53c2fe`, under Python 3.13. The new test passes. Each of three mutants of the tool fails it: `equal` always true; a directory listed as a workflow; rows not sorted by name. Run against GitHub as `gfrmin`, the tool wrote six rows, one per workflow, at the runner's `e0fef14f`, and its row for `herald.yml` gave `ca6f8e73…`, the SHA-256 of `git show e0fef14f:.github/workflows/herald.yml`. Counsel did not run the pins.
