#!/usr/bin/env python3
"""The check behind PACE-20261216 part 2: the new scan finds the same carrying commits as the old one.

`promotion_checks` keeps a commit as carrying a promote line when its log holds the line and no parent's log does.
The old judge decided that by reading the log at every commit (`holds`); the new one asks `holds` only of the commits
`adders` names, and of the roots. Both are properties of a commit, not of the head it is reached from, so the check is
made once over the union of the histories of every head given: the old rule and the new must keep the same commits,
for every promote line found in those heads' logs.

Usage: python3 -I transcripts/PACE-20261216-scan-check.py REPO HEAD... (REPO a full clone; the judge is this tree's),
or python3 -I transcripts/PACE-20261216-scan-check.py --built, which builds a small repository of cases no real history
has yet, and checks it the same way:
  a root that holds the line; the line moved to another index, then removed, then added again; two promote lines added
  in different commits; the line entering by two parents at once (each side adds it; their merge does not carry it);
  the line added by a merge itself, neither parent holding it; `log.jsonl` as a tree with a file named as the line, then
  as a file again; `log.jsonl` as a symbolic link whose target is the line; the line with a carriage return; the line added to a log that holds a NUL byte.
Prints one JSON object; exit status 0 only if the two sets are equal for every line.
"""
import hashlib
import json
import os
import subprocess
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from judge import judge  # noqa: E402  (this tree's judge, with `adders`)


def git(repo, *args, data=None):
    return subprocess.run(["git", "-C", repo, *args], input=data, capture_output=True, check=True).stdout


