package com.mishkat_almasabih.app.dashboard

import java.util.Calendar
import java.util.TimeZone

/**
 * Numbers, times and dates written as the app writes them (`arabic_digits`,
 * `arabic_time_format` in Dart). Kept free of Android APIs so it can be
 * covered by plain JVM unit tests.
 */
internal object ArabicFormat {
    private val weekdays = listOf(
        "الأحد", "الاثنين", "الثلاثاء", "الأربعاء", "الخميس", "الجمعة", "السبت",
    )

    private val gregorianMonths = listOf(
        "يناير", "فبراير", "مارس", "أبريل", "مايو", "يونيو",
        "يوليو", "أغسطس", "سبتمبر", "أكتوبر", "نوفمبر", "ديسمبر",
    )

    /** As the `hijri` package names them in Arabic. */
    private val hijriMonths = listOf(
        "محرم", "صفر", "ربيع الأول", "ربيع الثاني", "جمادى الأولى", "جمادى الآخرة",
        "رجب", "شعبان", "رمضان", "شوال", "ذو القعدة", "ذو الحجة",
    )

    /** "12:05" → "١٢:٠٥". */
    fun digits(text: String): String = buildString(text.length) {
        for (char in text) append(if (char in '0'..'9') '٠' + (char - '0') else char)
    }

    /**
     * 12-hour clock: 15:12 → "٣:١٢ م", or "٣:١٢" without [withPeriod], where
     * the strip has no room and the order of the day tells it.
     */
    fun clock(millis: Long, zone: TimeZone, withPeriod: Boolean): String {
        val calendar = Calendar.getInstance(zone).apply { timeInMillis = millis }
        val hour24 = calendar.get(Calendar.HOUR_OF_DAY)
        val hour = if (hour24 % 12 == 0) 12 else hour24 % 12
        val minute = calendar.get(Calendar.MINUTE).toString().padStart(2, '0')
        val time = digits("$hour:$minute")
        return if (withPeriod) "$time ${if (hour24 < 12) "ص" else "م"}" else time
    }

    /** Progress toward a goal: "٤ / ١٥". */
    fun ratio(done: Int, goal: Int): String = digits("$done / $goal")

    /** "الثلاثاء، ٢٦ مايو ٢٠٢٦ م", as the prayer widget's sync writes it. */
    fun gregorianDate(millis: Long, zone: TimeZone): String {
        val calendar = Calendar.getInstance(zone).apply { timeInMillis = millis }
        val weekday = weekdays[calendar.get(Calendar.DAY_OF_WEEK) - Calendar.SUNDAY]
        val day = digits(calendar.get(Calendar.DAY_OF_MONTH).toString())
        val month = gregorianMonths[calendar.get(Calendar.MONTH)]
        val year = digits(calendar.get(Calendar.YEAR).toString())
        return "$weekday، $day $month $year م"
    }

    /** "١٨ ذو القعدة ١٤٤٧ هـ"; [monthIndex] counts from 0, Muharram. */
    fun hijriDate(day: Int, monthIndex: Int, year: Int): String =
        "${digits(day.toString())} ${hijriMonths[monthIndex]} ${digits(year.toString())} هـ"
}
