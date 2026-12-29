package com.mishkat_almasabih.app.dashboard

/**
 * The wird as the app last wrote it (`DashboardWidgetDataSource` in Dart):
 * the day it was written on, as an epoch day, that day's progress and goals,
 * and the streak then.
 */
internal data class WirdRecord(
    val epochDay: Long,
    val listenedMinutes: Int,
    val pagesRead: Int,
    val goalMinutes: Int,
    val goalPages: Int,
    val streak: Int,
    val streakLabel: String,
)

/** How today stands against the goals, as the app's `WirdDayStatus` says. */
internal enum class WirdStatus { NONE, STARTED, KEPT, COMPLETE }

/** Today's wird as the dashboard shows it. */
internal data class WirdToday(
    val listenedMinutes: Int,
    val pagesRead: Int,
    val goalMinutes: Int,
    val goalPages: Int,
    val streak: Int,
    /** «٣ أيام»; null while there is no streak to show. */
    val streakLabel: String?,
) {
    val readingMet: Boolean get() = pagesRead >= goalPages
    val listeningMet: Boolean get() = listenedMinutes >= goalMinutes

    val status: WirdStatus
        get() = when {
            readingMet && listeningMet -> WirdStatus.COMPLETE
            readingMet || listeningMet -> WirdStatus.KEPT
            pagesRead > 0 || listenedMinutes > 0 -> WirdStatus.STARTED
            else -> WirdStatus.NONE
        }

    /** 0‥100 toward the reading goal. */
    val readingPercent: Int get() = percent(pagesRead, goalPages)

    /** 0‥100 toward the listening goal. */
    val listeningPercent: Int get() = percent(listenedMinutes, goalMinutes)

    private fun percent(done: Int, goal: Int): Int =
        if (goal <= 0) 100 else (done * 100 / goal).coerceIn(0, 100)
}

/**
 * Today's wird from the last record, which may be from an earlier day: the
 * app writes it only while it runs. Kept free of Android APIs so it can be
 * covered by plain JVM unit tests.
 */
internal object DashboardWird {
    /** `WirdGoals.defaults`, until the app first writes the wird. */
    const val DEFAULT_GOAL_MINUTES = 15
    const val DEFAULT_GOAL_PAGES = 2

    fun today(record: WirdRecord?, todayEpochDay: Long): WirdToday = when {
        record == null -> WirdToday(
            listenedMinutes = 0,
            pagesRead = 0,
            goalMinutes = DEFAULT_GOAL_MINUTES,
            goalPages = DEFAULT_GOAL_PAGES,
            streak = 0,
            streakLabel = null,
        )

        record.epochDay == todayEpochDay -> WirdToday(
            listenedMinutes = record.listenedMinutes,
            pagesRead = record.pagesRead,
            goalMinutes = record.goalMinutes,
            goalPages = record.goalPages,
            streak = record.streak,
            streakLabel = record.streakLabel.takeIf { record.streak > 0 },
        )

        // A day the app has not written yet: nothing done so far. The streak
        // holds while yesterday kept it — today is not over — as the app's
        // `WirdInsightsCalculator` counts it.
        else -> {
            val keptYesterday = record.epochDay == todayEpochDay - 1 &&
                (record.pagesRead >= record.goalPages ||
                    record.listenedMinutes >= record.goalMinutes)
            val streak = if (keptYesterday) record.streak else 0
            WirdToday(
                listenedMinutes = 0,
                pagesRead = 0,
                goalMinutes = record.goalMinutes,
                goalPages = record.goalPages,
                streak = streak,
                streakLabel = record.streakLabel.takeIf { streak > 0 },
            )
        }
    }
}
