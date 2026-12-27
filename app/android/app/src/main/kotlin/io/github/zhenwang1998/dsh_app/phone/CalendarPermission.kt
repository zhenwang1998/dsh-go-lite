package io.github.zhenwang1998.dsh_app.phone

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager

/**
 * READ_CALENDAR is optional to the app but required by the phone-control
 * calendar_list tool. Request it only from an attached foreground Activity;
 * a background tool call must return a clear foreground-required result
 * instead of silently doing nothing.
 */
internal object CalendarPermission {
    const val READ = Manifest.permission.READ_CALENDAR
    const val PREFS = "dsh_phone_calendar"
    const val REQUESTED = "read_calendar_requested"

    fun granted(context: Context): Boolean =
        context.checkSelfPermission(READ) == PackageManager.PERMISSION_GRANTED

    fun requested(context: Context): Boolean =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean(REQUESTED, false)

    fun markRequested(context: Context) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean(REQUESTED, true).apply()
    }

    /** Pure state transition, shared by the plugin and JVM tests. */
    fun state(granted: Boolean, requested: Boolean, rationale: Boolean?, activityAvailable: Boolean): String = when {
        granted -> "granted"
        !requested -> "notRequested"
        !activityAvailable -> "foregroundRequired"
        rationale == true -> "denied"
        else -> "permanentlyDenied"
    }

    fun status(context: Context, activity: Activity?): Map<String, Any?> {
        val granted = granted(context)
        val requested = requested(context)
        val activityAvailable = activity != null
        val rationale = activity?.takeIf { !granted }?.let {
            it.shouldShowRequestPermissionRationale(READ)
        }
        val state = state(granted, requested, rationale, activityAvailable)
        return linkedMapOf(
            "granted" to granted,
            "requested" to requested,
            "status" to state,
            "canRequest" to (state == "notRequested" || state == "denied"),
            "foregroundRequired" to (state == "foregroundRequired"),
            "permanentlyDenied" to (state == "permanentlyDenied"),
        )
    }
}
