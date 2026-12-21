#!/usr/bin/env python3
"""His standing grant runner (transcripts/PROPOSAL-grant-runner-20261221.md §2; CHARTER A7 once in force).

One process on his machine, under his key, in ~/git/jack-guy. Each round it enters his `decision grant` of at most
one text, and only when every check of P §2 holds. Any check it cannot read is a no. Every change of a text's state
(eligible, refused for a reason, granted) is appended to ~/.local/state/jack-grant-runner/log and pushed to the
branch grant-runner/log of renavondata/jack, where he and the adviser can read it. Stop it all with
`systemctl --user stop jack-grant-runner`; stop one text with `touch ~/.config/jack-grant-runner/stop/<its sha256>`.
"""
import datetime, hashlib, importlib.machinery, importlib.util, json, os, pathlib, re, subprocess, sys, time

REPO = pathlib.Path.home() / "git/jack-guy"
CONF = pathlib.Path.home() / ".config/jack-grant-runner"
STATE = pathlib.Path.home() / ".local/state/jack-grant-runner"
EXCLUDED = ("kernel/", "kernel2/", "judge/", ".github/workflows/", "SPEC.md", "CHARTER.md", "tools/runner/", "tools/jack")
DECLARATION = "A2.10 runner: this text asks of him no act but his grant."
ACCEPT = ("VERDICT: ACCEPT", "VERDICT: ACCEPT WITH OBLIGATIONS")
COUNSEL_FAMILY = "anthropic"   # counsel's and the adviser's provider (P §2 point 2)
ROUND = 300                    # seconds between rounds


def sh(*args, ok=True):
    r = subprocess.run(args, cwd=REPO, capture_output=True, text=True, timeout=600)
    if r.returncode and not ok:
        raise RuntimeError(f"{' '.join(args[:3])} exited {r.returncode}: {r.stderr.strip()[-200:]}")
    return r.stdout if not r.returncode else ""


def now():
    return datetime.datetime.now(datetime.timezone.utc)


def stamp():
    return now().strftime("%Y-%m-%dT%H:%M:%SZ")


def conf():
    """W (hours) and N (grants a day), his to set in ~/.config/jack-grant-runner/config as 'W=12' and 'N=2'."""
    c = {"W": 12.0, "N": 2}
    for line in (CONF / "config").read_text().splitlines():
        k, _, v = line.partition("=")
        if k.strip() == "W": c["W"] = float(v)
        if k.strip() == "N": c["N"] = int(v)
    if not (c["W"] >= 1 and 0 < c["N"] <= 10):
        raise ValueError("config out of bounds: W at least 1 hour, N from 1 to 10")
    return c


def jack():
    loader = importlib.machinery.SourceFileLoader("jackcli", str(REPO / "tools/jack"))
    spec = importlib.util.spec_from_loader("jackcli", loader)
    m = importlib.util.module_from_spec(spec)
    loader.exec_module(m)
    return m


