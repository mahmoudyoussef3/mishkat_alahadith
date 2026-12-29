package com.mishkat_almasabih.app.dashboard

import android.content.Context
import android.content.SharedPreferences
import android.icu.util.IslamicCalendar
import android.icu.util.ULocale
import android.os.Process
import android.util.Log
import com.mishkat_almasabih.app.DailyAyahWidgetData
import com.mishkat_almasabih.app.WidgetDates
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONException
import org.json.JSONObject
import java.util.Calendar
import java.util.TimeZone

internal data class HadithOfTheDay(
    val text: String,
    val attribution: String?,
    val grade: String?,
)

/** A recitation of the Quran on the app's player, playing or paused. */
internal data class NowPlaying(
    /** "hub" or "mushaf": where it was started, so a tap opens its screen. */
    val source: String,
    val title: String,
    val subtitle: String?,
    val playing: Boolean,
)

/** Everything the dashboard shows, as it stands at [now]. */
internal data class DashboardSnapshot(
    val now: Long,
    val hijriDate: String,
    val gregorianDate: String,
    val prayers: PrayerBoard?,
    val ayah: DailyAyahWidgetData.Entry?,
    val hadith: HadithOfTheDay?,
    val wird: WirdToday,
    val nowPlaying: NowPlaying?,
    /** When it must be drawn again for what it shows to stay true. */
    val nextRefresh: Long,
)

/**
 * Reads what the app writes for its home screen widgets. The prayer times,
 * daily ayah and daily hadith are those their own widgets show; the wird and
 * the recitation playing are written for the dashboard alone.
 */
internal object DashboardSnapshotReader {
    private const val TAG = "DashboardWidget"

    /** Written by `PrayerTimesHomeWidgetSync` in Dart. */
    private const val PRAYER_DAY_KEY = "prayer_widget_day_millis"
    private const val TODAY_PREFIX = "prayer"
    private const val TOMORROW_PREFIX = "prayer_tomorrow"

    /** Written by `DailyHadithLocalDataSource` in Dart. */
    private const val HADITH_TEXT_KEY = "hadith_text"
    private const val HADITH_ATTRIBUTION_KEY = "hadith_attribution"
    private const val HADITH_GRADE_KEY = "hadith_grade"

    /** Written by `DashboardWidgetDataSource` in Dart. */
    private const val WIRD_KEY = "dashboard_wird"
    private const val NOW_PLAYING_KEY = "dashboard_now_playing"

    fun read(context: Context, now: Long = System.currentTimeMillis()): DashboardSnapshot {
        val data = HomeWidgetPlugin.getData(context)
        val zone = TimeZone.getDefault()
        val savedDayStart = data.getLong(PRAYER_DAY_KEY, 0L)
        val prayers = DashboardPrayerSchedule.resolve(
            savedDayStart = savedDayStart,
            day = prayerDay(data, TODAY_PREFIX),
            nextDay = prayerDay(data, TOMORROW_PREFIX),
            now = now,
            zone = zone,
        )
        val datesPrefix = datesPrefix(savedDayStart, now, zone)
        val today = WidgetDates.epochDay(Calendar.getInstance(zone).apply { timeInMillis = now })

        return DashboardSnapshot(
            now = now,
            hijriDate = datesPrefix?.let { data.getString("${it}_hijri_date", null) }
                ?: hijriDate(now, zone),
            gregorianDate = datesPrefix?.let { data.getString("${it}_gregorian_date", null) }
                ?: ArabicFormat.gregorianDate(now, zone),
            prayers = prayers,
            ayah = DailyAyahWidgetData.todaysEntry(context),
            hadith = hadith(data),
            wird = DashboardWird.today(wirdRecord(data.getString(WIRD_KEY, null)), today),
            nowPlaying = nowPlaying(data),
            nextRefresh = DashboardPrayerSchedule.nextRefresh(prayers, now, zone),
        )
    }

    /** The recitation playing, for a control on the dashboard to act on. */
    fun readNowPlaying(context: Context): NowPlaying? =
        nowPlaying(HomeWidgetPlugin.getData(context))

    private fun prayerDay(data: SharedPreferences, prefix: String): PrayerDay? {
        val times = PrayerKey.entries.map {
            data.getLong("${prefix}_${it.storageName}_millis", 0L)
        }
        return if (times.any { it <= 0L }) null else PrayerDay(times)
    }

    /**
     * Which of the dates the app wrote is today's: those of the day it wrote
     * on, or those of the day after when that is today. Null when neither
     * is, and the dates are worked out here instead.
     */
    private fun datesPrefix(savedDayStart: Long, now: Long, zone: TimeZone): String? {
        val todayStart = DashboardPrayerSchedule.startOfDay(now, zone)
        return when (savedDayStart) {
            todayStart -> TODAY_PREFIX
            DashboardPrayerSchedule.addDays(todayStart, -1, zone) -> TOMORROW_PREFIX
            else -> null
        }
    }

    /** By Umm al-Qura, the calendar the app's `hijri` package follows. */
    private fun hijriDate(now: Long, zone: TimeZone): String {
        val calendar = IslamicCalendar(
            android.icu.util.TimeZone.getTimeZone(zone.id),
            ULocale("ar"),
        ).apply {
            calculationType = IslamicCalendar.CalculationType.ISLAMIC_UMALQURA
            timeInMillis = now
        }
        return ArabicFormat.hijriDate(
            day = calendar.get(android.icu.util.Calendar.DAY_OF_MONTH),
            monthIndex = calendar.get(android.icu.util.Calendar.MONTH),
            year = calendar.get(android.icu.util.Calendar.YEAR),
        )
    }

    private fun hadith(data: SharedPreferences): HadithOfTheDay? {
        val text = data.getString(HADITH_TEXT_KEY, null)?.takeIf { it.isNotBlank() }
            ?: return null
        return HadithOfTheDay(
            text = text,
            attribution = data.getString(HADITH_ATTRIBUTION_KEY, null)?.takeIf { it.isNotBlank() },
            grade = data.getString(HADITH_GRADE_KEY, null)?.takeIf { it.isNotBlank() },
        )
    }

    private fun wirdRecord(raw: String?): WirdRecord? {
        raw ?: return null
        return try {
            val json = JSONObject(raw)
            WirdRecord(
                epochDay = json.getLong("day"),
                listenedMinutes = json.getInt("listenedMinutes"),
                pagesRead = json.getInt("pagesRead"),
                goalMinutes = json.getInt("goalMinutes"),
                goalPages = json.getInt("goalPages"),
                streak = json.getInt("streak"),
                streakLabel = json.getString("streakLabel"),
            )
        } catch (e: JSONException) {
            Log.e(TAG, "Unreadable wird widget data", e)
            null
        }
    }

    /**
     * Null unless written by this very process: the player lives in it, so
     * a record left by one that has since ended describes nothing playing.
     */
    private fun nowPlaying(data: SharedPreferences): NowPlaying? {
        val raw = data.getString(NOW_PLAYING_KEY, null) ?: return null
        return try {
            val json = JSONObject(raw)
            if (json.getInt("pid") != Process.myPid()) return null
            NowPlaying(
                source = json.getString("source"),
                title = json.getString("title"),
                subtitle = json.optString("subtitle").takeIf { it.isNotBlank() },
                playing = json.getBoolean("playing"),
            )
        } catch (e: JSONException) {
            Log.e(TAG, "Unreadable now playing widget data", e)
            null
        }
    }
}
