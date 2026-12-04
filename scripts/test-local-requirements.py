"""CI-only diagnostic tests with fake tools; no packages or databases are touched."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
BASH = shutil.which("bash")


class PreflightTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.bin = Path(self.temp.name)
        (self.bin / "dirname").symlink_to(shutil.which("dirname"))
        self.tool("uname", "Linux")

    def tool(self, name, output):
        path = self.bin / name
        path.write_text("#!/bin/sh\nprintf '%s\\n' '" + output + "'\n")
        path.chmod(0o755)

    def valid_tools(self):
        for name, output in {
            "java": 'openjdk version "21.0.13"', "javac": "javac 21.0.13",
            "node": "v24.22.2", "npm": "12.2.2", "psql": "psql (PostgreSQL) 18.6",
            "pg_isready": "", "createdb": "", "keytool": "", "sudo": "", "curl": "",
        }.items():
            self.tool(name, output)

    def run_check(self, **extra):
        env = {**os.environ, "PATH": str(self.bin)}
        env.pop("JAVA_HOME", None)
        env.update(extra)
        return subprocess.run([BASH, "scripts/setup-local.sh", "--check-only"],
                              cwd=ROOT, env=env, text=True, capture_output=True)

    def test_all_missing_tools_reported_together_with_apt_hints(self):
        self.tool("apt-get", "must not execute")
        result = self.run_check()
        self.assertNotEqual(0, result.returncode)
        for value in ("BRAK: java", "BRAK: javac", "BRAK: node", "BRAK: npm",
                      "BRAK: psql", "BRAK: keytool", "sudo apt install",
                      "update-alternatives --config javac", "JAVA_HOME"):
            self.assertIn(value, result.stdout)

    def test_wrong_versions_are_reported_together(self):
        self.valid_tools()
        self.tool("java", 'openjdk version "25.0.4"')
        self.tool("javac", "javac 25.0.4")
        self.tool("node", "v22.1.0")
        self.tool("psql", "psql (PostgreSQL) 16.0")
        result = self.run_check()
        self.assertNotEqual(0, result.returncode)
        for value in ("java wymaga 21", "javac wymaga 21", "Node wymaga 24", "referencyjna 18"):
            self.assertIn(value, result.stdout)

    def test_check_only_accepts_tools_without_running_setup(self):
        self.valid_tools()
        result = self.run_check()
        self.assertEqual(0, result.returncode, result.stdout + result.stderr)
        self.assertNotIn("Budowanie", result.stdout)

    def test_stale_java_home_and_homebrew_guidance(self):
        self.valid_tools()
        self.tool("brew", "must not execute")
        self.tool("uname", "Darwin")
        result = self.run_check(JAVA_HOME=str(self.bin / "missing-jdk"))
        self.assertNotEqual(0, result.returncode)
        self.assertIn("JAVA_HOME musi wskazywac pelny JDK 21", result.stdout)
        self.assertIn("brew install openjdk@21 node@24 postgresql@18", result.stdout)


if __name__ == "__main__":
    unittest.main()
