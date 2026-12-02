package com.mishkat_almasabih.app.dashboard

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import androidx.annotation.ColorRes
import androidx.annotation.IdRes
import androidx.annotation.LayoutRes
import androidx.annotation.StringRes
import androidx.core.content.ContextCompat
import androidx.core.os.BundleCompat
import com.mishkat_almasabih.app.DailyAyahWidgetData
import com.mishkat_almasabih.app.MainActivity
import com.mishkat_almasabih.app.R
import com.mishkat_almasabih.app.WidgetScreens
import java.util.TimeZone

/** How the day's ayah and hadith are shown at a size. */
internal enum class DailyMode { NONE, TABBED, BOTH }

/**
 * The dashboard's layouts, from the smallest. Each holds what the one before
 * it does and more; sections a layout lacks are never bound, as RemoteViews
 * fails on a view it cannot find. The heights are what each one's sections
 * add up to.
 */
internal enum class DashboardTier(
    @LayoutRes val layout: Int,
    /** The least height, in dp, the layout is laid out for. */
    val minHeightDp: Float,
    val hasHeader: Boolean,
    val hasQuran: Boolean,
    val daily: DailyMode,
) {
    SMALL(R.layout.dashboard_widget_small, 116f, false, false, DailyMode.NONE),
    MEDIUM(R.layout.dashboard_widget_medium, 190f, false, true, DailyMode.NONE),
    MEDIUM_DATED(R.layout.dashboard_widget_medium_dated, 220f, true, true, DailyMode.NONE),
    LARGE(R.layout.dashboard_widget_large, 285f, true, true, DailyMode.TABBED),
    XLARGE(R.layout.dashboard_widget_xlarge, 380f, true, true, DailyMode.BOTH);

    companion object {
        /** The largest layout [heightDp] fits; LARGE while it is unknown. */
        fun forHeight(heightDp: Float): DashboardTier =
            if (heightDp <= 0) LARGE else entries.lastOrNull { heightDp >= it.minHeightDp } ?: SMALL
    }
}

