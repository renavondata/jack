"""The host check observes the executable and rejects drift or failed probes."""
import contextlib
import io
from pathlib import Path
import subprocess
import unittest
from unittest.mock import patch

from tools.host import check


class OpencodeCheckTests(unittest.TestCase):
    def invoke(self, result=None, error=None):
        output, errors = io.StringIO(), io.StringIO()
        with patch.object(check.subprocess, "run", return_value=result,
                          side_effect=error) as run:
            with contextlib.redirect_stdout(output), contextlib.redirect_stderr(errors):
                status = check.main()
        run.assert_called_once_with(["opencode", "--version"], capture_output=True,
                                    text=True, encoding="utf-8", timeout=30, check=False)
        return status, output.getvalue(), errors.getvalue()

    def test_pin_is_the_granted_version(self):
        self.assertEqual(check.PIN.read_bytes(), b"1.19.0\n")

    def test_matching_version(self):
        result = subprocess.CompletedProcess([], 0, "1.19.0\n", "")
        self.assertEqual(self.invoke(result), (0, "PASS opencode: 1.19.0\n", ""))

    def test_drift_and_malformed_output(self):
        for version in ("1.18.0\n", "1.19.1\n", "", "1.19.0\nother\n",
                        "opencode 1.19.0\n"):
            with self.subTest(version=version):
                status, output, errors = self.invoke(subprocess.CompletedProcess([], 0, version, ""))
                self.assertEqual(status, 1)
                self.assertEqual(output, "")
                self.assertIn("differs from pin 1.19.0", errors)

    def test_nonzero_probe_cannot_pass_with_matching_stdout(self):
        status, output, errors = self.invoke(subprocess.CompletedProcess([], 2, "1.19.0\n", "private"))
        self.assertEqual((status, output), (1, ""))
        self.assertIn("exited 2", errors)
        self.assertNotIn("private", errors)

    def test_missing_binary_timeout_and_bad_encoding_fail_closed(self):
        for error in (FileNotFoundError("private"), subprocess.TimeoutExpired(["opencode"], 30),
                      UnicodeDecodeError("utf-8", b"\xff", 0, 1, "invalid")):
            with self.subTest(error=type(error).__name__):
                status, output, errors = self.invoke(error=error)
                self.assertEqual((status, output), (1, ""))
                self.assertIn(type(error).__name__, errors)
                self.assertNotIn("private", errors)

    def test_unreadable_or_invalid_pin_does_not_run_probe(self):
        for value in ("", "1.19.0\nextra"):
            with self.subTest(value=value), patch.object(Path, "read_text", return_value=value):
                with patch.object(check.subprocess, "run") as run:
                    with contextlib.redirect_stderr(io.StringIO()):
                        self.assertEqual(check.main(), 1)
                    run.assert_not_called()
        with patch.object(Path, "read_text", side_effect=OSError("private")):
            with patch.object(check.subprocess, "run") as run:
                with contextlib.redirect_stderr(io.StringIO()):
                    self.assertEqual(check.main(), 1)
                run.assert_not_called()
