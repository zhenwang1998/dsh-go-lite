"""Phase 4E product-identity and release-readiness static guards."""

from pathlib import Path
import re
import unittest
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parent.parent
ANDROID = ROOT / "app" / "android"
MAIN = ANDROID / "app" / "src" / "main"
RES = MAIN / "res"
LIB = ROOT / "app" / "lib"


class ProductIdentityTest(unittest.TestCase):
    def test_android_application_label_is_dsh_go_lite(self):
        build = (ANDROID / "app" / "build.gradle.kts").read_text(encoding="utf-8")
        self.assertIn('manifestPlaceholders["appLabel"]', build)
        self.assertIn('else -> "DSH Go Lite"', build)
        self.assertIn('sideBuild -> "DSH Go Lite 测试"', build)
        self.assertIn('applicationId = "io.github.zhenwang1998.dsh_app"', build)
        manifest = (MAIN / "AndroidManifest.xml").read_text(encoding="utf-8")
        self.assertIn('android:label="${appLabel}"', manifest)
        self.assertIn('android:icon="@mipmap/ic_launcher"', manifest)
        self.assertIn('android:roundIcon="@mipmap/ic_launcher_round"', manifest)

    def test_native_and_flutter_central_names(self):
        strings = (MAIN / "kotlin" / "io" / "github" / "zhenwang1998" / "dsh_app" / "i18n" / "AppStrings.kt").read_text(encoding="utf-8")
        self.assertIn('const val APP_NAME = "DSH Go Lite"', strings)
        app_info = (LIB / "state" / "app_info.dart").read_text(encoding="utf-8")
        self.assertIn("static const name = 'DSH Go Lite';", app_info)
        self.assertIn("static const wordmark = 'DSH';", app_info)
        pubspec = (ROOT / "app" / "pubspec.yaml").read_text(encoding="utf-8")
        self.assertIn('description: "DSH Go Lite — Android Native AI Agent Client"', pubspec)

    def test_visible_android_resources_do_not_use_old_label(self):
        for path in RES.rglob("*.xml"):
            text = path.read_text(encoding="utf-8")
            if path.name == "dsh_file_paths.xml":
                continue  # legacy filesystem path comment
            self.assertNotRegex(text, r"DSH Go(?! Lite)", str(path))
            self.assertNotIn("DSH-Go", text, str(path))

    def test_splash_uses_canonical_name(self):
        launch = (LIB / "ui" / "launch" / "whale_painter.dart").read_text(encoding="utf-8")
        overlay = (LIB / "ui" / "launch" / "launch_overlay.dart").read_text(encoding="utf-8")
        self.assertIn("AppInfo.name", launch)
        self.assertIn("AppInfo.name", overlay)

    def test_adaptive_launcher_resources_are_complete(self):
        adaptive = ET.parse(RES / "mipmap-anydpi-v26" / "ic_launcher.xml").getroot()
        tags = {child.tag.split('}')[-1] for child in adaptive}
        self.assertTrue({"background", "foreground", "monochrome"} <= tags, tags)
        for name in ("ic_launcher_background.xml", "ic_launcher_monochrome.xml"):
            self.assertTrue((RES / "drawable" / name).is_file(), name)
        for density in ("mdpi", "hdpi", "xhdpi", "xxhdpi", "xxxhdpi"):
            for name in ("ic_launcher.png", "ic_launcher_round.png", "ic_launcher_foreground.png"):
                self.assertTrue((RES / f"mipmap-{density}" / name).is_file(), f"{density}/{name}")

    def test_update_identity_is_anonymous_and_canonical(self):
        config = (LIB / "update" / "update_config.dart").read_text(encoding="utf-8")
        generated = (LIB / "update" / "lite_release.g.dart").read_text(encoding="utf-8")
        self.assertIn("const liteReleaseSlug = 'zhenwang1998/dsh-go-lite';", generated)
        self.assertIn("const updateRepo = liteReleaseSlug;", config)
        self.assertIn("https://api.github.com/repos/$updateRepo/releases/latest", config)
        self.assertNotIn("Authorization", config)
        self.assertNotIn("access_token", config)
        self.assertNotIn("dl.chimneys.ai/update.json", config)


if __name__ == "__main__":
    unittest.main()
