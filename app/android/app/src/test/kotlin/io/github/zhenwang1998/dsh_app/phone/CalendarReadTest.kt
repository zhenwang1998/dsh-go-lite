package io.github.zhenwang1998.dsh_app.phone

import java.time.LocalDate
import java.time.ZoneId
import java.time.ZoneOffset
import org.junit.Assert.*
import org.junit.Test

class CalendarReadTest {
    private val zone = ZoneId.of("UTC")
    private val from = LocalDate.of(2026, 12, 1)
    private val to = LocalDate.of(2026, 12, 8)

    private class Source(
        var allowed: Boolean = true,
        var rows: List<CalendarEntry>? = emptyList(),
        var fail: RuntimeException? = null,
    ) : CalendarSource {
        override fun granted() = allowed
        override fun query(fromLocal: Long, toLocal: Long, fromUtc: Long, toUtc: Long): List<CalendarEntry>? {
            fail?.let { throw it }
            return rows
        }
    }

    @Test fun grantedCalendarReturnsEvents() {
        val start = from.atStartOfDay(zone).toInstant().toEpochMilli() + 3_600_000
        val result = readCalendar(Source(rows = listOf(CalendarEntry("Standup", start, start + 1_800_000, false))), from, to, zone)
        assertTrue(result.ok)
        val body = Json.parse(result.message) as Map<*, *>
        assertEquals("verified", body["status"])
        assertEquals(1, (body["events"] as List<*>).size)
    }

    @Test fun missingPermissionReturnsActionableErrorNotAnEmptyCalendar() {
        val result = readCalendar(Source(allowed = false), from, to, zone)
        assertFalse(result.ok)
        assertTrue(result.message.contains("CALENDAR_PERMISSION_REQUIRED"))
        assertTrue(result.message.contains("设置 → 手机操控"))
        assertFalse(result.message.contains("系统数字助理"))
        assertFalse(result.message.contains("\"events\""))
    }

    @Test fun foregroundRequestIsReportedAndBackgroundFailureIsActionable() {
        val foreground = readCalendar(Source(allowed = false), from, to, zone) { true }
        assertTrue(foreground.message.contains("已向前台请求读取日历权限"))
        val background = readCalendar(Source(allowed = false), from, to, zone) { false }
        assertTrue(background.message.contains("打开手机操控页面"))
        assertFalse(background.message.contains("已向前台请求"))
    }

    @Test fun providerUnavailableIsNotReportedAsPermissionOrEmpty() {
        val result = readCalendar(Source(rows = null), from, to, zone)
        assertFalse(result.ok)
        assertTrue(result.message.contains("CALENDAR_UNAVAILABLE"))
    }

    @Test fun permissionRevokedAfterAuthorizationFailsTheNextRead() {
        val source = Source(rows = listOf(CalendarEntry("Standup", 0, 1, false)))
        assertTrue(readCalendar(source, from, to, zone).ok)
        source.allowed = false
        val result = readCalendar(source, from, to, zone)
        assertFalse(result.ok)
        assertTrue(result.message.contains("CALENDAR_PERMISSION_REQUIRED"))
    }

    @Test fun providerSecurityExceptionIsRenderedAsPermissionError() {
        val result = readCalendar(Source(fail = SecurityException("revoked")), from, to, zone)
        assertFalse(result.ok)
        assertTrue(result.message.contains("CALENDAR_PERMISSION_REQUIRED"))
    }

    @Test fun invalidProviderRangeIsRenderedAsUnavailable() {
        val result = readCalendar(Source(fail = IllegalArgumentException("bad range")), from, to, zone)
        assertFalse(result.ok)
        assertTrue(result.message.contains("CALENDAR_UNAVAILABLE"))
    }

    @Test fun permissionStatesCoverRequestDenialAndPermanentDenial() {
        assertEquals("granted", CalendarPermission.state(true, false, null, true))
        assertEquals("notRequested", CalendarPermission.state(false, false, null, true))
        assertEquals("denied", CalendarPermission.state(false, true, true, true))
        assertEquals("permanentlyDenied", CalendarPermission.state(false, true, false, true))
        assertEquals("foregroundRequired", CalendarPermission.state(false, true, true, false))
    }
}