def review_of(m, layer, brief, entries):
    """The accepting outside read of `brief` at main's bytes, as grant-maint.sh's review_gate finds one; and its reader's
    provider. None if there is none."""
    g = lambda *a, **k: m.git(*a, cwd=m.ROOT, **k)
    ancestor = lambda x, y: not m.fails("git", "merge-base", "--is-ancestor", x, y, cwd=m.ROOT)
    current = m.tree_bytes(m.ROOT, "origin/main", brief)
    reviews = [p for p in g("ls-tree", "-r", "--name-only", "origin/main", "--", "transcripts/").splitlines()
               if re.fullmatch(rf"transcripts/REVIEW-{re.escape(layer)}-.*\.md", p) and not p.endswith("-code.md")]
    proposals = [e for i, e in enumerate(entries) if e["type"] == "proposal" and
                 m.principal_at(entries, i, m.signer_blob(e)) not in (None, "counsel")]
    for review in reviews:
        text = m.tree_bytes(m.ROOT, "origin/main", review).decode("utf-8", "replace").split("\n")
        if text[0] not in ACCEPT:
            continue
        header = next((x for x in text if x.startswith("Reviewed tree:")), "")
        reader = next((x for x in text if x.startswith("Reader:")), "")
        family = re.search(r"model ([A-Za-z0-9_.-]+)/", reader)
        tokens = re.findall(r"\b[0-9a-fA-F]{40}\b", header)
        commit = g("rev-parse", "--verify", tokens[0] + "^{commit}", ok=False) if tokens else ""
        if not family or not commit or not ancestor(commit, "origin/main") or m.tree_bytes(m.ROOT, commit, brief) != current:
            continue
        additions = g("log", "--diff-filter=A", "--format=%H", "origin/main", "--", review).splitlines()
        merged = g("log", "--first-parent", "-1", "--format=%H", "origin/main", "--", review)
        at_merge = m.check.read_lines(m.tree_bytes(m.ROOT, merged, "log.jsonl") or b"")
        blob = g("rev-parse", "origin/main:" + review)
        for proposal in proposals:
            if m.log.canonical(proposal) not in at_merge:
                continue
            head = proposal["body"]["commit"]
            if any(x == head or ancestor(x, head) and not ancestor(x, merged + "^1") for x in additions):
                if g("rev-parse", "--verify", head + ":" + review, ok=False) == blob:
                    return review, family.group(1)
    return None


def writers(brief):
    """The providers named in the Model: and Proposer: trailers of every commit on main that changed the text."""
    out = sh("git", "log", "--format=%B%x00", "origin/main", "--", brief, ok=False)
    return set(re.findall(r"^(?:Model:|Proposer:\s+\S+)\s+([A-Za-z0-9_.-]+)/", out, re.M))


def verdict(m, brief, entries, granted):
    """(state, detail) for one text: 'granted', 'refused', or 'eligible' with its review and family."""
    raw = m.tree_bytes(m.ROOT, "origin/main", brief)
    t = hashlib.sha256(raw).hexdigest()
    if any(f"at sha256 {t}" in s for s in granted):
        return t, "granted", "already"
    text = raw.decode("utf-8", "replace")
    if DECLARATION not in text:
        return t, "refused", "no declaration that it asks no act but the grant (P §2 point 3)"
    rows = [x for x in text.splitlines() if x.lstrip().startswith("|")]
    if not rows:
        return t, "refused", "no table of rows to check (P §2 point 3)"
    hit = sorted({p for x in rows for p in EXCLUDED if p in x})
    if hit:
        return t, "refused", f"a row names a path kept by hand: {', '.join(hit)} (A7 clause 2)"
    layer = re.fullmatch(r"transcripts/BRIEF-(.+)-draft\.md", brief).group(1)
    found = review_of(m, layer, brief, entries)
    if not found:
        return t, "refused", "no accepting outside read of these bytes on main by a party not counsel (P §2 point 2)"
    review, family = found
    if family == COUNSEL_FAMILY or family in writers(brief):
        return t, "refused", f"the reader's family {family} is counsel's or a writer's (P §2 point 2)"
    return t, "eligible", (review, family)


def record(line, pushed):
    STATE.mkdir(parents=True, exist_ok=True)
    with open(STATE / "log", "a") as f:
        f.write(f"{stamp()} {line}\n")
    print(line, flush=True)
    pushed.append(f"{stamp()} {line}")


def publish(pushed):
    """Append the round's new lines to grant-runner/log on GitHub, without touching the checkout."""
    if not pushed:
        return
    sh("git", "fetch", "-q", "origin", "+refs/heads/grant-runner/log:refs/remotes/origin/grant-runner/log")
    parent = sh("git", "rev-parse", "-q", "--verify", "refs/remotes/origin/grant-runner/log").strip()
    old = sh("git", "show", parent + ":LOG") if parent else ""
    blob = subprocess.run(["git", "hash-object", "-w", "--stdin"], cwd=REPO, input=old + "\n".join(pushed) + "\n",
                          capture_output=True, text=True, check=True).stdout.strip()
    tree = subprocess.run(["git", "mktree"], cwd=REPO, input=f"100644 blob {blob}\tLOG\n",
                          capture_output=True, text=True, check=True).stdout.strip()
    commit = sh("git", "commit-tree", tree, *(["-p", parent] if parent else []), "-m", "grant runner: " + pushed[-1][:60], ok=False).strip()
    sh("git", "push", "-q", "origin", f"{commit}:refs/heads/grant-runner/log", ok=False)
    pushed.clear()


