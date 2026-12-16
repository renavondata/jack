"""Read-only host check: run on steel with `python3 tools/host/check.py`."""
from pathlib import Path
import subprocess
import sys

PIN = Path(__file__).with_name("opencode.version")


def main():
    try:
        expected = PIN.read_text(encoding="ascii").strip()
        if not expected or len(expected.splitlines()) != 1:
            raise ValueError("expected one version in opencode.version")
        result = subprocess.run(["opencode", "--version"], capture_output=True,
                                text=True, encoding="utf-8", timeout=30, check=False)
    except (OSError, ValueError, subprocess.TimeoutExpired) as error:
        print(f"FAIL opencode: {type(error).__name__}", file=sys.stderr)
        return 1
    if result.returncode:
        print(f"FAIL opencode: --version exited {result.returncode}", file=sys.stderr)
        return 1
    if result.stdout.strip() != expected:
        print(f"FAIL opencode: installed version differs from pin {expected}", file=sys.stderr)
        return 1
    print(f"PASS opencode: {expected}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
