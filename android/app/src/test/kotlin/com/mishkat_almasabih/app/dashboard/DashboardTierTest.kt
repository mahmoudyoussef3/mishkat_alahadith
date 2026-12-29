package com.mishkat_almasabih.app.dashboard

import org.junit.Assert.assertEquals
import org.junit.Test

class DashboardTierTest {
    @Test
    fun `compact height reserves room for separate prayer and player text lines`() {
        assertEquals(DashboardTier.SMALL, DashboardTier.forHeight(189.9f))
        assertEquals(DashboardTier.MEDIUM, DashboardTier.forHeight(190f))
    }

    @Test
    fun `tall widgets show the ayah and hadith together`() {
        assertEquals(DailyMode.TABBED, DashboardTier.forHeight(379.9f).daily)
        assertEquals(DailyMode.BOTH, DashboardTier.forHeight(380f).daily)
    }
}
