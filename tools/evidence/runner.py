"""The runner's workflows by hash (transcripts/sessions/evidence.md step 3; RECUT-C2-20261206 line 36).

Reads .github/workflows/ of renavondata/opencode-runner at its main, by read-only `gh api`, and writes
transcripts/evidence/runner-<stamp>.json as transcripts/windows/C2c-1.json's `evidence.runner` describes it: a JSON
list of {workflow: name, sha256: hex64}, one per file, over the bytes GitHub returns. Beside it, runner-<stamp>.commit
holds the runner's commit it read. It decides nothing; if any read fails it writes nothing and exits non-zero with
gh's error. Usage: runner.py [stamp]."""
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
    r = subprocess.run(["gh", "api", *accept, path], capture_output=True)
    if r.returncode:
        sys.exit("gh api %s failed: %s" % (path, r.stderr.decode(errors="replace").strip()))
    return r.stdout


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
    with open(out[:-len(".json")] + ".commit", "w") as f:
        f.write(commit + "\n")
    print(out, commit)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
