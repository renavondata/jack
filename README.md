# C2a report: collections kept (counsel, 6 December 2026)

Working evidence for the C2a report. It binds nothing and is not proposed from this branch.

- `acts-c2a-prime-20261117T125050Z-20261122T114405Z.csv` and `.out.txt`: the acts classifier over C2a-prime's window.
  - Command: `python3 -I transcripts/evidence/guy_acts3.py renavondata/jack <clone> 2026-11-17T12:50:50Z 2026-11-22T11:44:05Z <out.csv>`, run 2026-12-06T12:12Z to 12:19Z under the login `gfrmin`.
  - Classifier: `transcripts/evidence/guy_acts3.py` at `main` `1ae18924`, sha256 `ed0d37ba919412c32ab774ae5217a56e8cbf3c9c5ebe3632c687b18c96a1725b`.
  - Clone: `main` fetched with `--shallow-since=2026-11-16`; its oldest first-parent commit is `045eff11` (2026-11-17T12:45:40Z), before the window's start.
  - `gh` was wrapped to retry a failed call up to five times; no call failed.
  - Result: decision 1, repair 1, merges 121, free-text comments 0.
