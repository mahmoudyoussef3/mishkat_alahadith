package com.mishkat_almasabih.app.dashboard

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.util.Log
import android.view.KeyEvent
import com.ryanheise.audioservice.MediaButtonReceiver

/**
 * "مشكاة اليوم" on the home screen: the next prayer counting down over the
 * day's times, the Quran — the recitation playing with its controls, or
 * today's wird — and the day's ayah and hadith, as many of them as its size
 * has room for.
 *
 * The app writes what it shows (see [DashboardSnapshotReader]) and asks it
 * to redraw. It also redraws itself as each prayer comes and at midnight,
 * so it stays true however long the app stays closed.
 */
class DashboardWidgetProvider : AppWidgetProvider() {
    companion object {
        private const val TAG = "DashboardWidget"
        private const val PREFIX = "com.mishkat_almasabih.app.dashboard."

        const val ACTION_MEDIA_TOGGLE = PREFIX + "MEDIA_TOGGLE"
        const val ACTION_MEDIA_NEXT = PREFIX + "MEDIA_NEXT"
        const val ACTION_MEDIA_PREVIOUS = PREFIX + "MEDIA_PREVIOUS"
        const val ACTION_SHOW_AYAH = PREFIX + "SHOW_AYAH"
        const val ACTION_SHOW_HADITH = PREFIX + "SHOW_HADITH"

        private const val ACTION_REFRESH = PREFIX + "REFRESH"
        private const val REFRESH_REQUEST_CODE = 41

        /** Per widget: which of the ayah and the hadith its tabbed card shows. */
        private const val STATE_PREFERENCES = "dashboard_widget_state"
        private const val SHOWS_HADITH_KEY = "shows_hadith_"
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        update(context, appWidgetManager, appWidgetIds)
    }

    /** Before Android 12, a resize picks another layout here. */
    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle?,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        update(context, appWidgetManager, intArrayOf(appWidgetId))
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            // A changed clock or time zone moves the prayers and the day, and
            // leaves the pending refresh at the old time.
            ACTION_REFRESH,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED -> updateAll(context)

            ACTION_MEDIA_TOGGLE -> sendMediaKey(context, KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE)
            ACTION_MEDIA_NEXT -> sendMediaKey(context, KeyEvent.KEYCODE_MEDIA_NEXT)
            ACTION_MEDIA_PREVIOUS -> sendMediaKey(context, KeyEvent.KEYCODE_MEDIA_PREVIOUS)

            ACTION_SHOW_AYAH, ACTION_SHOW_HADITH -> {
                val appWidgetId = intent.getIntExtra(
                    AppWidgetManager.EXTRA_APPWIDGET_ID,
                    AppWidgetManager.INVALID_APPWIDGET_ID,
                )
                if (appWidgetId == AppWidgetManager.INVALID_APPWIDGET_ID) return
                state(context).edit()
                    .putBoolean(SHOWS_HADITH_KEY + appWidgetId, intent.action == ACTION_SHOW_HADITH)
                    .apply()
                update(context, AppWidgetManager.getInstance(context), intArrayOf(appWidgetId))
            }
        }
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        super.onDeleted(context, appWidgetIds)
        state(context).edit().apply {
            for (appWidgetId in appWidgetIds) remove(SHOWS_HADITH_KEY + appWidgetId)
        }.apply()
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        alarmManager(context).cancel(refreshIntent(context))
    }

    private fun updateAll(context: Context) {
        val appWidgetManager = AppWidgetManager.getInstance(context)
        val appWidgetIds = appWidgetManager.getAppWidgetIds(
            ComponentName(context, DashboardWidgetProvider::class.java),
        )
        update(context, appWidgetManager, appWidgetIds)
    }

    private fun update(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        if (appWidgetIds.isEmpty()) return

        val snapshot = DashboardSnapshotReader.read(context)
        val state = state(context)
        for (appWidgetId in appWidgetIds) {
            try {
                val views = DashboardViews(
                    context = context,
                    appWidgetId = appWidgetId,
                    snapshot = snapshot,
                    showsHadith = state.getBoolean(SHOWS_HADITH_KEY + appWidgetId, false),
                ).build(appWidgetManager.getAppWidgetOptions(appWidgetId))
                appWidgetManager.updateAppWidget(appWidgetId, views)
            } catch (e: Exception) {
                Log.e(TAG, "Failed to update dashboard widget $appWidgetId", e)
            }
        }
        scheduleRefresh(context, snapshot.nextRefresh)
    }

    /**
     * Passes a control on to the recitation, as its notification's buttons
     * are, through audio_service's own receiver. Only while the process that
     * plays it is alive: one started for the tap has no player, and audio_
     * service would wake the app's whole engine for nothing. The widget is
     * then drawn again without the player, which has stopped.
     */
    private fun sendMediaKey(context: Context, keyCode: Int) {
        if (DashboardSnapshotReader.readNowPlaying(context) == null) {
            updateAll(context)
            return
        }
        context.sendBroadcast(
            Intent(context, MediaButtonReceiver::class.java).apply {
                action = Intent.ACTION_MEDIA_BUTTON
                putExtra(Intent.EXTRA_KEY_EVENT, KeyEvent(KeyEvent.ACTION_DOWN, keyCode))
            },
        )
    }

    /**
     * Wakes the widget as the next prayer comes or at midnight. RTC rather
     * than RTC_WAKEUP: nobody sees the widget while the screen is off, and a
     * due alarm is delivered as soon as it comes on. Exact when the app may
     * set exact alarms (it asks for prayer notifications), so the countdown
     * moves on to the next prayer the moment it reaches zero.
     */
    private fun scheduleRefresh(context: Context, atMillis: Long) {
        val alarmManager = alarmManager(context)
        val intent = refreshIntent(context)
        val triggerAt = atMillis + 1000
        val canBeExact = Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            alarmManager.canScheduleExactAlarms()
        try {
            if (canBeExact) {
                alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC, triggerAt, intent)
            } else {
                alarmManager.setAndAllowWhileIdle(AlarmManager.RTC, triggerAt, intent)
            }
        } catch (e: SecurityException) {
            alarmManager.setAndAllowWhileIdle(AlarmManager.RTC, triggerAt, intent)
        }
    }

    private fun refreshIntent(context: Context): PendingIntent =
        PendingIntent.getBroadcast(
            context,
            REFRESH_REQUEST_CODE,
            Intent(context, DashboardWidgetProvider::class.java).apply {
                action = ACTION_REFRESH
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

    private fun alarmManager(context: Context): AlarmManager =
        context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

    private fun state(context: Context) =
        context.getSharedPreferences(STATE_PREFERENCES, Context.MODE_PRIVATE)
}
