package com.mishkat_almasabih.app

import java.util.Calendar
import java.util.TimeZone

/**
 * Calendar days as the Dart side counts them, for the home screen widgets.
 * Kept free of Android APIs so it can be covered by plain JVM unit tests.
 */
internal object WidgetDates {
    private const val MILLIS_PER_DAY = 24 * 60 * 60 * 1000L

    /** Days from 1 January 1970 to [calendar]'s date, as Dart counts them. */
    fun epochDay(calendar: Calendar): Long {
        val utcMidnight = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
            clear()
            set(
                calendar.get(Calendar.YEAR),
                calendar.get(Calendar.MONTH),
                calendar.get(Calendar.DAY_OF_MONTH),
            )
        }
        return utcMidnight.timeInMillis / MILLIS_PER_DAY
    }
}