def another_paste():
    return subprocess.run(["pgrep", "-f", r"/\.cache/jack-[a-z0-9-]+\.sh"], capture_output=True).returncode == 0


def one_round(states, pushed):
    c = conf()
    if another_paste():
        return
    sh("git", "fetch", "-q", "origin", "main", ok=False)
    if sh("git", "branch", "--show-current", ok=False).strip() != "main" or sh("git", "status", "--porcelain", ok=False):
        raise RuntimeError("the checkout is not a clean main")
    sh("git", "merge", "-q", "--ff-only", "origin/main", ok=False)
    m = jack()
    lines = m.check.read_lines(m.tree_bytes(m.ROOT, "origin/main", "log.jsonl") or b"")
    if not lines or not m.check.check(lines)["ok"]:
        raise RuntimeError("main's log does not check")
    entries = list(map(json.loads, lines))
    mine = [e for e in entries if e["type"] == "decision" and e["proposer"] == "guy" and e["body"].get("kind") == "grant"]
    granted = [e["body"]["subject"] for e in mine]
    today = now().strftime("%Y-%m-%d")
    by_runner_today = sum(1 for e in mine if e["ts"].startswith(today) and "entered by my standing grant runner" in e["body"]["subject"])
    briefs = [p for p in m.git("ls-tree", "-r", "--name-only", "origin/main", "--", "transcripts/", cwd=m.ROOT).splitlines()
              if re.fullmatch(r"transcripts/BRIEF-.+-draft\.md", p)]
    for brief in briefs:
        t, state, detail = verdict(m, brief, entries, granted)
        if state == "granted":
            continue
        key = f"{brief} {t}"
        first = STATE / f"eligible-{t}"
        if state == "refused":
            if states.get(key) != detail:
                record(f"no {brief} at {t[:12]}: {detail}", pushed)
                states[key] = detail
            first.unlink(missing_ok=True)
            continue
        review, family = detail
        if not first.exists():
            first.write_text(stamp())
            record(f"BELL {brief} at {t[:12]} is eligible; its wait of {c['W']:g} hours begins (read {review}, reader {family})", pushed)
        waited = (now() - datetime.datetime.fromisoformat(first.read_text().replace("Z", "+00:00"))).total_seconds() / 3600
        if (CONF / "stop" / t).exists():
            if states.get(key) != "stopped":
                record(f"no {brief} at {t[:12]}: stopped by his stop file", pushed)
                states[key] = "stopped"
            continue
        if waited < c["W"] or by_runner_today >= c["N"]:
            continue
        subject = (f"A2.10 for {brief}, entered by my standing grant runner under A7: my runner read {brief} at sha256 {t} "
                   f"on main, with the accepting outside read {review} (reader {family}), after a wait of {waited:.1f} hours; "
                   f"I did not read it.")
        r = subprocess.run([str(REPO / "tools/jack"), "decision", "grant", subject], cwd=REPO, capture_output=True, text=True, timeout=1800)
        record(f"{'granted' if r.returncode == 0 else 'no (the verb failed, exit ' + str(r.returncode) + ')'} {brief} at {t[:12]}", pushed)
        return   # one grant a round at most


def main():
    states, pushed = {}, []
    while True:
        try:
            one_round(states, pushed)
        except Exception as error:   # fail closed: a round that cannot read a check grants nothing
            reason = f"{type(error).__name__}: {str(error)[:160]}"
            if states.get("_round") != reason:
                record(f"no round: {reason}", pushed)
                states["_round"] = reason
        else:
            states.pop("_round", None)
        try:
            publish(pushed)
        except Exception as error:
            print(f"publish failed: {error}", flush=True)
        time.sleep(ROUND)


if __name__ == "__main__":
    main()