/** Draws [snapshot] on the dashboard widget [appWidgetId]. */
internal class DashboardViews(
    private val context: Context,
    private val appWidgetId: Int,
    private val snapshot: DashboardSnapshot,
    /** Whether the tabbed card shows the hadith rather than the ayah. */
    private val showsHadith: Boolean,
) {
    private val zone: TimeZone = TimeZone.getDefault()

    fun build(options: Bundle?): RemoteViews {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && options != null) {
            val sizes = BundleCompat.getParcelableArrayList(
                options,
                AppWidgetManager.OPTION_APPWIDGET_SIZES,
                SizeF::class.java,
            )
            if (!sizes.isNullOrEmpty()) {
                return RemoteViews(sizes.associateWith { build(DashboardTier.forHeight(it.height)) })
            }
        }

        // Legacy launchers report a height range spanning landscape and portrait.
        val minHeight = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT) ?: 0
        val maxHeight = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT) ?: 0
        val portrait = DashboardTier.forHeight(maxOf(minHeight, maxHeight).toFloat())
        val landscape = DashboardTier.forHeight((minHeight.takeIf { it > 0 } ?: maxHeight).toFloat())
        return if (portrait == landscape) build(portrait) else RemoteViews(build(landscape), build(portrait))
    }

    private fun build(tier: DashboardTier): RemoteViews =
        RemoteViews(context.packageName, tier.layout).also { views ->
            openAppIntent()?.let { views.setOnClickPendingIntent(android.R.id.background, it) }
            if (tier.hasHeader) bindHeader(views)
            bindPrayers(views)
            if (tier.hasQuran) bindQuran(views)
            when (tier.daily) {
                DailyMode.NONE -> Unit
                DailyMode.TABBED -> bindDailyTabs(views)
                DailyMode.BOTH -> {
                    bindAyah(views)
                    bindHadith(views)
                }
            }
        }

    // ── The day and the prayers ─────────────────────────────────────────

    private fun bindHeader(views: RemoteViews) {
        views.setTextViewText(R.id.dashboard_hijri_date, snapshot.hijriDate)
        views.setTextViewText(R.id.dashboard_gregorian_date, snapshot.gregorianDate)
    }

    private fun bindPrayers(views: RemoteViews) {
        views.setOnClickPendingIntent(R.id.dashboard_prayer, open(WidgetScreens.PRAYER_TIMES))
        val board = snapshot.prayers
        if (board == null) {
            // Before the app has worked out any times.
            views.setTextViewText(R.id.dashboard_next_name, text(R.string.dashboard_prayer_unset_title))
            views.setTextViewText(R.id.dashboard_next_time, text(R.string.dashboard_prayer_unset_hint))
            views.setViewVisibility(R.id.dashboard_countdown_box, View.GONE)
            for (key in PrayerKey.entries) {
                views.setTextViewText(chipTimeId(key), "--:--")
                styleChip(views, key, ChipState.UPCOMING)
            }
            return
        }

        views.setTextViewText(R.id.dashboard_next_name, text(labelOf(board.next)))
        views.setTextViewText(R.id.dashboard_next_time, ArabicFormat.clock(board.nextMillis, zone, withPeriod = true))
        views.setViewVisibility(R.id.dashboard_countdown_box, View.VISIBLE)
        // Counts down on its own, to the second; the provider draws the
        // widget again as the prayer comes.
        views.setChronometer(
            R.id.dashboard_countdown,
            SystemClock.elapsedRealtime() + (board.nextMillis - snapshot.now),
            null,
            true,
        )
        views.setChronometerCountDown(R.id.dashboard_countdown, true)

        PrayerKey.entries.forEachIndexed { index, key ->
            views.setTextViewText(chipTimeId(key), ArabicFormat.clock(board.times[index], zone, withPeriod = false))
            styleChip(
                views,
                key,
                when {
                    index == board.nextIndex -> ChipState.NEXT
                    board.passed[index] -> ChipState.PASSED
                    else -> ChipState.UPCOMING
                },
            )
        }
    }

    private enum class ChipState { PASSED, NEXT, UPCOMING }

    private fun styleChip(views: RemoteViews, key: PrayerKey, state: ChipState) {
        val (background, label, time) = when (state) {
            ChipState.NEXT -> Triple(R.drawable.dashboard_chip_next, R.color.dashboard_accent_soft, R.color.dashboard_accent)
            ChipState.PASSED -> Triple(R.drawable.dashboard_chip, R.color.dashboard_text_muted, R.color.dashboard_text_muted)
            ChipState.UPCOMING -> Triple(R.drawable.dashboard_chip, R.color.dashboard_text_secondary, R.color.dashboard_text_primary)
        }
        views.setInt(chipId(key), "setBackgroundResource", background)
        views.setTextColor(chipLabelId(key), color(label))
        views.setTextColor(chipTimeId(key), color(time))
    }

    // ── The Quran: the recitation playing, or today's wird ──────────────

    private fun bindQuran(views: RemoteViews) {
        val playing = snapshot.nowPlaying
        views.setViewVisibility(R.id.dashboard_player, if (playing != null) View.VISIBLE else View.GONE)
        views.setViewVisibility(R.id.dashboard_wird, if (playing != null) View.GONE else View.VISIBLE)
        if (playing != null) bindPlayer(views, playing) else bindWird(views)
    }

    private fun bindWird(views: RemoteViews) {
        val wird = snapshot.wird
        views.setTextViewText(
            R.id.dashboard_wird_status,
            "· " + text(
                when (wird.status) {
                    WirdStatus.NONE -> R.string.dashboard_wird_status_none
                    WirdStatus.STARTED -> R.string.dashboard_wird_status_started
                    WirdStatus.KEPT -> R.string.dashboard_wird_status_kept
                    WirdStatus.COMPLETE -> R.string.dashboard_wird_status_complete
                },
            ),
        )

        val streak = wird.streakLabel
        views.setViewVisibility(R.id.dashboard_wird_streak, if (streak != null) View.VISIBLE else View.GONE)
        if (streak != null) views.setTextViewText(R.id.dashboard_wird_streak_text, streak)

        views.setTextViewText(R.id.dashboard_wird_reading_value, ArabicFormat.ratio(wird.pagesRead, wird.goalPages))
        views.setProgressBar(R.id.dashboard_wird_reading_bar, 100, wird.readingPercent, false)
        views.setViewVisibility(R.id.dashboard_wird_reading_check, if (wird.readingMet) View.VISIBLE else View.GONE)

        views.setTextViewText(R.id.dashboard_wird_listening_value, ArabicFormat.ratio(wird.listenedMinutes, wird.goalMinutes))
        views.setProgressBar(R.id.dashboard_wird_listening_bar, 100, wird.listeningPercent, false)
        views.setViewVisibility(R.id.dashboard_wird_listening_check, if (wird.listeningMet) View.VISIBLE else View.GONE)

        views.setOnClickPendingIntent(R.id.dashboard_wird_header, open(WidgetScreens.QURAN_WIRD))
        views.setOnClickPendingIntent(R.id.dashboard_wird_reading, open(WidgetScreens.CONTINUE_READING))
        views.setOnClickPendingIntent(R.id.dashboard_wird_listening, open(WidgetScreens.QURAN_LISTEN))
    }

    private fun bindPlayer(views: RemoteViews, playing: NowPlaying) {
        views.setTextViewText(
            R.id.dashboard_player_status,
            text(if (playing.playing) R.string.dashboard_player_playing else R.string.dashboard_player_paused),
        )
        views.setViewVisibility(R.id.dashboard_player_live, if (playing.playing) View.VISIBLE else View.GONE)
        views.setTextViewText(R.id.dashboard_player_title, playing.title)
        views.setViewVisibility(
            R.id.dashboard_player_subtitle,
            if (playing.subtitle != null) View.VISIBLE else View.GONE,
        )
        views.setTextViewText(R.id.dashboard_player_subtitle, playing.subtitle.orEmpty())

        views.setImageViewResource(
            R.id.dashboard_player_toggle,
            if (playing.playing) R.drawable.ic_dashboard_pause else R.drawable.ic_dashboard_play,
        )
        views.setContentDescription(
            R.id.dashboard_player_toggle,
            text(if (playing.playing) R.string.dashboard_player_pause else R.string.dashboard_player_play),
        )

        views.setOnClickPendingIntent(
            R.id.dashboard_player_info,
            open(WidgetScreens.QURAN_PLAYER, payload = playing.source),
        )
        views.setOnClickPendingIntent(R.id.dashboard_player_previous, broadcast(DashboardWidgetProvider.ACTION_MEDIA_PREVIOUS))
        views.setOnClickPendingIntent(R.id.dashboard_player_toggle, broadcast(DashboardWidgetProvider.ACTION_MEDIA_TOGGLE))
        views.setOnClickPendingIntent(R.id.dashboard_player_next, broadcast(DashboardWidgetProvider.ACTION_MEDIA_NEXT))
    }

    // ── The day's ayah and hadith ───────────────────────────────────────

    private val ayahReference: String
        get() = snapshot.ayah?.reference ?: text(R.string.daily_ayah_widget_fallback_reference)

    private val hadithMeta: String
        get() {
            val hadith = snapshot.hadith ?: return text(R.string.dashboard_hadith_fallback_attribution)
            return listOfNotNull(hadith.attribution, hadith.grade).joinToString(" · ")
        }

    private fun bindAyahText(views: RemoteViews) {
        // Without an entry the layout keeps its fallback ayah.
        snapshot.ayah?.let { views.setTextViewText(R.id.dashboard_ayah_text, it.text) }
    }

    private fun bindHadithText(views: RemoteViews) {
        views.setTextViewText(
            R.id.dashboard_hadith_text,
            snapshot.hadith?.text ?: text(R.string.dashboard_hadith_fallback_text),
        )
    }

    private fun bindAyah(views: RemoteViews) {
        bindAyahText(views)
        views.setTextViewText(R.id.dashboard_ayah_reference, ayahReference)
        views.setOnClickPendingIntent(R.id.dashboard_ayah_container, openAyah())
    }

    private fun bindHadith(views: RemoteViews) {
        bindHadithText(views)
        val hadith = snapshot.hadith
        views.setTextViewText(
            R.id.dashboard_hadith_attribution,
            if (hadith == null) text(R.string.dashboard_hadith_fallback_attribution) else hadith.attribution.orEmpty(),
        )
        views.setViewVisibility(R.id.dashboard_hadith_grade, if (hadith?.grade != null) View.VISIBLE else View.GONE)
        views.setTextViewText(R.id.dashboard_hadith_grade, hadith?.grade.orEmpty())
        views.setOnClickPendingIntent(R.id.dashboard_hadith_container, open(WidgetScreens.HADITH_OF_THE_DAY))
    }

    /**
     * One card, two tabs: the tab not shown switches to it in place; the one
     * shown, like the card, opens it.
     */
    private fun bindDailyTabs(views: RemoteViews) {
        bindAyahText(views)
        bindHadithText(views)
        styleTab(views, R.id.dashboard_tab_ayah, active = !showsHadith)
        styleTab(views, R.id.dashboard_tab_hadith, active = showsHadith)
        views.setViewVisibility(R.id.dashboard_ayah_text, if (showsHadith) View.GONE else View.VISIBLE)
        views.setViewVisibility(R.id.dashboard_hadith_text, if (showsHadith) View.VISIBLE else View.GONE)
        views.setTextViewText(R.id.dashboard_daily_meta, if (showsHadith) hadithMeta else ayahReference)

        val openShown = if (showsHadith) open(WidgetScreens.HADITH_OF_THE_DAY) else openAyah()
        views.setOnClickPendingIntent(R.id.dashboard_daily, openShown)
        views.setOnClickPendingIntent(
            R.id.dashboard_tab_ayah,
            if (showsHadith) broadcast(DashboardWidgetProvider.ACTION_SHOW_AYAH) else openShown,
        )
        views.setOnClickPendingIntent(
            R.id.dashboard_tab_hadith,
            if (showsHadith) openShown else broadcast(DashboardWidgetProvider.ACTION_SHOW_HADITH),
        )
    }

    private fun styleTab(views: RemoteViews, @IdRes id: Int, active: Boolean) {
        views.setInt(
            id,
            "setBackgroundResource",
            if (active) R.drawable.dashboard_tab_active else R.drawable.dashboard_pill,
        )
        views.setTextColor(id, color(if (active) R.color.dashboard_accent else R.color.dashboard_text_secondary))
    }

    // ── Taps ────────────────────────────────────────────────────────────

    private fun openAyah(): PendingIntent = open(
        WidgetScreens.DAILY_AYAH,
        payload = snapshot.ayah?.payload ?: DailyAyahWidgetData.FALLBACK_PAYLOAD,
    )

    /**
     * Opens [screen] in the app. Each screen has an action of its own: the
     * system tells PendingIntents apart by action, not by their extras.
     */
    private fun open(screen: String, payload: String? = null): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            action = "$ACTION_OPEN_PREFIX$screen"
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra("open_screen", screen)
            putExtra("from_widget", true)
            if (payload != null) putExtra(MainActivity.EXTRA_WIDGET_PAYLOAD, payload)
        }
        return PendingIntent.getActivity(
            context,
            appWidgetId,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun openAppIntent(): PendingIntent? {
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: return null
        return PendingIntent.getActivity(
            context,
            appWidgetId,
            launch,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun broadcast(action: String): PendingIntent = PendingIntent.getBroadcast(
        context,
        appWidgetId,
        Intent(context, DashboardWidgetProvider::class.java).apply {
            this.action = action
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
        },
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    // ── Resources ───────────────────────────────────────────────────────

    private fun text(@StringRes id: Int): String = context.getString(id)

    private fun color(@ColorRes id: Int): Int = ContextCompat.getColor(context, id)

    private companion object {
        const val ACTION_OPEN_PREFIX = "com.mishkat_almasabih.app.dashboard.OPEN."

        @StringRes
        fun labelOf(key: PrayerKey): Int = when (key) {
            PrayerKey.FAJR -> R.string.dashboard_prayer_fajr
            PrayerKey.SUNRISE -> R.string.dashboard_prayer_sunrise
            PrayerKey.DHUHR -> R.string.dashboard_prayer_dhuhr
            PrayerKey.ASR -> R.string.dashboard_prayer_asr
            PrayerKey.MAGHRIB -> R.string.dashboard_prayer_maghrib
            PrayerKey.ISHA -> R.string.dashboard_prayer_isha
        }

        @IdRes
        fun chipId(key: PrayerKey): Int = when (key) {
            PrayerKey.FAJR -> R.id.dashboard_chip_fajr
            PrayerKey.SUNRISE -> R.id.dashboard_chip_sunrise
            PrayerKey.DHUHR -> R.id.dashboard_chip_dhuhr
            PrayerKey.ASR -> R.id.dashboard_chip_asr
            PrayerKey.MAGHRIB -> R.id.dashboard_chip_maghrib
            PrayerKey.ISHA -> R.id.dashboard_chip_isha
        }

        @IdRes
        fun chipLabelId(key: PrayerKey): Int = when (key) {
            PrayerKey.FAJR -> R.id.dashboard_chip_label_fajr
            PrayerKey.SUNRISE -> R.id.dashboard_chip_label_sunrise
            PrayerKey.DHUHR -> R.id.dashboard_chip_label_dhuhr
            PrayerKey.ASR -> R.id.dashboard_chip_label_asr
            PrayerKey.MAGHRIB -> R.id.dashboard_chip_label_maghrib
            PrayerKey.ISHA -> R.id.dashboard_chip_label_isha
        }

        @IdRes
        fun chipTimeId(key: PrayerKey): Int = when (key) {
            PrayerKey.FAJR -> R.id.dashboard_chip_time_fajr
            PrayerKey.SUNRISE -> R.id.dashboard_chip_time_sunrise
            PrayerKey.DHUHR -> R.id.dashboard_chip_time_dhuhr
            PrayerKey.ASR -> R.id.dashboard_chip_time_asr
            PrayerKey.MAGHRIB -> R.id.dashboard_chip_time_maghrib
            PrayerKey.ISHA -> R.id.dashboard_chip_time_isha
        }
    }
}
