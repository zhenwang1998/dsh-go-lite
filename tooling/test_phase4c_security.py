"""Static guards for the Phase 4C phone-control authorization boundary."""

from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parent.parent
PHONE = ROOT / "app" / "android" / "app" / "src" / "main" / "kotlin" / "io" / "github" / "zhenwang1998" / "dsh_app" / "phone"


class PhoneAuthorizationSourceTest(unittest.TestCase):
    def test_companion_session_bypass_symbols_are_gone(self):
        forbidden = (
            "setCompanionSessions",
            "CompanionEngineSessions",
            "companionPhoneCall",
            "endCompanionPhoneRun",
            "companionAdmission",
            "CompanionDomain",
        )
        for path in PHONE.rglob("*.kt"):
            text = path.read_text(encoding="utf-8")
            for symbol in forbidden:
                self.assertNotIn(symbol, text, f"{symbol} in {path}")

    def test_calendar_permission_is_foreground_scoped_and_actionable(self):
        plugin = (PHONE / "PhonePlugin.kt").read_text(encoding="utf-8")
        self.assertIn("calendarPermissionStatus", plugin)
        self.assertIn("requestCalendarPermission", plugin)
        self.assertIn("foregroundRequired", plugin)
        self.assertIn("requestFailed", plugin)
        self.assertIn("calendarPermissionLock", plugin)
        self.assertNotIn("系统数字助理", (PHONE / "CalendarRead.kt").read_text(encoding="utf-8"))

    def test_diagnostic_screen_reads_check_master_switch(self):
        control = (PHONE / "PhoneControl.kt").read_text(encoding="utf-8")
        self.assertIn('if (!isEnabled()) return mapOf("ok" to false', control)
        self.assertIn('if (!isEnabled()) return PhoneTraceSelfCheck.refused("unavailable")', control)

    def test_calendar_request_only_uses_read_permission(self):
        plugin = (PHONE / "PhonePlugin.kt").read_text(encoding="utf-8")
        self.assertIn("arrayOf(CalendarPermission.READ)", plugin)
        self.assertNotIn("WRITE_CALENDAR", plugin)


if __name__ == "__main__":
    unittest.main()
