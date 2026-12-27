package io.github.zhenwang1998.dsh_app.phone

import android.content.ContentUris
import android.content.Context
import android.provider.CalendarContract.Instances
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.ZoneOffset

/** One provider row, before tool-level truncation/serialization. */
internal data class CalendarEntry(
    val title: String,
    val start: Long,
    val end: Long,
    val allDay: Boolean,
)

/** The provider boundary so JVM tests can exercise permission and availability failures. */
internal interface CalendarSource {
    fun granted(): Boolean
    fun query(fromLocal: Long, toLocal: Long, fromUtc: Long, toUtc: Long): List<CalendarEntry>?
}

internal fun readCalendar(context: Context, from: LocalDate, to: LocalDate, zone: ZoneId): SysResult =
    readCalendar(AndroidCalendarSource(context), from, to, zone) {
        runCatching { PhoneRegistry.calendarPermissionRequest?.invoke() == true }.getOrDefault(false)
    }

internal fun readCalendar(source: CalendarSource, from: LocalDate, to: LocalDate, zone: ZoneId,
                          requestPermission: () -> Boolean = { false }): SysResult {
    if (!source.granted()) return calendarPermissionRequired(requestPermission())
    val fromLocal = from.atStartOfDay(zone).toInstant().toEpochMilli()
    val toLocal = to.atStartOfDay(zone).toInstant().toEpochMilli()
    val fromUtc = from.atStartOfDay(ZoneOffset.UTC).toInstant().toEpochMilli()
    val toUtc = to.atStartOfDay(ZoneOffset.UTC).toInstant().toEpochMilli()
    return try {
        val rows = source.query(fromLocal, toLocal, fromUtc, toUtc) ?: return calendarUnavailable()
        val items = mutableListOf<Map<String, Any?>>()
        var more = false
        for (row in rows) {
            // An event ending exactly at midnight belongs to the preceding day.
            if (!row.allDay && row.end == fromLocal && row.start < fromLocal) continue
            if (items.size == 50) {
                more = true
                break
            }
            items += mapOf(
                "title" to row.title.take(200),
                "start" to calendarTime(row.start, row.allDay, zone),
                "end" to calendarTime(row.end, row.allDay, zone),
                "allDay" to row.allDay,
            )
        }
        SysResult(true, Json.write(mapOf(
            "status" to "verified",
            "startDate" to from.toString(),
            "endDateExclusive" to to.toString(),
            "timeZone" to zone.id,
            "events" to items,
            "truncated" to more,
        )))
    } catch (_: SecurityException) {
        calendarPermissionRequired()
    } catch (_: IllegalArgumentException) {
        calendarUnavailable()
    }
}

private class AndroidCalendarSource(private val context: Context) : CalendarSource {
    override fun granted(): Boolean = CalendarPermission.granted(context)

    override fun query(fromLocal: Long, toLocal: Long, fromUtc: Long, toUtc: Long): List<CalendarEntry>? {
        val uri = Instances.CONTENT_URI.buildUpon().apply {
            ContentUris.appendId(this, minOf(fromLocal, fromUtc))
            ContentUris.appendId(this, maxOf(toLocal, toUtc))
        }.build()
        val columns = arrayOf(Instances.TITLE, Instances.BEGIN, Instances.END, Instances.ALL_DAY)
        val visibleRange = "${Instances.VISIBLE}=1 AND (" +
            "(${Instances.ALL_DAY}=0 AND ${Instances.END}>=? AND ${Instances.BEGIN}<?) OR " +
            "(${Instances.ALL_DAY}=1 AND ${Instances.END}>? AND ${Instances.BEGIN}<?))"
        val bounds = arrayOf(fromLocal.toString(), toLocal.toString(), fromUtc.toString(), toUtc.toString())
        val cursor = context.contentResolver.query(uri, columns, visibleRange, bounds, "${Instances.BEGIN} ASC")
            ?: return null
        return cursor.use {
            val rows = mutableListOf<CalendarEntry>()
            while (it.moveToNext()) {
                rows += CalendarEntry(
                    title = it.getString(0).orEmpty(),
                    start = it.getLong(1),
                    end = it.getLong(2),
                    allDay = it.getInt(3) != 0,
                )
            }
            rows
        }
    }
}

private fun calendarTime(millis: Long, allDay: Boolean, zone: ZoneId): String =
    if (allDay) Instant.ofEpochMilli(millis).atZone(ZoneOffset.UTC).toLocalDate().toString()
    else Instant.ofEpochMilli(millis).atZone(zone).toOffsetDateTime().toString()

private fun calendarPermissionRequired(requested: Boolean = false) = SysResult(false,
    if (requested) "CALENDAR_PERMISSION_REQUIRED：已向前台请求读取日历权限；允许后请重试。也可在 Android 应用权限中允许日历访问。"
    else "CALENDAR_PERMISSION_REQUIRED：请在打开手机操控页面（设置 → 手机操控）后重试，或从 Android 应用权限中允许日历访问。") // l10n:keep agent tool result

private fun calendarUnavailable() = SysResult(false,
    "CALENDAR_UNAVAILABLE：没有可读取的 Android 日历提供程序。") // l10n:keep agent tool result
