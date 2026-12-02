package com.mishkat_almasabih.app

import android.content.Context
import android.util.Log
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject
import java.util.Calendar

/**
 * The daily ayahs the app writes ahead of time, one entry per day, so the
 * home screen moves on to the next one each midnight by itself, however long
 * the app stays closed. Read by the "آية اليوم" widget and the dashboard.
 */
internal object DailyAyahWidgetData {
    private const val TAG = "DailyAyahWidget"

    /** Written by `DailyAyahWidgetDataSource` in Dart. */
    private const val ENTRIES_KEY = "daily_ayah_entries"

    /** Ar-Ra'd 13:28, the ayah the fallback strings show. */
    const val FALLBACK_PAYLOAD = "daily_ayah:1735:252:13"

    data class Entry(
        val text: String,
        val reference: String,
        val page: String,
        val payload: String,
    )

    /**
     * Today's entry. Past the last day written — the app was not opened and
     * the background refresh did not run — the days written are shown again
     * in turn, so the widget still changes daily.
     */
    fun todaysEntry(context: Context): Entry? {
        val raw = HomeWidgetPlugin.getData(context).getString(ENTRIES_KEY, null) ?: return null
        return try {
            val entries = JSONArray(raw)
            if (entries.length() == 0) return null

            val today = WidgetDates.epochDay(Calendar.getInstance())
            val match: JSONObject = (0 until entries.length())
                .map { entries.getJSONObject(it) }
                .firstOrNull { it.getLong("day") == today }
                ?: run {
                    val daysAfterFirst = today - entries.getJSONObject(0).getLong("day")
                    val index =
                        if (daysAfterFirst < 0) 0 else (daysAfterFirst % entries.length()).toInt()
                    entries.getJSONObject(index)
                }

            Entry(
                text = match.getString("text"),
                reference = match.getString("reference"),
                page = match.getString("page"),
                payload = match.getString("payload"),
            )
        } catch (e: JSONException) {
            Log.e(TAG, "Unreadable daily ayah widget data", e)
            null
        }
    }
}
