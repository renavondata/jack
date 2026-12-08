"""tools/jack: each verb's admitted case, one refusal per precondition RUNBOOK.md names, and the always-refused list.

Fixture repositories come from harness/gitfix.py with a local bare `origin`; `gh` and `ssh-keygen` are stub scripts
first on PATH that record their arguments (ssh-keygen then signs for real with throwaway keys). No network."""
import glob
import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest

from harness import build, gitfix, keys
from judge.judge import digest as commit_digest, judge
from kernel import log
from tests.promotion_fixture import install, pad, prepare

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KERNEL2_CHECK = ("#!/bin/sh\nexec %s -E -s -c \"import sys; sys.path.insert(0, '%s'); from kernel.check import main; "
                 "sys.exit(main(sys.argv))\" \"$@\"\n" % (sys.executable, ROOT))
GH = """#!%s
import json, os, subprocess, sys
sys.path.insert(0, %r)
with open(os.environ["STUB_LOG"], "a") as f:
    f.write(json.dumps(["gh"] + sys.argv[1:]) + "\\n")
calls = [json.loads(c) for c in open(os.environ["STUB_LOG"]) if c.startswith('["gh"')]
gh, args = json.load(open(os.environ["STUB_GH"])), sys.argv[1:]
origin, pr = os.environ["STUB_ORIGIN"], gh["pr"]
def git(*a): return subprocess.run(["git", "--git-dir", origin, *a], capture_output=True, text=True, check=True).stdout.strip()
if gh["move"] and len(calls) == gh["move"][0]:  # another actor replaces the PR's head before this call is answered
    git("update-ref", "refs/heads/" + pr["headRefName"], gh["move"][1])
def checks():  # what GitHub reports on the live head: the registered names; the judge's is the real judge's verdict
    from judge.judge import judge
    head = git("rev-parse", "refs/heads/" + pr["headRefName"])
    names = gh["registered"][min(sum("--watch" in c for c in calls), len(gh["registered"]) - 1)]
    ok = "judge" not in names or judge(origin, "main", head)["ok"]  # a name "tests:FAILURE" is reported with that conclusion
    return head, dict(n.split(":") if ":" in n else (n, "SUCCESS" if n != "judge" or ok else "FAILURE") for n in names)
for prefix, rc, out in gh["rules"]:
    if args[:len(prefix)] == prefix and out is not None:
        sys.stdout.write(out)
        sys.exit(rc)
    if args[:len(prefix)] == prefix and args[1] == "view":  # None: GitHub answers, from the bare origin
        head, done = checks()
        sys.exit(print(json.dumps(dict({"headRefOid": head, "statusCheckRollup": [{"name": n, "status": "COMPLETED", "conclusion": v}
                                                                               for n, v in done.items()]}, **pr))))
    if args[:len(prefix)] == prefix and args[1] == "checks":  # --watch ends when the reported checks end, without the rest
        head, done = checks()
        done or sys.exit(sys.stderr.write(f"no checks reported on the '{pr['headRefName']}' branch\\n") and 1)
        sys.exit(print(json.dumps(done)) or "FAILURE" in done.values())
    if args[:len(prefix)] == prefix and args[1] == "merge":  # branch protection, --match-head-commit, then a merge commit
        head, done = checks()
        if "--match-head-commit" in args and args[args.index("--match-head-commit") + 1] != head:
            sys.exit(sys.stderr.write("Head branch was modified\\n") and 1)
        if done != {"judge": "SUCCESS", "tests": "SUCCESS"}:
            sys.exit(sys.stderr.write("the base branch policy prohibits the merge: required checks\\n") and 1)
        tree, main = git("merge-tree", "--write-tree", "main", head), git("rev-parse", "main")
        git("update-ref", "refs/heads/main", git("commit-tree", tree, "-p", main, "-p", head, "-m", "Merge pull request #7"), main)
        sys.exit(0)
""" % (sys.executable, ROOT)
SSH_KEYGEN = """#!%s
import json, os, sys
with open(os.environ["STUB_LOG"], "a") as f:
    f.write(json.dumps(["ssh-keygen"] + sys.argv[1:]) + "\\n")
os.execv(%r, [%r] + sys.argv[1:])
""" % (sys.executable, shutil.which("ssh-keygen"), shutil.which("ssh-keygen"))
BOTH = ("judge", "tests")  # the two workflows' checks, registered on the pushed head
SILENT = SSH_KEYGEN.split("os.execv")[0]  # records its arguments, exits 0 and writes no signature
TRAILER = "Proposer: builder builder-1"  # filled: a party of SPEC §10.7 and a key_id
LOAD = ("import importlib.machinery as m, importlib.util as u, sys; s = u.spec_from_loader('jack', m.SourceFileLoader('jack', sys.argv[1])); "
        "jack = u.module_from_spec(s); s.loader.exec_module(jack); ")
RUN = LOAD + "jack.SEEDS = 12; sys.exit(jack.main(sys.argv[2:]))"  # the seed count, patched in-process (RUNBOOK: no environment)


def read(path):
    with open(path, "rb") as f:
        return f.read()


def write(path, text, mode=0o644):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.write(text)
    os.chmod(path, mode)


def template(tmp):
    """A bare origin whose main holds kernel/, judge/, kernel2/ (a wrapper of the kernel), the tools, a trivial check
    and a genesis declaring guy (all powers), builder-1 {proposal, spec_conflict}, odd-1, whose principal has a <, nl-1,
    whose principal has a blank line, and sp-1, whose principal is a party, a space and more."""
    w = build.World(tmp)
    w.herald = keys.make_key(tmp, "herald")
    w.odd, w.nobody, w.nl, w.sp = keys.make_key(tmp, "odd"), keys.make_key(tmp, "nobody"), keys.make_key(tmp, "nl"), keys.make_key(tmp, "sp")
    w.decls = [build.decl("guy-master", "guy", w.guy, build.ALL), build.decl("reviewer-1", "reviewer", w.parties["reviewer"], ["resolution"]),
               build.decl("herald-2", "herald", w.herald, ["merge"]),
               build.decl("builder-1", "builder", w.ann, ["proposal", "spec_conflict", "forecast", "resolution"]),
               build.decl("odd-1", "x<y", w.odd, ["decision"]), build.decl("nl-1", "builder\n\nother", w.nl, ["decision"]),
               build.decl("sp-1", "builder other", w.sp, ["decision"])]
    repo = gitfix.make_repo(w, with_log=False, tmpdir=tmp).repo
    gitfix.git(repo, "checkout", "-q", "main")
    gitfix.git(repo, "branch", "-D", "pr")
    for rel in ("tools/jack", "tools/entry.py", "tools/digest.py", "tools/count_kernel.py", "sim/__init__.py", "sim/gen.py", "sim/seeds.txt",
                "tests/vectors/weak_keys.json"):
        os.makedirs(os.path.dirname(os.path.join(repo, rel)), exist_ok=True)
        shutil.copy2(os.path.join(ROOT, rel), os.path.join(repo, rel))
    shutil.copytree(os.path.join(ROOT, "harness"), os.path.join(repo, "harness"), ignore=shutil.ignore_patterns("__pycache__"))
    write(os.path.join(repo, "tests/__init__.py"), "")
    write(os.path.join(repo, "tests/test_ok.py"), "import unittest\n\n\nclass Ok(unittest.TestCase):\n    def test_ok(self):\n        pass\n")
    write(os.path.join(repo, "pins/run.py"), "import os, sys\nsys.exit(os.path.exists(os.path.join(os.path.dirname(__file__), 'FAIL')))\n")
    write(os.path.join(repo, "kernel2/build.sh"), "#!/bin/sh\ntrue\n", 0o755)
    write(os.path.join(repo, "kernel2/check"), KERNEL2_CHECK.replace(ROOT, repo), 0o755)
    write(os.path.join(repo, ".gitignore"), "__pycache__/\n*.pyc\nkernel2/.cache/\n")
    prepare(repo, w)
    gitfix.commit_all(repo, "the tree")
    lg = w.log(charter=gitfix.CHARTER_SHA256, checker=commit_digest(repo, "HEAD"))
    install(repo, lg, w)
    write(os.path.join(repo, "README.md"), "readme, revised\n")
    gitfix.commit_all(repo, "a commit after genesis, so that origin/main~1 has a log")
    subprocess.run(["git", "clone", "-q", "--bare", repo, os.path.join(tmp, "origin.git")], check=True)
    return w, os.path.join(tmp, "origin.git")


