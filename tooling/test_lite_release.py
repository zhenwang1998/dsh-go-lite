"""The Lite release identity must have one source and no upstream fallback."""

import json
from pathlib import Path
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tooling"))

import release_assets  # noqa: E402
from lite_release import load  # noqa: E402


class LiteReleaseIdentityTest(unittest.TestCase):
    def test_generated_dart_is_current(self):
        result = subprocess.run(
            [sys.executable, str(ROOT / "tooling" / "lite_release.py"), "--check"],
            capture_output=True, text=True, timeout=15, check=False,
        )
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_release_tooling_uses_the_lite_repository(self):
        config = load()
        self.assertEqual(config["owner"], "zhenwang1998")
        self.assertEqual(config["repo"], "dsh-go-lite")
        self.assertEqual(release_assets.REPO, "zhenwang1998/dsh-go-lite")
        self.assertEqual(release_assets.CHANNEL_TITLE["release"], "DSH Go Lite")

    def test_app_update_config_uses_generated_identity_and_no_legacy_default(self):
        text = (ROOT / "app" / "lib" / "update" / "update_config.dart").read_text(encoding="utf-8")
        self.assertIn("import 'lite_release.g.dart';", text)
        self.assertIn("const updateRepo = liteReleaseSlug;", text)
        self.assertIn("const updateDownloadOrigin = liteReleaseDownloadOrigin;", text)
        self.assertNotIn("ccch1mneyyy/dsh-Go", text)
        self.assertNotIn("const updateDownloadOrigin = 'https://dl.chimneys.ai'", text)

    def test_publish_script_reads_the_same_identity(self):
        text = (ROOT / "tooling" / "release" / "scripts" / "publish-release.sh").read_text(encoding="utf-8")
        self.assertIn("python3 -I ../lite_release.py --repo", text)
        self.assertNotIn("REPO=zhenwang1998/dsh-go-lite", text)
        self.assertNotIn("ccch1mneyyy/dsh-Go", text)

    def test_legacy_feed_is_not_a_default_configuration(self):
        wrangler = (ROOT / "tooling" / "release" / "wrangler.jsonc").read_text(encoding="utf-8")
        self.assertNotIn("https://dl.chimneys.ai", wrangler)
        self.assertNotIn('"DL_BASE_URL"', wrangler)
        config = json.loads((ROOT / "tooling" / "lite_release.json").read_text(encoding="utf-8"))
        self.assertEqual(config["downloadOrigin"], "")
        self.assertEqual(config["feedUrl"], "")
        source = (ROOT / "app" / "lib" / "update" / "update_config.dart").read_text(encoding="utf-8")
        self.assertNotIn("https://dl.chimneys.ai/update.json", source)

    def test_generated_urls_are_lite(self):
        generated = (ROOT / "app" / "lib" / "update" / "lite_release.g.dart").read_text(encoding="utf-8")
        self.assertIn("'zhenwang1998'", generated)
        self.assertIn("'dsh-go-lite'", generated)
        self.assertIn("'zhenwang1998/dsh-go-lite'", generated)
        self.assertNotIn("ccch1mneyyy/dsh-go", generated)


if __name__ == "__main__":
    unittest.main()
