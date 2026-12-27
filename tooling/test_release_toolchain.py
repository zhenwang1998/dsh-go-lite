"""Release toolchain versions are explicit and wired into CI/README."""

import json
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parent.parent
CONFIG = json.loads((ROOT / "tooling/release-toolchain.json").read_text(encoding="utf-8"))


class ReleaseToolchainTest(unittest.TestCase):
    def test_pinned_versions_match_the_repository(self):
        self.assertEqual(CONFIG["flutter"], "3.47.7")
        self.assertEqual(CONFIG["gradle"], "9.3.1")
        self.assertEqual(CONFIG["jdk"], "17")
        self.assertEqual(CONFIG["compileSdk"], 36)
        self.assertEqual(CONFIG["buildTools"], "36.0.0")
        self.assertEqual(CONFIG["ndk"], "28.2.13676358")
        self.assertEqual(CONFIG["cmake"], "3.22.1")
        self.assertEqual(CONFIG["applicationId"], "io.github.zhenwang1998.dsh_app")

    def test_gradle_wrapper_pins_the_distribution_and_checksum(self):
        properties = (ROOT / "app/android/gradle/wrapper/gradle-wrapper.properties").read_text(encoding="utf-8")
        self.assertIn("gradle-9.3.1-all.zip", properties)
        self.assertIn("distributionSha256Sum=17f277867f6914d61b1aa02efab1ba7bb439ad652ca485cd8ca6842fccec6e43", properties)

    def test_workflows_verify_the_same_toolchain(self):
        ci = (ROOT / ".github/workflows/ci.yml").read_text(encoding="utf-8")
        release = (ROOT / ".github/workflows/release-apk.yml").read_text(encoding="utf-8")
        self.assertIn("check_release_toolchain.py --skip-android-sdk", ci)
        self.assertIn("check_release_toolchain.py", release)
        self.assertIn("check_release_signing_gradle.sh", ci)

    def test_readme_lists_the_pinned_versions(self):
        for name in ("README.md", "README.zh-CN.md"):
            text = (ROOT / name).read_text(encoding="utf-8")
            for value in ("3.47.7", "9.3.1", "36.0.0", "28.2.13676358", "3.22.1"):
                self.assertIn(value, text, name)


if __name__ == "__main__":
    unittest.main()
