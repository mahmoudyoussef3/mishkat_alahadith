package com.mishkat_almasabih.app.dashboard

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class DashboardWirdTest {
    private val today = 20_423L

    private fun record(
        day: Long = today,
        minutes: Int = 0,
        pages: Int = 0,
        streak: Int = 0,
    ) = WirdRecord(
        epochDay = day,
        listenedMinutes = minutes,
        pagesRead = pages,
        goalMinutes = 15,
        goalPages = 2,
        streak = streak,
        streakLabel = "٣ أيام",
    )

    @Test
    fun `before the app writes the wird, nothing is done against the default goals`() {
        val wird = DashboardWird.today(null, today)

        assertEquals(0, wird.pagesRead)
        assertEquals(DashboardWird.DEFAULT_GOAL_PAGES, wird.goalPages)
        assertEquals(DashboardWird.DEFAULT_GOAL_MINUTES, wird.goalMinutes)
        assertEquals(WirdStatus.NONE, wird.status)
        assertNull(wird.streakLabel)
    }

    @Test
    fun `written today, it is shown as written`() {
        val wird = DashboardWird.today(record(minutes = 7, pages = 2, streak = 3), today)

        assertEquals(7, wird.listenedMinutes)
        assertEquals(2, wird.pagesRead)
        assertEquals(WirdStatus.KEPT, wird.status)
        assertEquals("٣ أيام", wird.streakLabel)
    }

    @Test
    fun `the day after it was kept, progress starts over and the streak holds`() {
        val wird = DashboardWird.today(record(day = today - 1, pages = 2, streak = 3), today)

        assertEquals(0, wird.pagesRead)
        assertEquals(0, wird.listenedMinutes)
        assertEquals(3, wird.streak)
        assertEquals(WirdStatus.NONE, wird.status)
    }

    @Test
    fun `the day after it was missed, the streak is over`() {
        val wird = DashboardWird.today(record(day = today - 1, minutes = 4, streak = 3), today)

        assertEquals(0, wird.streak)
        assertNull(wird.streakLabel)
    }

    @Test
    fun `two days on, the streak is over even if it was kept`() {
        val wird = DashboardWird.today(record(day = today - 2, pages = 5, streak = 3), today)

        assertEquals(0, wird.streak)
    }

    @Test
    fun `both goals met completes the day, and progress never passes 100`() {
        val wird = DashboardWird.today(record(minutes = 40, pages = 2), today)

        assertEquals(WirdStatus.COMPLETE, wird.status)
        assertEquals(100, wird.listeningPercent)
        assertEquals(100, wird.readingPercent)
    }

    @Test
    fun `some progress below both goals is a start`() {
        val wird = DashboardWird.today(record(minutes = 3, pages = 1), today)

        assertEquals(WirdStatus.STARTED, wird.status)
        assertEquals(20, wird.listeningPercent)
        assertEquals(50, wird.readingPercent)
    }
}
