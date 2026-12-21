"""Static guards for the Android release-signing policy.

Gradle is not available in every audit environment; the real fail-closed
behavior is additionally exercised by the Android CI job with a release task
and no key.properties. These tests keep the checked-in policy from regressing
to the old debug-key fallback and cover the missing-field cases by contract.
"""

from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parent.parent
BUILD = ROOT / "app" / "android" / "app" / "build.gradle.kts"


class ReleaseSigningPolicyTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = BUILD.read_text(encoding="utf-8")

    def test_required_release_properties_are_all_checked(self):
        for field in ("storeFile", "keyAlias", "storePassword", "keyPassword"):
            self.assertIn(f'"{field}"', self.source)
        self.assertIn('file(keyProps.getProperty("storeFile")).exists()', self.source)
        self.assertIn("val hasWholeReleaseKey", self.source)

    def test_release_signing_config_is_only_created_when_complete(self):
        block = self.source[self.source.index("signingConfigs {"):self.source.index("buildTypes {")]
        self.assertRegex(block, r"if \(hasWholeReleaseKey\) \{\s*create\(\"release\"\)")

    def test_release_build_type_never_uses_debug_signing(self):
        release = self.source[self.source.index("        release {"):]
        release = release[:release.index("    }\n}", 0)] if "    }\n}" in release else release
        self.assertNotIn('getByName("debug")', release)
        self.assertIn("if (hasWholeReleaseKey) signingConfigs.getByName(\"release\") else null", release)

    def test_release_task_graph_fails_closed_with_clear_error(self):
        self.assertIn("gradle.taskGraph.whenReady", self.source)
        self.assertIn('it.name.contains("Release")', self.source)
        self.assertIn("GradleException", self.source)
        self.assertIn("Release signing is not configured", self.source)
        self.assertIn("Release builds never fall back to the debug signing key", self.source)

    def test_debug_build_does_not_require_the_release_key(self):
        debug = self.source[self.source.index("        debug {"):self.source.index("        release {")]
        self.assertIn("if (hasWholeReleaseKey)", debug)
        self.assertNotIn("GradleException", debug)

    def test_no_legacy_debug_fallback_remains(self):
        self.assertNotIn('if (keyProps.isEmpty) "debug"', self.source)
        self.assertNotIn('signingConfigs.getByName("debug")', self.source)


if __name__ == "__main__":
    unittest.main()
