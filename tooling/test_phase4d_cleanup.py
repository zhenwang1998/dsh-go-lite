"""Static guards for the Phase 4D dead-companion cleanup."""

from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parent.parent
A11Y = ROOT / "app" / "android" / "app" / "src" / "main" / "kotlin" / "io" / "github" / "zhenwang1998" / "dsh_app" / "phone" / "a11y"
PET = ROOT / "app" / "android" / "app" / "src" / "main" / "kotlin" / "io" / "github" / "zhenwang1998" / "dsh_app" / "pet"


class CompanionCleanupTest(unittest.TestCase):
    def test_dead_companion_sampler_is_gone(self):
        source = "\n".join(path.read_text(encoding="utf-8") for path in A11Y.glob("*.kt"))
        for symbol in ("CompanionScreenSampler", "CompanionScreenChange", "companionScreens", "companionScreenSample"):
            self.assertNotIn(symbol, source)

    def test_shared_screen_grid_is_still_used(self):
        shooter = (A11Y / "ScreenShooter.kt").read_text(encoding="utf-8")
        self.assertIn("ScreenGrid.grid(bitmap)", shooter)
        self.assertTrue((A11Y / "ScreenGrid.kt").exists())

    def test_companion_ui_branches_are_gone(self):
        ask = (PET / "AskBar.kt").read_text(encoding="utf-8")
        overlay = (PET / "OverlayViews.kt").read_text(encoding="utf-8")
        self.assertNotIn("private val companion: Boolean", ask)
        self.assertNotIn("showsCompanionLine", overlay)
        self.assertNotIn('kind == "companion"', overlay)
        self.assertNotIn("COMPANION_LINES", overlay)

    def test_f038_f044_files_remain(self):
        for path in ("PetOverlay.kt", "PetOverlayService.kt", "PetOverlayPlugin.kt", "PetView.kt", "AskBar.kt", "OverlayViews.kt"):
            self.assertTrue((PET / path).exists(), path)
        self.assertTrue((A11Y / "PhoneA11yService.kt").exists())
        self.assertTrue((A11Y / "ScreenShooter.kt").exists())
        self.assertTrue((A11Y / "MainScreenDriver.kt").exists())
        self.assertTrue((ROOT / "runtime" / "patches" / "companion").is_dir())


if __name__ == "__main__":
    unittest.main()
