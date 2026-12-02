package com.mishkat_almasabih.app.dashboard

import org.junit.Assert.assertEquals
import org.junit.Test
import java.util.Calendar
import java.util.TimeZone

class ArabicFormatTest {
    private val zone: TimeZone = TimeZone.getTimeZone("Africa/Cairo")

    private fun at(hour: Int, minute: Int): Long = Calendar.getInstance(zone).apply {
        clear()
        set(2026, Calendar.DECEMBER, 1, hour, minute)
    }.timeInMillis

    @Test
    fun `digits become Arabic-Indic, the rest is kept`() {
        assertEquals("١٢:٠٥ / ٩", ArabicFormat.digits("12:05 / 9"))
    }

    @Test
    fun `afternoon times are on the 12-hour clock, with their period`() {
        assertEquals("٣:١٢ م", ArabicFormat.clock(at(15, 12), zone, withPeriod = true))
        assertEquals("٣:١٢", ArabicFormat.clock(at(15, 12), zone, withPeriod = false))
    }

    @Test
    fun `midnight and noon read as twelve`() {
        assertEquals("١٢:٠٥ ص", ArabicFormat.clock(at(0, 5), zone, withPeriod = true))
        assertEquals("١٢:٥٣ م", ArabicFormat.clock(at(12, 53), zone, withPeriod = true))
    }

    @Test
    fun `the Gregorian date reads as the prayer sync writes it`() {
        assertEquals("الثلاثاء، ١ ديسمبر ٢٠٢٦ م", ArabicFormat.gregorianDate(at(10, 0), zone))
    }

    @Test
    fun `the Hijri date names its month`() {
        assertEquals("١٨ ذو القعدة ١٤٤٧ هـ", ArabicFormat.hijriDate(18, 10, 1447))
    }

    @Test
    fun `a ratio toward a goal`() {
        assertEquals("٤ / ١٥", ArabicFormat.ratio(4, 15))
    }
}
