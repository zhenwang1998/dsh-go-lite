"""The publisher dry-run must target the Lite repository and upload nothing."""

import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parent.parent
SCRIPT = ROOT / "tooling" / "release" / "scripts" / "publish-release.sh"


class ReleaseDryRunTest(unittest.TestCase):
    def test_dry_run_names_lite_target_and_uploads_nothing(self):
        with tempfile.TemporaryDirectory() as directory:
            tmp = Path(directory)
            apk = tmp / "dsh-go-0.0.0-arm64.apk"
            apk.write_bytes(b"dummy")
            digest = hashlib.sha256(apk.read_bytes()).hexdigest()
            (tmp / "SHA256SUMS").write_text(f"{digest}  {apk.name}\n", encoding="utf-8")
            (tmp / "update.json").write_text(json.dumps({
                "schema": 1,
                "version": "0.0.0+12345678",
                "assets": {"arm64": {"name": apk.name, "size": 5, "sha256": digest}},
            }), encoding="utf-8")
            changelog = tmp / "changelog.md"
            changelog.write_text("## 0.0.0\n### 中文\n本地夹具\n### English\nLocal fixture\n", encoding="utf-8")
            env = {
                "PATH": os.environ.get("PATH", ""),
                "HOME": os.environ.get("HOME", str(tmp)),
                "TMPDIR": str(tmp),
                "CHANGELOG": str(changelog),
                "DL_BASE_URL": "",
            }
            result = subprocess.run(
                ["bash", str(SCRIPT), str(tmp), "--github", "--dry-run", "--no-dl", "--no-latest", "--skip-verify"],
                capture_output=True, text=True, timeout=30, env=env, check=False,
            )
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertIn("GitHub zhenwang1998/dsh-go-lite v0.0.0", result.stdout)
            self.assertIn("--repo zhenwang1998/dsh-go-lite", result.stdout)
            self.assertIn("routes: github", result.stdout)
            self.assertIn("dry run: nothing is uploaded", result.stdout)
            self.assertNotIn("ccch1mneyyy/dsh-go", result.stdout + result.stderr)


if __name__ == "__main__":
    unittest.main()
