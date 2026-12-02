package com.mishkat_almasabih.app.dashboard

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test
import java.util.Calendar
import java.util.TimeZone

class DashboardPrayerScheduleTest {
    private val zone: TimeZone = TimeZone.getTimeZone("Africa/Cairo")

    private fun at(year: Int, month: Int, day: Int, hour: Int = 0, minute: Int = 0): Long =
        Calendar.getInstance(zone).apply {
            clear()
            set(year, month - 1, day, hour, minute)
        }.timeInMillis

    /** Fajr 04:30, sunrise 06:00, Dhuhr 12:00, Asr 15:15, Maghrib 17:45, Isha 19:00. */
    private fun dayOf(year: Int, month: Int, day: Int) = PrayerDay(
        listOf(
            at(year, month, day, 4, 30),
            at(year, month, day, 6, 0),
            at(year, month, day, 12, 0),
            at(year, month, day, 15, 15),
            at(year, month, day, 17, 45),
            at(year, month, day, 19, 0),
        ),
    )

    private val today = dayOf(2026, 12, 1)
    private val tomorrow = dayOf(2026, 12, 2)
    private val todayStart = at(2026, 12, 1)

    @Test
    fun `before Asr, Asr is next and the morning prayers are gone`() {
        val board = DashboardPrayerSchedule.resolve(todayStart, today, tomorrow, at(2026, 12, 1, 14, 0), zone)!!

        assertEquals(PrayerKey.ASR, board.next)
        assertEquals(today.times[3], board.nextMillis)
        assertEquals(listOf(true, true, true, false, false, false), board.passed)
    }

    @Test
    fun `at the very time of a prayer, it is gone and the one after is next`() {
        val board = DashboardPrayerSchedule.resolve(todayStart, today, tomorrow, today.times[2], zone)!!

        assertEquals(PrayerKey.ASR, board.next)
    }

    @Test
    fun `after Isha, the strip shows tomorrow leading to its Fajr`() {
        val board = DashboardPrayerSchedule.resolve(todayStart, today, tomorrow, at(2026, 12, 1, 21, 0), zone)!!

        assertEquals(tomorrow.times, board.times)
        assertEquals(PrayerKey.FAJR, board.next)
        assertEquals(List(6) { false }, board.passed)
    }

    @Test
    fun `times written yesterday show their next day, today`() {
        val yesterdayStart = at(2026, 11, 30)
        val writtenYesterday = dayOf(2026, 11, 30)

        val board = DashboardPrayerSchedule.resolve(
            yesterdayStart, writtenYesterday, today, at(2026, 12, 1, 10, 0), zone,
        )!!

        assertEquals(today.times, board.times)
        assertEquals(PrayerKey.DHUHR, board.next)
    }

    @Test
    fun `times written days ago are moved onto today by time of day`() {
        val longAgoStart = at(2026, 11, 20)

        val board = DashboardPrayerSchedule.resolve(
            longAgoStart, dayOf(2026, 11, 20), dayOf(2026, 11, 21), at(2026, 12, 1, 10, 0), zone,
        )!!

        assertEquals(today.times, board.times)
        assertEquals(PrayerKey.DHUHR, board.next)
    }

    @Test
    fun `nothing written yet shows no prayers`() {
        assertNull(DashboardPrayerSchedule.resolve(0L, null, null, at(2026, 12, 1, 10, 0), zone))
    }

    @Test
    fun `refreshes as the next prayer comes, before midnight`() {
        val now = at(2026, 12, 1, 14, 0)
        val board = DashboardPrayerSchedule.resolve(todayStart, today, tomorrow, now, zone)

        assertEquals(today.times[3], DashboardPrayerSchedule.nextRefresh(board, now, zone))
    }

    @Test
    fun `after Isha refreshes at midnight, for the new day, before tomorrow's Fajr`() {
        val now = at(2026, 12, 1, 21, 0)
        val board = DashboardPrayerSchedule.resolve(todayStart, today, tomorrow, now, zone)

        assertEquals(at(2026, 12, 2), DashboardPrayerSchedule.nextRefresh(board, now, zone))
    }
}