class Jack(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.shared = tempfile.TemporaryDirectory(prefix="jack ")
        cls.w, cls.origin_template = template(cls.shared.name)

    @classmethod
    def tearDownClass(cls):
        cls.shared.cleanup()

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix="jack-test ")
        t = self.tmp.name
        self.origin, self.repo, self.log_file, stubs = (os.path.join(t, n) for n in ("origin.git", "repo", "calls", "stubs"))
        shutil.copytree(self.origin_template, self.origin)
        write(os.path.join(stubs, "gh"), GH, 0o755)
        write(os.path.join(stubs, "ssh-keygen"), SSH_KEYGEN, 0o755)
        write(os.path.join(t, "gitconfig"), "[user]\n\tname = t\n\temail = t@t\n")
        self.env = dict(os.environ, PATH=stubs + os.pathsep + os.environ["PATH"], STUB_LOG=self.log_file,
                        STUB_GH=os.path.join(t, "gh.json"), STUB_ORIGIN=self.origin, GIT_CONFIG_GLOBAL=os.path.join(t, "gitconfig"), GIT_CONFIG_NOSYSTEM="1")
        self.gh()
        subprocess.run(["git", "clone", "-q", self.origin, self.repo], check=True, env=self.env)

    def tearDown(self):
        self.tmp.cleanup()

    def gh(self, *first, pr=None, registered=(BOTH,), move=None):
        """Stub responses: `first` (prefix, rc, stdout) win over the defaults; stdout None is GitHub's answer from the origin.
        registered[i]: the checks reported at the (i+1)th `pr checks --watch` and after, the last repeating, a name "n:C" with
        conclusion C; the first watches are of the proposal's head (the precondition), the next of the entry's; move (k, sha):
        the PR's branch is set to sha before the kth gh call is answered."""
        pr = dict({"state": "OPEN", "baseRefName": "main", "mergeable": "MERGEABLE", "headRefName": "work"}, **(pr or {}))
        rules = [*first, (["pr", "view"], 0, None), (["pr", "list"], 0, ""), (["pr", "create"], 0, "https://x/pull/7\n"),
                 (["pr", "checks", "7", "--watch"], 0, None), (["pr", "checks"], 0, ""), (["pr", "merge"], 0, None)]
        write(self.env["STUB_GH"], json.dumps({"rules": [list(r) for r in rules], "pr": pr, "registered": [[]] + list(map(list, registered)),
                                               "move": move}))

    def jack(self, *args, key=None, cwd=None, patch=""):
        open(self.log_file, "w").close()
        key = (key or self.w.guy).path
        return subprocess.run([sys.executable, "-c", RUN.replace("sys.exit(jack", patch + "sys.exit(jack"), os.path.join(cwd or self.repo, "tools", "jack"), "--key", key, *args],
                              cwd=cwd or self.repo, env=self.env, capture_output=True, text=True)

    def calls(self, *prefix):
        with open(self.log_file) as f:
            return [c for c in map(json.loads, f) if c[:len(prefix)] == list(prefix)]

    def git(self, *args, cwd=None):
        return subprocess.run(["git", *args], cwd=cwd or self.repo, env=self.env, capture_output=True, text=True, check=True).stdout.strip()

    def commit(self, rel, text, msg="work", trailer=True, cwd=None):
        write(os.path.join(cwd or self.repo, rel), text)
        self.git("add", "-A", cwd=cwd)
        self.git("commit", "-q", "-m", msg, *(["-m", TRAILER] if trailer else []), cwd=cwd)
        return self.git("rev-parse", "HEAD", cwd=cwd)

    def entries(self, rev="HEAD"):
        return [json.loads(l) for l in self.git("show", f"{rev}:log.jsonl").splitlines()]

    def remote(self, ref="main"):
        return subprocess.run(["git", "--git-dir", self.origin, "rev-parse", ref], capture_output=True, text=True).stdout.strip()

    def admitted(self, r):
        self.assertEqual(r.returncode, 0, r.stderr + r.stdout)

    def refused(self, r, words, signed=False):
        """Refused with exit 1 and its reason; nothing pushed to main; signed only when the kernel was asked."""
        self.assertEqual((r.returncode, r.stdout.count("refused")), (1, 0), r.stderr)
        self.assertIn(words, r.stderr)
        keys = {k.path for k in (self.w.guy, self.w.ann, self.w.odd, self.w.nobody, self.w.nl, self.w.sp)}
        self.assertEqual(any(c[4] in keys for c in self.calls("ssh-keygen", "-Y", "sign", "-f")), signed)  # the simulator signs too

    def branch(self, name="work", **kw):
        self.git("checkout", "-q", "-b", name)
        return self.commit(**dict(dict(rel="README.md", text="work\n"), **kw))

    # The common rules and the always-refused list.

    def test_always_refused_arguments_admin_and_force(self):
        for args in (["decision", "veto", "x", "--admin"], ["proposal", "--title", "--force"], ["decision", "fix", "x--force-with-lease"]):
            with self.subTest(args):
                self.refused(self.jack(*args), "--admin and --force are refused")
                self.assertEqual(self.calls(), [])

    def test_no_environment_variable_changes_the_seed_count(self):  # review finding 1
        r = subprocess.run([sys.executable, "-c", LOAD + "print(jack.SEEDS)", os.path.join(self.repo, "tools", "jack")],
                           env=dict(self.env, JACK_SEEDS="0"), capture_output=True, text=True)
        self.assertEqual(r.stdout.strip(), "100000", r.stderr)

    def test_trailer_with_less_than_is_refused_before_signing(self):
        self.refused(self.jack("decision", "veto", "x", key=self.w.odd), "is not a filled trailer")

    def test_a_trailer_is_filled_only_with_a_party_and_a_key_id(self):  # review finding 5
        self.refused(self.jack("decision", "veto", "x", key=self.w.nl), "is not a filled trailer")
        for principal in ("builder\n\nother", "Re Viewer", "x<y", ""):
            with self.subTest(principal):
                self.refused(self.jack("key", "r-1", "--principal", principal, "--powers", "proposal", "--pubkey", self.w.nobody.path + ".pub"),
                             f"principal {principal!r} is not [a-z0-9_-]+")

    def test_undeclared_key_is_refused_before_signing(self):
        self.refused(self.jack("decision", "veto", "x", key=self.w.nobody), "not a key the log declares")

    def test_dirty_tree_detached_head_and_wrong_branch(self):
        write(os.path.join(self.repo, "stray.txt"), "x")
        self.refused(self.jack("decision", "veto", "x"), "the tree is not clean")
        os.remove(os.path.join(self.repo, "stray.txt"))
        self.git("checkout", "-q", "--detach")
        self.refused(self.jack("decision", "veto", "x"), "detached HEAD")
        self.refused(self.jack("proposal", key=self.w.ann), "detached HEAD")
        self.git("checkout", "-q", "main")
        self.refused(self.jack("proposal", key=self.w.ann), "wrong branch main")
        self.refused(self.jack("spec_conflict", "--section", "5", "--text", "t", key=self.w.ann), "wrong branch main")
        self.branch()
        for args in (["decision", "veto", "x"], ["merge", "7"], ["push", "main", "--review", "none"], ["amend", "A3", "f"],
                     ["key", "k", "--principal", "p", "--powers", "", "--pubkey", self.w.nobody.path + ".pub"]):
            self.refused(self.jack(*args), "wrong branch work")

    def test_main_verbs_require_main_equal_to_origin_main(self):
        self.commit("README.md", "ahead\n")
        self.refused(self.jack("decision", "veto", "x"), "not up to date")
        self.git("reset", "-q", "--hard", "origin/main")
        other = os.path.join(self.tmp.name, "other")
        self.git("clone", "-q", self.origin, other)
        self.commit("README.md", "moved\n", cwd=other)
        self.git("push", "-q", "origin", "main", cwd=other)
        self.refused(self.jack("decision", "veto", "x"), "not up to date")  # the verb fetched first

    def test_kernel_refusal_appends_nothing_and_resets(self):
        before = self.git("rev-parse", "HEAD")
        r = self.jack("decision", "veto", "x", key=self.w.ann)  # builder-1 holds no `decision`: no_power
        self.refused(r, "the kernel refuses the decision entry", signed=True)
        self.assertIn("no_power", r.stderr)
        self.assertEqual((self.git("rev-parse", "HEAD"), self.git("status", "--porcelain"), self.remote()), (before, "", before))

    def test_failed_selfcheck_undoes_with_reset_hard_origin_main_and_pushes_nothing(self):
        moved = self.commit("SPEC.md", "unrecorded change to the trusted base\n")
        self.git("push", "-q", "origin", "main")
        r = self.jack("decision", "veto", "x")
        self.refused(r, "judge/selfcheck.py fails after the commit", signed=True)
        self.assertIn("git reset --hard origin/main", r.stderr)
        self.assertEqual((self.git("rev-parse", "HEAD"), self.remote(), self.git("status", "--porcelain")), (moved, moved, ""))
        self.assertEqual(self.calls("gh"), [])

    # jack decision

    def test_decision_admitted_with_the_main_verb_ending(self):
        r = self.jack("decision", "grant", "judge image sha256:ab")
        self.admitted(r)
        head = self.git("rev-parse", "HEAD")
        self.assertEqual(self.remote(), head)
        e = self.entries()[-1]
        self.assertEqual((e["type"], e["proposer"], e["body"]), ("decision", "guy", {"kind": "grant", "subject": "judge image sha256:ab"}))
        self.assertTrue(log.instant(e["ts"]) and e["ts"] > build.TS)  # the clock, UTC
        self.assertEqual(self.git("log", "-1", "--format=%B"), "decision: grant judge image sha256:ab\n\nProposer: guy guy-master")
        sign = self.calls("ssh-keygen")[0]
        self.assertEqual(sign[:7], ["ssh-keygen", "-Y", "sign", "-f", self.w.guy.path, "-n", "core-entry"])
        self.assertEqual(self.calls("gh"), [])  # gh run watch is cut: printed as a command
        self.assertIn(f"gh run watch --exit-status $(gh run list --branch main --commit {head} --json databaseId", r.stdout)

    def test_decision_refusals(self):
        self.refused(self.jack("decision", "wish", "x"), "KIND must be one of")
        self.refused(self.jack("decision", "veto", ""), "SUBJECT must be a non-empty string")

    def test_decision_promote_names_committed_table(self):
        csv, path = "repo,time_hkt,class,kind,ref,note\n", "transcripts/evidence/acts-c2a2.csv"
        scope = {"counted": ["tests/"], "cap": 6900, "layer": "C1b", "paths": ["tests/", "tools/", "transcripts/"], "parties": {}}
        for rel in ("judge/status.py", "judge/value.py", "tools/enforcement.json"):
            shutil.copy2(os.path.join(ROOT, rel), os.path.join(self.repo, rel))
        for rel, txt in (("judge/scope.json", json.dumps(scope)), ("SPEC.md", f"at C1 it is:\n```\n{json.dumps(scope)}\n```\n"),
                         ("tests/test_clerk.py", "# attack\n"), ("transcripts/acts.csv", csv),
                         ("transcripts/evidence/sub/acts.csv", csv), ("transcripts/evidence/acts.txt", csv)):
            write(os.path.join(self.repo, rel), txt)
        self.commit("README.md", "setup\n")
        chk, lg = commit_digest(self.repo, "HEAD"), build.Log()
        lg.add("genesis", "guy", build.genesis_body([build.decl("guy-master", "guy", self.w.guy, build.ALL)],
               charter=gitfix.CHARTER_SHA256, checker=chk), self.w.guy, ts="2026-10-31T11:00:00Z")
        for k_id, who, k in (("counsel-1", "counsel", self.w.parties["counsel"]), ("herald-2", "herald", self.w.herald)):
            lg.add("key", "guy", build.decl(k_id, who, k, build.ALL), self.w.guy, ts="2026-10-31T11:00:00Z")
        pad(lg, self.w, ts="2026-10-31T11:00:00Z")
        lg.add("forecast", "counsel", {"claim": "l0", "p": 500, "resolves_by": "2026-11-03T00:00:00Z", "args": {"id": "L0"}},
               self.w.parties["counsel"], ts="2026-10-31T11:01:00Z")
        op = json.loads(lg.add("decision", "guy", {"kind": "promote", "subject": "C1a"}, self.w.guy, ts="2026-10-31T11:02:00Z"))["seq"]
        install(self.repo, lg, self.w, ts="2026-10-31T11:02:00Z")
        for _ in range(9):
            f = json.loads(lg.add("forecast", "counsel", {"claim": "c", "p": 500, "resolves_by": "2026-11-03T00:00:00Z",
                                  "type": "world.fixture"}, self.w.parties["counsel"], ts="2026-10-31T12:00:00Z"))["seq"]
            lg.add("resolution", "herald", {"forecast": f, "outcome": 1, "evidence": "run"}, self.w.herald, ts="2026-10-31T12:00:00Z")
            lg.add("merge", "herald", {"proposal": op, "commit": "a" * 40, "checker": chk}, self.w.herald, ts="2026-10-31T12:00:00Z")
        write(os.path.join(self.repo, "log.jsonl"), lg.text())
        h_commit = self.commit(path, csv)
        self.git("push", "-qf", "origin", "main")
        green = {"path": ".github/workflows/tests.yml", "event": "push", "head_branch": "main", "head_sha": h_commit,
                 "conclusion": "success", "updated_at": "2026-10-31T11:59:59Z"}
        self.gh((["api"], 0, json.dumps([{"workflow_runs": [green]}]) + "\n"))
        now_patch, before_len = "jack.entry.now = lambda: '2026-10-31T12:30:00Z'; ", len(self.entries())
        for bad in ("transcripts/acts.csv", "./" + path, "transcripts/evidence/sub/acts.csv", "transcripts/evidence/acts.txt",
                    "transcripts/evidence/missing.csv", ""):
            self.refused(self.jack("decision", "promote", "C1b", "--acts", bad, patch=now_patch), "--acts")
            self.assertEqual((self.git("rev-parse", "HEAD"), self.remote(), len(self.entries())), (h_commit, h_commit, before_len))
        untracked = "transcripts/evidence/untracked.csv"
        write(os.path.join(self.repo, untracked), csv)
        self.refused(self.jack("decision", "promote", "C1b", "--acts", untracked, patch=now_patch), "not clean")
        write(os.path.join(self.repo, ".git/info/exclude"), untracked + "\n")
        self.refused(self.jack("decision", "promote", "C1b", "--acts", untracked, patch=now_patch), "blob in HEAD")
        os.remove(os.path.join(self.repo, untracked))
        self.assertEqual(len(self.entries()), before_len)
        write(os.path.join(self.repo, path), csv + "renavondata/jack,2026-10-31 20:10,repair,fix,1,x\n")
        self.refused(self.jack("decision", "promote", "C1b", "--acts", path, patch=now_patch), "not clean")
        self.git("update-index", "--assume-unchanged", path)
        self.refused(self.jack("decision", "promote", "C1b", "--acts", path, patch=now_patch), "blob in HEAD")
        self.git("update-index", "--no-assume-unchanged", path)
        self.git("checkout", "--", path)
        self.assertEqual((self.git("rev-parse", "HEAD"), self.remote(), len(self.entries())), (h_commit, h_commit, before_len))
        self.admitted(self.jack("decision", "promote", "C1b", "--acts", path, patch=now_patch))
        prom_sha, entries = self.git("rev-parse", "HEAD"), self.entries()
        self.assertEqual((self.git("rev-parse", "HEAD^"), self.remote(), len(entries)), (h_commit, prom_sha, before_len + 1))
        body = entries[-1]["body"]
        self.assertEqual((entries[-1]["type"], entries[-1]["proposer"], body["kind"], body["subject"]),
                         ("decision", "guy", "promote", "C1b"))
        self.assertEqual(body["acts"], {"path": path, "sha256": hashlib.sha256(csv.encode()).hexdigest(), "commit": h_commit})
        self.assertEqual(set(body["evidence"]), {"run", "runs", "acts"})
        expected = {"run": json.dumps(green).encode(), "runs": json.dumps([green]).encode(), "acts": csv.encode()}
        for name, ev in body["evidence"].items():
            self.assertEqual(set(ev), {"path", "sha256"})
            self.assertTrue(ev["path"].startswith("transcripts/evidence/"))
            self.assertEqual(read(os.path.join(self.repo, ev["path"])), expected[name])
            self.assertEqual(hashlib.sha256(expected[name]).hexdigest(), ev["sha256"])
            self.assertEqual(self.git("ls-tree", h_commit, "--", ev["path"]), "")
        changed = set(self.git("diff", "--name-only", h_commit, prom_sha).splitlines())
        self.assertEqual(changed, {"log.jsonl"} | {ev["path"] for ev in body["evidence"].values()})
        write(runs_file := os.path.join(self.tmp.name, "runs.json"), json.dumps([green]))
        st = subprocess.run([sys.executable, "judge/status.py", "--subject", "C1b", "--runs", runs_file, "--acts", path,
                             "--as-of", "2026-10-31T12:30:00Z"], cwd=self.repo, capture_output=True, text=True, check=True).stdout
        self.assertEqual([ln for ln in st.splitlines() if "sovereign REPAIR" in ln and "promote C1b" in ln], [])
        self.assertEqual(st.splitlines()[-1], "promote C1b: lawful")

    # jack key

    def test_key_admitted_and_revocation(self):
        self.admitted(self.jack("key", "reviewer-1", "--principal", "reviewer", "--powers", "proposal", "--pubkey", self.w.nobody.path + ".pub"))
        self.assertEqual(self.entries()[-1]["body"], build.decl("reviewer-1", "reviewer", self.w.nobody, ["proposal"]))
        self.assertEqual(self.git("log", "-1", "--format=%s"), "key: reviewer-1")
        self.admitted(self.jack("key", "reviewer-1", "--principal", "reviewer", "--powers", "", "--pubkey", self.w.nobody.path + ".pub"))
        self.assertEqual(self.entries()[-1]["body"]["powers"], [])
        self.assertEqual(self.remote(), self.git("rev-parse", "HEAD"))

    def test_key_refusals(self):
        three = os.path.join(self.tmp.name, "three.pub")
        write(three, self.w.nobody.pubkey + " comment\n")
        args = ["--principal", "reviewer", "--pubkey", self.w.nobody.path + ".pub"]
        self.refused(self.jack("key", "r-1", "--principal", "r", "--powers", "proposal", "--pubkey", three), "not a two-field ssh-ed25519")
        self.refused(self.jack("key", "r-1", "--powers", "proposal,wish", *args), "powers outside the ten: wish")
        self.admitted(self.jack("key", "r-1", "--powers", "forecast,resolution", *args))
        self.refused(self.jack("key", "guy-master", "--powers", "proposal", *args), "the signer's own key")

    # jack proposal and jack spec_conflict

    def test_proposal_admitted(self):
        work = self.branch(msg="the work")
        r = self.jack("proposal", key=self.w.ann)
        self.admitted(r)
        self.assertIn("PR #7", r.stdout)
        e = self.entries()[-1]
        self.assertEqual((e["type"], e["proposer"], e["body"]), ("proposal", "builder", {"title": "the work", "commit": work}))
        self.assertEqual(self.git("rev-parse", "HEAD^"), work)
        self.assertEqual(self.git("log", "-1", "--format=%B"), "proposal: the work\n\nProposer: builder builder-1")
        self.assertEqual(self.remote("work"), self.git("rev-parse", "HEAD"))
        self.assertEqual(self.remote(), self.git("rev-parse", "origin/main"))  # main untouched
        self.assertEqual(self.calls("gh", "pr", "create"), [["gh", "pr", "create", "--base", "main", "--head", "work", "--title", "the work",
                                                             "--body", "Proposer: builder builder-1"]])

    def test_proposal_with_an_open_pr_does_nothing_more(self):
        self.branch()
        self.gh((["pr", "list"], 0, "5\n"))
        r = self.jack("proposal", "--title", "T", key=self.w.ann)
        self.admitted(r)
        self.assertIn("PR #5", r.stdout)
        self.assertEqual((self.calls("gh", "pr", "create"), self.entries()[-1]["body"]["title"]), ([], "T"))

    def test_proposal_refusals(self):
        self.git("checkout", "-q", "-b", "work", "origin/main~1")  # a branch that does not contain origin/main
        self.commit("tests/notes.txt", "old base\n")
        r = self.jack("proposal", key=self.w.ann)
        self.refused(r, 'git merge origin/main -m "Merge main into work" -m "Proposer: builder builder-1"')
        self.git("merge", "-q", "origin/main", "-m", "Merge main into work", "-m", TRAILER)
        write(os.path.join(self.repo, "tests/notes.txt"), "uncommitted\n")
        self.refused(self.jack("proposal", key=self.w.ann), "the tree is not clean")

    def test_proposal_runs_no_check(self):  # FIX-20261207-proposal-check: GitHub's tests decide, and the merge verb waits for them
        self.env["CHECK_RECORDS"] = records = os.path.join(self.tmp.name, "records")
        os.mkdir(records)
        for path in ("tests/test_ok.py", "pins/run.py", "tools/count_kernel.py"):  # each records that it ran, and fails
            write(os.path.join(self.repo, path), "import os, sys, tempfile\ntempfile.mkstemp(dir=os.environ['CHECK_RECORDS'])\nsys.exit(1)\n")
        head = self.branch()
        self.admitted(self.jack("proposal", key=self.w.ann))
        e = self.entries()[-1]
        self.assertEqual((os.listdir(records), e["type"], e["body"]["commit"], self.remote("work")), ([], "proposal", head, self.git("rev-parse", "HEAD")))

    def test_check_names_the_first_failure_in_its_order(self):
        script = ("import json, os, sys, tempfile, time\n"
                  "start = time.monotonic()\n"
                  "time.sleep(1.1 if name != 'count' else 0)\n"
                  "tmp = os.environ['TMPDIR']\n"
                  "open(os.path.join(tempfile.mkdtemp(), 'leftover'), 'w').write('clean me')\n"
                  "with open(os.path.join(os.environ['CHECK_RECORDS'], name), 'w') as f:\n"
                  "    json.dump([start, time.monotonic(), tmp], f)\n"
                  "if name == 'pins' and failed: sys.stdout.write('a' * 2000); sys.stderr.write('b' * 10)\n"
                  "if failed: sys.exit(1)\n"
                  "import unittest\nclass Ok(unittest.TestCase):\n    def test_ok(self): pass\n")
        paths = ("tests/test_ok.py", "pins/run.py", "tools/count_kernel.py")
        self.branch(rel="SPEC.md", text="x\n")
        for case, failed in enumerate(((1, 1, 0), (0, 1, 1), (0, 0, 1))):
            with self.subTest(case=case):
                records = os.path.join(self.tmp.name, f"records-{case}")
                os.mkdir(records)
                self.env["CHECK_RECORDS"] = records
                for name, path, status in zip(("unit", "pins", "count"), paths, failed):
                    write(os.path.join(self.repo, path), f"name, failed = {name!r}, {status}\n" + script)
                self.git("add", "--", *paths)
                self.git("commit", "-q", "-m", "check stand-ins", "-m", TRAILER)
                self.git("checkout", "-q", "main")
                r = self.jack("push", "work", "--review", "none")
                self.git("checkout", "-q", "work")
                command = ("-m unittest discover -s tests -t .", "pins/run.py", "tools/count_kernel.py")[case]
                prefix = f"refused: the check fails: {command}\n"
                self.refused(r, prefix)
                self.assertTrue(r.stderr.startswith(prefix), r.stderr)
                if case == 1:
                    self.assertEqual(r.stderr, prefix + ("a" * 2000 + "b" * 10)[-1500:] + "\n")
                unit, pins, count = (json.loads(read(os.path.join(records, name))) for name in ("unit", "pins", "count"))
                self.assertLess(count[1], min(unit[0], pins[0]))
                self.assertLess(max(unit[0], pins[0]), min(unit[1], pins[1]))
                self.assertTrue(all(end - start >= 1 for start, end, _ in (unit, pins)))
                self.assertEqual({row[2] for row in (unit, pins, count)}, {unit[2]})
                self.assertNotEqual(unit[2], self.tmp.name)
                self.assertFalse(os.path.exists(unit[2]))

    def test_branch_verb_push_rejected_prints_the_finishing_commands_and_undoes_nothing(self):
        self.branch()
        self.git("push", "-q", "origin", "work")
        other = os.path.join(self.tmp.name, "other")
        self.git("clone", "-q", "-b", "work", self.origin, other)
        self.commit("README.md", "moved\n", cwd=other)
        self.git("push", "-q", "origin", "work", cwd=other)
        r = self.jack("proposal", key=self.w.ann)
        self.refused(r, "the commit stands; finish the act with:\n  git push -u origin work\n  gh pr create --base main", signed=True)
        self.assertEqual((self.entries()[-1]["type"], self.calls("gh")), ("proposal", []))

    def test_spec_conflict_admitted_and_refused_off_origin_main(self):
        self.branch()
        self.commit("pins/FAIL", "")  # spec_conflict runs no check: it is filed exactly when the tests cannot pass
        r = self.jack("spec_conflict", "--section", "RUNBOOK merge", "--text", "cannot", key=self.w.ann)
        self.admitted(r)
        self.assertIn("stopped: the specification cannot be implemented as written; see PR #7", r.stdout)
        self.assertEqual(self.entries()[-1]["body"], {"section": "RUNBOOK merge", "text": "cannot"})
        self.assertEqual(self.git("log", "-1", "--format=%s"), "spec_conflict: RUNBOOK merge")
        self.assertEqual(self.calls("gh", "pr", "create")[0][7:9], ["--title", "spec_conflict: RUNBOOK merge"])
        self.git("checkout", "-q", "-b", "old", "origin/main~1")
        self.refused(self.jack("spec_conflict", "--section", "s", "--text", "t", key=self.w.ann), "does not contain origin/main")

    def test_spec_conflict_retitles_the_branch_s_open_pr(self):  # review finding 7
        self.branch()
        self.gh((["pr", "list"], 0, "5\n"))
        r = self.jack("spec_conflict", "--section", "RUNBOOK merge", "--text", "cannot", key=self.w.ann)
        self.admitted(r)
        self.assertIn("see PR #5", r.stdout)
        self.assertEqual((self.calls("gh", "pr", "create"), self.calls("gh", "pr", "edit")),
                         ([], [["gh", "pr", "edit", "5", "--title", "spec_conflict: RUNBOOK merge"]]))

    # jack merge

    def proposed(self, rel="tests/work.txt"):  # a path of the builder's (judge/scope.json): the real judge admits the proposal
        self.branch(rel=rel)
        self.admitted(self.jack("proposal", key=self.w.ann))
        head = self.git("rev-parse", "HEAD")
        self.git("checkout", "-q", "main")
        self.gh()
        return head

    def merged(self, r, head, main):
        """Admitted, and GitHub's merge commit is the effect of the entry: main's parents are the old main and the entry's
        commit, one past the proposal; local main pulled it, and the printed watch names it."""
        self.admitted(r)
        tip, now = self.remote("work"), self.remote()
        self.assertEqual((self.git("rev-parse", f"{tip}^", cwd=self.origin), self.entries(tip)[-1]["type"]), (head, "merge"))
        self.assertEqual(self.git("log", "-1", "--format=%P", now).split(), [main, tip])
        self.assertTrue(judge(self.origin, main, tip)["ok"])
        self.assertEqual(self.git("rev-parse", "HEAD"), now)
        self.assertIn(f"gh run list --branch main --commit {now} ", r.stdout)
        self.assertEqual(self.calls("gh", "pr", "merge"), [["gh", "pr", "merge", "7", "--merge", "--match-head-commit", tip]])
        return tip

    def test_merge_admitted_entry_on_the_proposal_branch_then_github_merges(self):
        head, main = self.proposed(), self.remote()
        self.assertTrue(judge(self.origin, main, head)["ok"])  # review merge-wait finding 1: the fixture's proposal is admitted
        r = self.jack("merge", "7")
        tip = self.merged(r, head, main)  # review merge-wait finding 2
        e = self.entries(tip)[-1]
        self.assertEqual((e["type"], e["body"]), ("merge", {"proposal": 7, "commit": head, "checker": commit_digest(self.repo, "main")}))
        self.assertEqual(self.git("log", "-1", "--format=%B", tip, cwd=self.origin), "merge: #7\n\nProposer: guy guy-master")
        gh = [c[1:4] for c in self.calls("gh")]
        self.assertEqual(gh, [["pr", "view", "7"]] + [["pr", "checks", "7"], ["pr", "view", "7"]] * 2 + [["pr", "merge", "7"]])
        self.assertEqual([c[4:] for c in self.calls("gh", "pr", "checks", "7")], [["--watch"]] * 2)
        self.assertEqual(self.git("worktree", "list").count("\n"), 0)  # the temporary worktree is gone

    def test_merge_admitted_under_herald_key(self):
        head, main = self.proposed(), self.remote()
        tip = self.merged(self.jack("merge", "7", key=self.w.herald), head, main)
        self.assertEqual(self.entries(tip)[-1]["proposer"], "herald")
        self.assertEqual(self.git("log", "-1", "--format=%B", tip, cwd=self.origin), "merge: #7\n\nProposer: herald herald-2")

    def refused_before_signing(self, head, main):  # RUNBOOK 2.7: refuses if either check failed on the proposal's head
        self.refused(self.jack("merge", "7"), f"PR #7's head {head[:12]} was not admitted by the judge and the tests; not merged")
        self.assertEqual((self.calls("gh", "pr", "merge"), self.remote(), self.remote("work")), ([], main, head))  # no entry on the branch

    def test_merge_refused_before_signing_when_the_judge_failed_on_the_proposal_head(self):  # README.md is outside the builder's paths
        head, main = self.proposed(rel="README.md"), self.remote()
        self.assertEqual(judge(self.origin, main, head)["reason"], "party_scope")
        self.refused_before_signing(head, main)

    def test_merge_refused_before_signing_when_the_tests_failed_on_the_proposal_head(self):
        head, main = self.proposed(), self.remote()
        self.gh(registered=(("judge", "tests:FAILURE"),))
        self.refused_before_signing(head, main)

    def test_merge_waits_for_the_proposal_head_s_verdict_before_signing(self):  # RUNBOOK 2.7: waits while either is unreported or running
        head, main = self.proposed(), self.remote()
        self.gh(registered=((), ("tests",), BOTH, BOTH))  # the proposal's head: nothing reported, then the tests only, then both
        r = self.jack("merge", "7", patch="jack.CHECKS_POLL = 0; ")
        tip = self.merged(r, head, main)
        seq = ["sign" if c[0] == "ssh-keygen" else c[2] for c in self.calls() if c[:2] == ["gh", "pr"] or c[4:5] == [self.w.guy.path]]
        self.assertEqual(seq, ["view", "checks", "checks", "view", "checks", "view", "sign", "checks", "view", "merge"])
        self.assertEqual([x for x in r.stdout.splitlines() if x.startswith("waiting")],
                         [f"waiting for judge and tests to pass on PR #7's head {h[:12]}" for h in (head, tip)])

    def test_merge_refusals(self):
        head = self.proposed()
        for pr, words in (({"state": "CLOSED"}, "state is CLOSED"), ({"baseRefName": "dev"}, "baseRefName is dev"),
                          ({"mergeable": "CONFLICTING"}, "mergeable is CONFLICTING")):
            self.gh(pr=dict(pr, headRefOid=head))
            self.refused(self.jack("merge", "7"), words)
        self.git("checkout", "-q", "-b", "bare", "origin/main")
        self.commit("README.md", "no trailer\n", trailer=False)
        self.git("push", "-q", "origin", "bare")
        self.git("checkout", "-q", "main")
        self.gh(pr={"headRefOid": self.git("rev-parse", "bare"), "headRefName": "bare"})
        self.refused(self.jack("merge", "7"), "not a valid proposal's commit followed only by log.jsonl commits, and carries no filled")

    def test_merge_refused_when_the_proposal_moved_or_was_not_admitted(self):
        head = self.proposed()
        self.gh(pr={"headRefOid": self.git("rev-parse", f"{head}^")})  # GitHub's view is stale: the push is no fast-forward
        self.refused(self.jack("merge", "7"), "the branch moved, run again", signed=True)
        self.assertEqual((self.remote("work"), self.calls("gh", "pr", "merge")), (head, []))
        self.gh(registered=(BOTH, ("judge", "tests:FAILURE")))  # admitted on the proposal's head, a check failed on the entry's
        self.refused(self.jack("merge", "7"), "was not admitted by the judge and the tests; not merged", signed=True)
        tip = self.remote("work")
        self.assertEqual((self.git("rev-parse", f"{tip}^", cwd=self.origin), self.calls("gh", "pr", "merge")), (head, []))  # the entry stands

    def test_merge_waits_until_github_reports_the_head_s_checks(self):
        head, main = self.proposed(), self.remote()
        self.gh(registered=(BOTH, (), (), BOTH))  # the proposal's head admitted; the entry's checks registered at the third watch
        self.merged(self.jack("merge", "7", patch="jack.CHECKS_POLL = 0; "), head, main)
        gh = [c[1:4] for c in self.calls("gh")]
        self.assertEqual(gh[3:], [["pr", "checks", "7"]] * 3 + [["pr", "view", "7"], ["pr", "merge", "7"]])

    def test_merge_waits_until_both_checks_are_reported_on_the_head(self):  # review merge-wait finding 3
        head, main = self.proposed(), self.remote()
        self.gh(registered=(BOTH, (), ("tests",), BOTH))  # on the entry's head: the tests registered and passed; the judge not yet
        self.merged(self.jack("merge", "7", patch="jack.CHECKS_POLL = 0; "), head, main)
        gh = [c[1:5] for c in self.calls("gh")]
        self.assertEqual(gh[3:], [["pr", "checks", "7", "--watch"]] * 2 + [["pr", "view", "7", "--json"], ["pr", "checks", "7", "--watch"],
                                                                         ["pr", "view", "7", "--json"], ["pr", "merge", "7", "--merge"]])

    def test_merge_refused_when_the_head_moves_off_the_entry_during_the_wait(self):  # review merge-wait finding 4
        head, main = self.proposed(), self.remote()
        for k, words in ((4, "moved off"), (6, "Head branch was modified")):  # before the watch; before the merge
            with self.subTest(k):
                self.gh(move=(k, head))  # the admitted proposal without the entry replaces the PR's head
                self.refused(self.jack("merge", "7"), words, signed=True)
                self.assertEqual((self.remote(), self.remote("work")), (main, head))

    def test_merge_waits_for_the_checks_however_long_they_take(self):  # review merge-wait finding 5: the RUNBOOK sets no deadline
        head, main = self.proposed(), self.remote()
        self.gh(registered=(BOTH,) + ((),) * 5 + (BOTH,))
        self.merged(self.jack("merge", "7", patch="jack.CHECKS_POLL = 0; jack.time.monotonic = __import__('itertools').count(0, 3600).__next__; "),
                    head, main)  # an hour passes between calls

    # jack push

    def test_push_admitted_without_a_run(self):
        built = self.branch("tb", rel="SPEC.md", text="spec, revised\n")
        self.git("checkout", "-q", "main")
        r = self.jack("push", "tb", "--review", "none")
        self.admitted(r)
        self.assertIn("WARNING: --review none: this push was not read", r.stderr)
        self.assertEqual((self.git("rev-parse", "HEAD^"), self.git("rev-parse", "tb"), self.remote()), (built, built, self.git("rev-parse", "HEAD")))
        e = self.entries()[-1]
        self.assertEqual((e["type"], e["body"]), ("push", {"digest": commit_digest(self.repo, "tb"), "review": "0" * 64, "record": "0" * 64}))
        self.assertEqual(self.git("log", "-1", "--format=%B"), "push: tb\n\nProposer: guy guy-master")

    def test_push_admitted_with_the_run_of_record_and_a_review(self):
        self.branch("tb", rel="kernel/__init__.py", text="# revised\n")
        self.git("checkout", "-q", "main")
        review = os.path.join(self.tmp.name, "REVIEW-tb.md")
        write(review, "read cold\n")
        self.admitted(self.jack("push", "tb", "--review", review))
        parts = sorted(glob.glob(os.path.join(self.repo, "transcripts", "diff-12-*-part*.json")))
        self.assertEqual([p[-11:] for p in parts], [f"part{k:02}.json" for k in range(12)])
        reps = [json.loads(read(p)) for p in parts]
        self.assertEqual((sum(r["logs"] for r in reps), [r["seeds"] for r in reps]), (12, [[k, k + 1] for k in range(12)]))
        record = hashlib.sha256(b"".join(map(read, parts))).hexdigest()
        body = self.entries()[-1]["body"]
        self.assertEqual(body, {"digest": commit_digest(self.repo, "tb"), "review": hashlib.sha256(b"read cold\n").hexdigest(), "record": record})
        self.assertEqual(self.git("show", "HEAD:transcripts/REVIEW-tb.md"), "read cold")
        self.assertEqual(self.git("status", "--porcelain"), "")

    def test_push_makes_the_run_of_record_itself_never_accepting_one_from_the_branch(self):  # review finding 2
        work = self.branch("tb", rel="kernel/__init__.py", text="# revised\n")
        names = [f"transcripts/diff-12-20261019T0000Z-part{k:02}.json" for k in range(12)]
        for k, n in enumerate(names):
            write(os.path.join(self.repo, n), json.dumps({"logs": 1, "seeds": [k, k + 1], "commit": work, "disagreements": [],
                                                          "uncompared": []}))
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "the run", "-m", TRAILER)
        self.git("checkout", "-q", "main")
        self.admitted(self.jack("push", "tb", "--review", "none"))
        made = sorted(set(glob.glob(os.path.join(self.repo, "transcripts", "diff-*"))) - {os.path.join(self.repo, n) for n in names})
        self.assertEqual(len(made), 12)  # the verb's own run, beside the branch's
        self.assertEqual(self.entries()[-1]["body"]["record"], hashlib.sha256(b"".join(map(read, made))).hexdigest())
        self.assertEqual({json.loads(read(p))["commit"] for p in made}, {self.git("rev-parse", "tb")})

    def test_push_refuses_a_run_whose_parts_are_not_of_the_branch_head_or_not_their_range(self):  # review finding 2
        fake = ("import json, subprocess, sys\nlo, hi = map(int, sys.argv[sys.argv.index('--seeds') + 1].split(':'))\n"
                "head = subprocess.run(['git', 'rev-parse', 'HEAD'], capture_output=True, text=True).stdout.strip()\n"
                "logs, commit = %s\nprint(json.dumps({'logs': logs, 'seeds': [lo, hi], 'commit': commit, "
                "'disagreements': [], 'uncompared': []}))\n")
        for name, flaw in (("other", "hi - lo, '0' * 40"), ("null", "hi - lo, None"),
                           ("uneven", "hi - lo + {0: 1, 1: -1}.get(lo, 0), head")):  # still twelve logs in all
            with self.subTest(name):
                self.git("checkout", "-q", "-b", name, "main")
                self.commit("kernel/__init__.py", f"# {name}\n")
                self.commit("harness/diff.py", fake % flaw)
                self.git("checkout", "-q", "main")
                self.refused(self.jack("push", name, "--review", "none"), "the run of record is not")
                self.assertEqual((self.git("rev-parse", "HEAD"), self.remote()), (self.git("rev-parse", "origin/main"),) * 2)

    def test_push_review_of_an_empty_file_hashes_the_empty_file(self):  # review finding 3
        self.branch("tb", rel="SPEC.md", text="spec, revised\n")
        self.git("checkout", "-q", "main")
        write(review := os.path.join(self.tmp.name, "REVIEW-empty.md"), "")
        r = self.jack("push", "tb", "--review", review)
        self.admitted(r)
        self.assertNotIn("WARNING", r.stderr)
        self.assertEqual(self.entries()[-1]["body"]["review"], hashlib.sha256(b"").hexdigest())
        self.assertEqual(self.git("ls-tree", "--name-only", "HEAD", "transcripts/"), "transcripts/REVIEW-empty.md")

    def test_push_refusals(self):
        self.refused(self.jack("push", "nope", "--review", "none"), "nope is not a local branch")
        self.refused(self.jack("push", "+main", "--review", "none"), "+main is not a local branch")
        self.git("branch", "old", "HEAD~1")
        self.refused(self.jack("push", "old", "--review", "none"), "old does not contain origin/main")
        self.branch("docs")
        self.git("checkout", "-q", "main")
        self.refused(self.jack("push", "docs", "--review", "none"), "nothing to push: propose and merge")
        self.branch("bare", rel="SPEC.md", text="x\n", trailer=False)
        self.git("checkout", "-q", "main")
        self.refused(self.jack("push", "bare", "--review", "none"), "without a filled Proposer: trailer")
        self.branch("red", rel="SPEC.md", text="x\n")
        self.commit("pins/FAIL", "")
        self.git("checkout", "-q", "main")
        self.refused(self.jack("push", "red", "--review", "none"), "the check fails: pins/run.py")
        self.branch("drift", rel="kernel/__init__.py", text="# revised\n")
        self.commit("kernel2/check", "#!/bin/sh\nexit 3\n")
        self.git("checkout", "-q", "main")
        self.refused(self.jack("push", "drift", "--review", "none"), "the run of record is not twelve parts")
        self.assertEqual((self.git("rev-parse", "HEAD"), self.remote(), self.git("worktree", "list").count("\n")),
                         (self.git("rev-parse", "origin/main"), self.git("rev-parse", "origin/main"), 0))

    def test_a_filled_trailer_has_a_party_first_and_at_least_one_more_field(self):
        r = subprocess.run([sys.executable, "-c", LOAD + "print([jack.filled(t) for t in sys.argv[2:]])", os.path.join(self.repo, "tools", "jack"),
                            "builder claude-opus-5-5 4dbea0e7", "counsel claude-fable-5-1 session_x", "guy", "guy <key_id>", "Nobody key-1", "builder b-1\nother"],
                           env=self.env, capture_output=True, text=True)
        self.assertEqual(r.stdout.strip(), "[True, True, False, False, False, False]", r.stderr)

    def test_a_key_whose_principal_is_not_a_party_is_refused_before_signing(self):
        self.refused(self.jack("decision", "veto", "x", key=self.w.sp), "principal 'builder other' is not a party")

    def test_push_and_merge_read_only_filled_trailers(self):  # review finding 8
        for k, t in enumerate(("Proposer: x", "Proposer: <party> <key_id>", "Proposer: Claude builder-1", "Proposer: guy")):
            with self.subTest(t):
                self.git("checkout", "-q", "-b", f"b{k}", "main")
                write(os.path.join(self.repo, "SPEC.md"), f"spec {k}\n")
                self.git("commit", "-qam", "work", "-m", t)
                self.git("push", "-q", "origin", f"b{k}")
                self.git("checkout", "-q", "main")
                self.refused(self.jack("push", f"b{k}", "--review", "none"), "without a filled Proposer: trailer")
                self.gh(pr={"headRefOid": self.git("rev-parse", f"b{k}"), "headRefName": f"b{k}"})
                self.refused(self.jack("merge", "7"), "carries no filled Proposer")

    def test_push_refused_by_the_kernel_after_the_fast_forward_leaves_main_as_origin_main(self):
        self.branch("tb", rel="kernel/__init__.py", text="# revised\n")
        self.git("checkout", "-q", "main")
        review = os.path.join(self.tmp.name, "REVIEW.md")
        write(review, "read\n")
        r = self.jack("push", "tb", "--review", review, key=self.w.ann)  # builder-1 holds no `push`: no_power
        self.refused(r, "the kernel refuses the push entry", signed=True)
        self.assertEqual((self.git("rev-parse", "HEAD"), self.remote(), self.git("status", "--porcelain", "--ignored", "transcripts")),
                         (self.git("rev-parse", "origin/main"), self.git("rev-parse", "origin/main"), ""))

    def test_any_failure_after_a_main_verbs_first_effect_returns_main_to_origin_main(self):  # review finding 6
        self.admitted(self.jack("decision", "transmute", "A3"))
        self.branch("tb", rel="SPEC.md", text="spec, revised\n")
        self.git("checkout", "-q", "main")
        write(review := os.path.join(self.tmp.name, "REVIEW.md"), "read\n")
        write(text := os.path.join(self.tmp.name, "A3.md"), "## Amendment A3: a test\n")
        write(os.path.join(self.tmp.name, "stubs", "ssh-keygen"), SILENT, 0o755)  # the entry's .sig is missing: an OSError
        for args in (["push", "tb", "--review", review], ["amend", "A3", text]):
            with self.subTest(args[0]):
                self.refused(self.jack(*args), "git reset --hard origin/main", signed=True)
                self.assertEqual((self.git("rev-parse", "HEAD"), self.git("status", "--porcelain", "--ignored", "--", "transcripts", "CHARTER.md")),
                                 (self.remote(), ""))

    def test_push_prints_the_worktree_removal_instead_of_remove(self):  # RUNBOOK: --remove is cut third, printed as a command
        self.branch("tb", rel="SPEC.md", text="spec, revised\n")
        self.git("checkout", "-q", "main")
        r = self.jack("push", "tb", "--review", "none")
        self.admitted(r)
        self.assertIn("git worktree remove ~/git/worktrees/jack/tb", r.stdout)
        self.assertEqual(self.jack("push", "tb", "--review", "none", "--remove").returncode, 2)

    # jack forecast, jack resolve (jack score: tests/test_score.py)

    def forecast(self, *extra, key=None, claim="ci green on the first run", by="2099-01-01T00:00:00Z"):
        return self.jack("forecast", claim, "--p", "700", "--by", by, *extra, key=key or self.w.ann)

    def test_forecast_is_a_log_only_branch_commit_before_the_proposal_and_a_main_verb_for_guy(self):
        work = self.branch(rel="tests/work.txt")
        r = self.forecast("--type", "pins_green", "--args", '{"n": [1]}')
        self.admitted(r)
        e, head = self.entries()[-1], self.git("rev-parse", "HEAD")
        self.assertEqual((e["type"], e["proposer"], e["body"]), ("forecast", "builder", {"claim": "ci green on the first run", "p": 700,
                         "resolves_by": "2099-01-01T00:00:00Z", "type": "pins_green", "args": {"n": [1]}}))
        self.assertEqual(self.git("show", "--format=%B", "--name-only", head), "forecast: ci green on the first run\n\nProposer: builder builder-1\n\n\nlog.jsonl")
        self.assertEqual((self.remote("work"), self.calls("gh")), ("work", []))  # nothing pushed: rev-parse echoes an unknown ref
        self.admitted(self.jack("proposal", key=self.w.ann))
        self.assertEqual(self.entries()[-1]["body"], {"title": "work", "commit": work})  # the work, not the forecast's commit
        self.assertTrue(judge(self.origin, self.remote(), self.remote("work"))["ok"])
        self.admitted(self.forecast(key=self.w.ann))  # after the proposal: still admitted by the judge
        self.git("push", "-q", "origin", "work")
        self.assertTrue(judge(self.origin, self.remote(), self.remote("work"))["ok"])
        self.git("checkout", "-q", "main")
        self.admitted(self.forecast(claim="  a  multi\nline claim " + "x" * 80, key=self.w.guy))
        self.assertEqual((self.remote(), self.entries()[-1]["proposer"]), (self.git("rev-parse", "HEAD"), "guy"))
        self.assertEqual(self.git("log", "-1", "--format=%s"), "forecast: a multi line claim " + "x" * 41)  # sixty characters

    def test_forecast_refusals_before_signing(self):
        self.refused(self.forecast(), "wrong branch main")  # builder's is a branch verb
        self.branch()
        for args, words in ((["--p", "0"], "outside 1-999"), (["--p", "1000"], "outside 1-999"), (["--by", "soon"], "is not an instant"),
                            (["--by", "2020-01-01T00:00:00Z"], "at or after the clock"), (["--args", "[1]"], "not a JSON object"),
                            (["--args", "{"], "not JSON")):
            self.refused(self.jack("forecast", "c", "--p", "700", "--by", "2099-01-01T00:00:00Z", *args, key=self.w.ann), words)
        self.refused(self.forecast(claim=""), "the claim is empty")
        self.refused(self.forecast(key=self.w.guy), "wrong branch work")  # the master key's is a main verb

    def test_resolve_by_another_party_with_evidence_and_its_refusals(self):
        self.admitted(self.forecast(key=self.w.guy))
        f = len(self.entries()) - 1
        self.refused(self.jack("resolve", str(f), "--outcome", "1", "--evidence", "run 1"), "self_judged: guy made forecast")
        data = b"the report\n"
        h = hashlib.sha256(data).hexdigest()
        self.branch(rel=f"transcripts/evidence/{h}", text=data.decode())
        for seq, outcome, evidence, words in ((0, 1, "run 1", "schema: seq 0"), (f, 2, "run 1", "is not 0 or 1"),
                                               (f, 1, "sha256:" + "0" * 64, "names no file"), (f, 1, "sha256:" + h[:-1], "names no file")):
            self.refused(self.jack("resolve", str(seq), "--outcome", str(outcome), "--evidence", evidence, key=self.w.ann), words)
        write(os.path.join(self.repo, "transcripts/evidence", "0" * 64), "not its hash\n")
        self.git("add", "-A"), self.git("commit", "-q", "-m", "w", "-m", TRAILER)
        self.refused(self.jack("resolve", str(f), "--outcome", "1", "--evidence", "sha256:" + "0" * 64, key=self.w.ann), "names no file")
        self.admitted(self.jack("resolve", str(f), "--outcome", "0", "--evidence", "sha256:" + h, key=self.w.ann))
        e = self.entries()[-1]
        self.assertEqual((e["type"], e["proposer"], e["body"]), ("resolution", "builder", {"forecast": f, "outcome": 0, "evidence": "sha256:" + h}))
        self.assertEqual(self.git("show", "--format=%s", "--name-only", "HEAD"), f"resolution: {f} 0\n\nlog.jsonl")
        self.refused(self.jack("resolve", str(f), "--outcome", "1", "--evidence", "run 2", key=self.w.parties["reviewer"]),
                     f"schema: seq {f} is not an unresolved forecast")

    def test_merge_admits_log_only_commits_after_the_proposal_and_refuses_work(self):
        head, main = self.proposed(), self.remote()
        self.git("checkout", "-q", "work")
        self.admitted(self.forecast())
        self.git("push", "-q", "origin", "work")
        self.git("checkout", "-q", "main")
        tip = self.remote("work")  # the forecast's commit, one past the proposal's
        self.merged(self.jack("merge", "7"), tip, main)
        self.git("checkout", "-q", "-b", "late", "origin/main")
        self.commit("tests/late.txt", "work\n")
        self.admitted(self.jack("proposal", key=self.w.ann))
        self.commit("tests/later.txt", "more work after the proposal\n", trailer=False)
        self.git("push", "-q", "origin", "late")
        self.git("checkout", "-q", "main")
        self.gh(pr={"headRefName": "late"})
        self.refused(self.jack("merge", "7"), "not a valid proposal's commit followed only by log.jsonl commits")

    # jack amend

    def test_amend_admitted_after_transmute_and_its_refusals(self):
        text = os.path.join(self.tmp.name, "A3.md")
        write(text, "## Amendment A3: a test (19 October 2026)\n\nText.\n")
        self.refused(self.jack("amend", "A3", text), "transmute first")
        self.admitted(self.jack("decision", "transmute", "A3"))
        wrong = os.path.join(self.tmp.name, "wrong.md")
        write(wrong, "## Amendment A4: wrong id\n")
        self.refused(self.jack("amend", "A3", wrong), "first line is not '## Amendment A3:'")
        self.admitted(self.jack("amend", "A3", text))
        charter = read(os.path.join(self.repo, "CHARTER.md"))
        self.assertEqual(charter, gitfix.CHARTER_TEXT.encode() + b"\n## Amendment A3: a test (19 October 2026)\n\nText.\n")
        e = self.entries()[-1]
        self.assertEqual(e["body"], {"id": "A3", "charter": hashlib.sha256(charter).hexdigest(), "activate_at": e["seq"] + 1})
        self.assertEqual((self.git("log", "-1", "--format=%s"), self.remote()), ("amend: A3", self.git("rev-parse", "HEAD")))
        self.refused(self.jack("amend", "A3", text), "A3 is already an amendment")

    def test_amend_takes_activate_at_as_given_and_counts_a_transmute_with_an_extra_member(self):  # review finding 4
        lines = self.git("show", "HEAD:log.jsonl").splitlines()
        body = {"kind": "transmute", "subject": "A3", "note": "extra members are allowed (SPEC §5)"}
        lines.append(build.make_entry(len(lines), log.line_hash(lines[-1]), "decision", "guy", body, self.w.guy, ts="2026-10-19T00:00:00Z"))
        self.commit("log.jsonl", "".join(l + "\n" for l in lines), msg="decision: transmute A3")
        self.git("push", "-q", "origin", "main")
        write(text := os.path.join(self.tmp.name, "A3.md"), "## Amendment A3: a test\n")
        charter = read(os.path.join(self.repo, "CHARTER.md"))
        self.refused(self.jack("amend", "A3", text, "--activate-at", "0"), "the kernel refuses the amend entry", signed=True)
        self.assertEqual((read(os.path.join(self.repo, "CHARTER.md")), self.git("rev-parse", "HEAD")), (charter, self.remote()))
        height = len(self.entries()) + 99
        self.admitted(self.jack("amend", "A3", text, "--activate-at", str(height)))
        self.assertEqual(self.entries()[-1]["body"]["activate_at"], height)


if __name__ == "__main__":
    unittest.main()
