package com.mishkat_almasabih.app

/**
 * The screens a home screen widget's tap opens, passed to [MainActivity] as
 * its "open_screen" extra and on to Dart, whose `WidgetTap` reads the same
 * names: the two lists must stay in step.
 */
internal object WidgetScreens {
    const val PRAYER_TIMES = "prayer_times"
    const val HADITH_OF_THE_DAY = "hadith_of_the_day"
    const val DAILY_AYAH = DailyAyahWidgetProvider.OPEN_SCREEN
    const val QURAN_WIRD = "quran_wird"
    const val CONTINUE_READING = "quran_continue_reading"
    const val QURAN_LISTEN = "quran_listen"

    /** With the player's source, "hub" or "mushaf", as the payload. */
    const val QURAN_PLAYER = "quran_player"
}