def main(repo, heads):
    heads = [git(repo, "rev-parse", "--verify", h + "^{commit}").decode().strip() for h in heads]
    parents = {}
    for ln in git(repo, "rev-list", "--parents", *heads).decode().splitlines():
        p = ln.split()
        parents[p[0]] = p[1:]
    lines = set()
    for h in heads:
        for raw in judge.split_lines(git(repo, "show", f"{h}:{judge.LOG}")):
            try:
                e = json.loads(raw)
            except ValueError:
                continue
            if isinstance(e, dict) and e.get("type") == "decision" and (e.get("body") or {}).get("kind") == "promote":
                lines.add(raw)
    # Old rule: the log at every commit, each distinct blob read once (holds depends on the blob alone).
    query = "".join(f"{c}:{judge.LOG}\n" for c in parents).encode()
    blob_of = {}
    for c, out in zip(parents, git(repo, "cat-file", "--batch-check", data=query).decode().splitlines()):
        f = out.split()
        blob_of[c] = f[0] if len(f) == 3 and f[1] == "blob" else None
    blobs = sorted(set(b for b in blob_of.values() if b))
    has = {}
    proc = subprocess.Popen(["git", "-C", repo, "cat-file", "--batch"], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    for b in blobs:
        proc.stdin.write(b.encode() + b"\n")
        proc.stdin.flush()
        header = proc.stdout.readline().split()
        data = proc.stdout.read(int(header[2]))
        proc.stdout.read(1)
        present = set(judge.split_lines(data))
        has[b] = set(l for l in lines if l in present)
    proc.stdin.close()
    proc.wait()
    # A commit whose log.jsonl is not a blob: the old rule read it through `git show`; read it the same way.
    for c, b in blob_of.items():
        if b is None:
            shown = subprocess.run(["git", "-C", repo, "show", f"{c}:{judge.LOG}"], capture_output=True)
            present = set(judge.split_lines(shown.stdout if shown.returncode == 0 else b""))
            has[("commit", c)] = set(l for l in lines if l in present)
            blob_of[c] = ("commit", c)

    def holds(c, line):
        return line in has[blob_of[c]]

    found = judge.adders(repo, heads, lines)
    roots = set(c for c, ps in parents.items() if not ps)
    result, equal = {}, True
    for line in sorted(lines):
        old = sorted(c for c, ps in parents.items() if holds(c, line) and not any(holds(p, line) for p in ps))
        new = sorted(c for c, ps in parents.items()
                     if c in found[line] | roots and holds(c, line) and not any(holds(p, line) for p in ps))
        equal = equal and old == new
        result[hashlib.sha256(line).hexdigest()[:16]] = {"seq": json.loads(line).get("seq"), "old": old, "new": new,
                                                         "candidates": len(found[line] | roots)}
    print(json.dumps({"heads": len(heads), "commits": len(parents), "blobs": len(blobs), "lines": len(lines),
                      "equal": equal, "carrying": result}, indent=1, sort_keys=True))
    return 0 if equal else 1


def built():
    """The cases of the usage above, in a fresh repository; returns (repo, heads)."""
    import tempfile
    repo = tempfile.mkdtemp(prefix="pace-scan-")
    git(repo, "init", "-q", "-b", "trunk")
    for k, v in (("user.name", "t"), ("user.email", "t@t"), ("commit.gpgsign", "false"), ("core.autocrlf", "false")):
        git(repo, "config", k, v)
    prom = lambda n: json.dumps({"body": {"kind": "promote", "n": n}, "seq": n, "type": "decision"}, sort_keys=True).encode()
    P, Q, R = prom(5), prom(6), prom(7)
    path = os.path.join(repo, judge.LOG)

    def put(lines=None, tree=None, link=None):
        subprocess.run(["git", "-C", repo, "rm", "-rq", "--cached", "--ignore-unmatch", judge.LOG], check=True)
        subprocess.run(["rm", "-rf", path], check=True)
        if tree is not None:
            os.mkdir(path)
            open(os.path.join(path, tree.decode()), "wb").write(b"x\n")
        elif link is not None:
            os.symlink(link.decode(), path)
        else:
            open(path, "wb").write(b"".join(l + b"\n" for l in lines))
        git(repo, "add", "-A")

    def commit(msg, *parents, **kw):
        if parents:
            git(repo, "checkout", "-q", "--detach", parents[0])
            if len(parents) > 1:
                git(repo, "merge", "-q", "--no-commit", "--no-ff", "-s", "ours", *parents[1:])
        else:
            git(repo, "checkout", "-q", "--orphan", "o" + msg)
            git(repo, "rm", "-rqf", "--ignore-unmatch", ".")
        put(**kw)
        git(repo, "commit", "-q", "--allow-empty", "-m", msg)
        return git(repo, "rev-parse", "HEAD").decode().strip()

    heads = []
    a = commit("a", lines=[b"x", P])                      # a root that holds P
    b = commit("b", a, lines=[P, b"x"])                   # P at another index
    c = commit("c", b, lines=[b"y", b"x"])                # P removed
    heads.append(commit("d", c, lines=[b"y", b"x", P, Q]))  # P again, and Q, in one commit
    r = commit("r", lines=[b"x"])
    s1 = commit("s1", r, lines=[b"x", R])
    s2 = commit("s2", r, lines=[b"x", b"z", R])
    m = commit("m", s1, s2, lines=[b"x", b"z", R])        # R by two parents at once
    t1 = commit("t1", m, lines=[b"x", b"z", R, b"q"])
    t2 = commit("t2", m, lines=[b"x", b"z", R, b"w"])
    heads.append(commit("n", t1, t2, lines=[b"x", b"z", R, b"q", b"w", P]))  # P added by the merge itself
    u = commit("u", lines=[b"x"])
    v = commit("v", u, tree=P)                             # log.jsonl a tree, with a file named P
    heads.append(commit("w", v, lines=[b"x", P]))
    heads.append(commit("l", u, link=Q))                   # a symbolic link whose target is Q
    heads.append(commit("cr", u, lines=[b"x", Q + b"\r"]))  # Q with a carriage return
    heads.append(commit("q2", heads[-1], lines=[b"x", Q + b"\r", Q]))
    bn = commit("bn", u, lines=[b"x\0y"])                 # a NUL in the log: git would call it binary
    heads.append(commit("bp", bn, lines=[b"x\0y", R]))
    return repo, heads


if __name__ == "__main__":
    if sys.argv[1:] == ["--built"]:
        sys.exit(main(*built()))
    sys.exit(main(sys.argv[1], sys.argv[2:]))
