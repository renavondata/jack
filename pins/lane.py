"""Lane hand pins (RECUT-C2-20261206 §3): mutant and passing twin for each moved hand."""
import subprocess
import sys


def herald_tests(*methods):
    def test(root):
        names = [f"tests.test_runner_herald.HeraldTests.test_{m}" for m in methods]
        r = subprocess.run([sys.executable, "-E", "-s", "-m", "unittest", "-q", *names],
                           cwd=root, capture_output=True, text=True)
        assert r.returncode == 0, r.stdout + r.stderr
    return test


herald_merges_only_admitted = herald_tests("t1_merges_only_admitted")
herald_one_merge_at_a_time = herald_tests(
    "t2_one_merge_at_a_time", "t2_rechecks_live_heads_before_each_merge", "t2_check_run_pages_and_api_errors")


def lane_pins(Pin, Mutant):
    return [
        Pin("herald_merges_only_admitted", herald_merges_only_admitted, [
            Mutant("unadmitted_merged", "tools/runner/herald.sh",
                   '  if [ "$checks" != "success,success" ]; then', "  if false; then")]),
        Pin("herald_one_merge_at_a_time", herald_one_merge_at_a_time, [
            Mutant("no_lane_holder", "tools/runner/herald.sh",
                   '      if [ "$failed" = false ]; then', "      if false; then")]),
    ]
