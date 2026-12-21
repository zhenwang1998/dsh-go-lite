"""The documented Android build command must match build-apk.sh."""

from pathlib import Path
import subprocess
import unittest

ROOT = Path(__file__).resolve().parent.parent
DOCS = (
    "README.md",
    "README.zh-CN.md",
    "docs/CLEANUP_BASELINE.md",
    "docs/IOS_REMOVAL_CANDIDATES.md",
    "docs/DSH_CORE_PROTECTION.md",
)


class BuildInstructionTest(unittest.TestCase):
    def test_removed_companion_flag_is_not_documented(self):
        for name in DOCS:
            text = (ROOT / name).read_text(encoding="utf-8")
            self.assertNotIn("--no-companion", text, name)

    def test_readme_uses_the_current_build_command_and_signing_rule(self):
        for name in ("README.md", "README.zh-CN.md"):
            text = (ROOT / name).read_text(encoding="utf-8")
            self.assertIn("tooling/build-apk.sh -f arm64", text, name)
            self.assertIn("key.properties", text, name)

    def test_help_prints_only_help_text(self):
        result = subprocess.run(
            ["bash", str(ROOT / "tooling" / "build-apk.sh"), "--help"],
            capture_output=True, text=True, timeout=15, check=False,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("--dry-run", result.stdout)
        self.assertNotIn("set -euo pipefail", result.stdout)


if __name__ == "__main__":
    unittest.main()
