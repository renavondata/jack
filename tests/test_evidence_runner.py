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
        out = os.path.join(tree, "transcripts", "evidence")
        if not os.path.exists(out):
            return r, None
        with open(os.path.join(out, "runner-S1.json")) as f, open(os.path.join(out, "runner-S1.commit")) as g:
            return r, (json.load(f), g.read(), sorted(os.listdir(out)))

    def test_each_workflow_by_hash(self):
        r, got = self.run_tool({"run.yml": "on: issues\n", "herald.yml": "on: push\n"})
        self.assertEqual((r.returncode, r.stdout.split()[-1]), (0, C), r.stderr)
        h = lambda t: hashlib.sha256(t.encode()).hexdigest()
        rows = [{"workflow": "herald.yml", "sha256": h("on: push\n")}, {"workflow": "run.yml", "sha256": h("on: issues\n")}]
        self.assertEqual(got, (rows, C + "\n", ["runner-S1.commit", "runner-S1.json"]))

    def test_a_failed_read_writes_nothing(self):
        r, got = self.run_tool({"run.yml": "on: issues\n", "herald.yml": None})
        self.assertEqual((r.returncode != 0, got, "unexpected" in r.stderr), (True, None, True))


if __name__ == "__main__":
    unittest.main()
