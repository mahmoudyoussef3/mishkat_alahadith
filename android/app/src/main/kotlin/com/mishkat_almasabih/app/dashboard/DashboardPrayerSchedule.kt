package com.mishkat_almasabih.app.dashboard

import java.util.Calendar
import java.util.TimeZone

/** The six times of the strip, in the order of the day. */
internal enum class PrayerKey {
    FAJR, SUNRISE, DHUHR, ASR, MAGHRIB, ISHA;

    /** The name `PrayerTimesHomeWidgetSync` writes this time's keys under. */
    val storageName: String get() = name.lowercase()
}

/** One day's six times, Fajr to Isha, in milliseconds since the epoch. */
internal data class PrayerDay(val times: List<Long>) {
    init {
        require(times.size == PrayerKey.entries.size) { "Expected ${PrayerKey.entries.size} times" }
    }
}

/** What the strip shows: a day's times, the next to come, and those gone. */
internal data class PrayerBoard(
    val times: List<Long>,
    val nextIndex: Int,
    val passed: List<Boolean>,
) {
    val next: PrayerKey get() = PrayerKey.entries[nextIndex]
    val nextMillis: Long get() = times[nextIndex]
}

/**
 * Which prayer times the dashboard shows, and when it must be drawn again.
 * Kept free of Android APIs so it can be covered by plain JVM unit tests.
 */
internal object DashboardPrayerSchedule {

    /**
     * The prayers to show at [now]: today's, or tomorrow's once Isha has
     * passed, so the strip always leads to the next one.
     *
     * [day] holds the times of the day starting at [savedDayStart] (local
     * midnight) and [nextDay] those of the day after, as the app writes them.
     * Times written on an earlier day — the app and its daily refresh have
     * not run since — are moved onto today by time of day: prayer times
     * drift by only a minute or two a day. Null before the app has written
     * any.
     */
    fun resolve(
        savedDayStart: Long,
        day: PrayerDay?,
        nextDay: PrayerDay?,
        now: Long,
        zone: TimeZone,
    ): PrayerBoard? {
        val latest = nextDay ?: day ?: return null
        val todayStart = startOfDay(now, zone)
        val tomorrowStart = addDays(todayStart, 1, zone)
        val (today, tomorrow) = when {
            day != null && savedDayStart == todayStart ->
                day to (nextDay ?: moveOnto(day, tomorrowStart, zone))
            nextDay != null && savedDayStart == addDays(todayStart, -1, zone) ->
                nextDay to moveOnto(nextDay, tomorrowStart, zone)
            else -> moveOnto(latest, todayStart, zone) to moveOnto(latest, tomorrowStart, zone)
        }

        val next = today.times.indexOfFirst { it > now }
        return if (next >= 0) {
            PrayerBoard(today.times, next, today.times.map { it <= now })
        } else {
            PrayerBoard(tomorrow.times, 0, List(tomorrow.times.size) { false })
        }
    }

    /**
     * When the dashboard must be drawn again: as the next prayer comes, to
     * move the strip on, or at midnight, for the new day's dates, ayah,
     * hadith and wird — whichever is first.
     */
    fun nextRefresh(board: PrayerBoard?, now: Long, zone: TimeZone): Long {
        val midnight = addDays(startOfDay(now, zone), 1, zone)
        return if (board == null) midnight else minOf(board.nextMillis, midnight)
    }

    fun startOfDay(millis: Long, zone: TimeZone): Long =
        Calendar.getInstance(zone).apply {
            timeInMillis = millis
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }.timeInMillis

    /** The midnight [days] after [dayStart]: by date, so DST cannot shift it. */
    fun addDays(dayStart: Long, days: Int, zone: TimeZone): Long =
        Calendar.getInstance(zone).apply {
            timeInMillis = dayStart
            add(Calendar.DAY_OF_YEAR, days)
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }.timeInMillis

    /** [day]'s times, at the same time of day on the day from [targetDayStart]. */
    private fun moveOnto(day: PrayerDay, targetDayStart: Long, zone: TimeZone) =
        PrayerDay(
            day.times.map { time ->
                val source = Calendar.getInstance(zone).apply { timeInMillis = time }
                Calendar.getInstance(zone).apply {
                    timeInMillis = targetDayStart
                    set(Calendar.HOUR_OF_DAY, source.get(Calendar.HOUR_OF_DAY))
                    set(Calendar.MINUTE, source.get(Calendar.MINUTE))
                    set(Calendar.SECOND, source.get(Calendar.SECOND))
                    set(Calendar.MILLISECOND, source.get(Calendar.MILLISECOND))
                }.timeInMillis
            },
        )
}
