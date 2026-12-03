package ca.joshuamc.basic_bible

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONException
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

/**
 * The Verse of the Day home-screen widget.
 *
 * The app writes about a week of verses as JSON (see
 * `verse_of_day_widget_sync.dart`); this picks today's by the phone's own date.
 * So the widget changes at midnight by itself, without the app running, for as
 * long as the app has written days ahead. An alarm just after local midnight
 * (plus the periodic update in `verse_of_day_widget_info.xml` as a safety net)
 * triggers that redraw.
 */
class VerseOfDayWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val verse = todaysVerse(widgetData.getString(PAYLOAD_KEY, null), todayKey())
        for (id in appWidgetIds) {
            appWidgetManager.updateAppWidget(id, buildViews(context, verse))
        }
        scheduleMidnightRefresh(context)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            ACTION_MIDNIGHT,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            -> refreshAll(context)
        }
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        // The last widget was removed: nothing left to wake up for.
        alarmManager(context).cancel(midnightIntent(context))
    }

    private fun refreshAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val ids = manager.getAppWidgetIds(
            ComponentName(context, VerseOfDayWidgetProvider::class.java),
        )
        if (ids.isNotEmpty()) onUpdate(context, manager, ids)
    }

    private fun buildViews(context: Context, verse: WidgetVerse?): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.verse_of_day_widget)
        if (verse == null) {
            // Nothing for today: the app has not run for over a week, or not
            // since the widget was added.
            views.setTextViewText(
                R.id.votd_text,
                context.getString(R.string.votd_widget_open_app),
            )
            views.setViewVisibility(R.id.votd_reference, View.GONE)
        } else {
            views.setTextViewText(R.id.votd_text, verse.text)
            views.setTextViewText(
                R.id.votd_reference,
                "${verse.reference} · ${verse.translation}",
            )
            views.setViewVisibility(R.id.votd_reference, View.VISIBLE)
        }
        views.setOnClickPendingIntent(android.R.id.background, openAppIntent(context))
        return views
    }

    /** Opens the Verse of the Day screen through the app's normal deep link. */
    private fun openAppIntent(context: Context): PendingIntent {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(OPEN_LINK), context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        return PendingIntent.getActivity(
            context,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    /**
     * Inexact on purpose: it needs no exact-alarm permission and costs no
     * battery; a few minutes late after midnight is fine for a daily verse.
     */
    private fun scheduleMidnightRefresh(context: Context) {
        val nextMidnight = Calendar.getInstance().apply {
            add(Calendar.DAY_OF_YEAR, 1)
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 5)
            set(Calendar.MILLISECOND, 0)
        }
        alarmManager(context).set(
            AlarmManager.RTC,
            nextMidnight.timeInMillis,
            midnightIntent(context),
        )
    }

    private fun midnightIntent(context: Context): PendingIntent = PendingIntent.getBroadcast(
        context,
        0,
        Intent(context, VerseOfDayWidgetProvider::class.java).setAction(ACTION_MIDNIGHT),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun alarmManager(context: Context) =
        context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

    internal data class WidgetVerse(
        val text: String,
        val reference: String,
        val translation: String,
    )

    internal companion object {
        /** Must match `VerseOfDayWidgetIds.payloadKey` in Dart. */
        const val PAYLOAD_KEY = "verse_of_day_payload"

        /** Must match `kWidgetPayloadVersion` in Dart. */
        const val PAYLOAD_VERSION = 1

        /** Handled by the app router (`isVerseOfDayLink`). */
        const val OPEN_LINK = "basicbible://app/verse-of-the-day"

        const val ACTION_MIDNIGHT = "ca.joshuamc.basic_bible.VERSE_OF_DAY_MIDNIGHT"

        /** `yyyy-MM-dd` in the phone's time zone, as `WidgetVerse.dateKey` in Dart. */
        fun todayKey(): String = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())

        /** Today's verse from the app's payload, or null if there is none. */
        fun todaysVerse(payload: String?, today: String): WidgetVerse? {
            if (payload.isNullOrEmpty()) return null
            return try {
                val json = JSONObject(payload)
                // A payload from a newer app this widget cannot read.
                if (json.optInt("version") != PAYLOAD_VERSION) return null
                val verses = json.getJSONArray("verses")
                for (i in 0 until verses.length()) {
                    val verse = verses.getJSONObject(i)
                    if (verse.optString("date") == today) {
                        return WidgetVerse(
                            text = verse.getString("text"),
                            reference = verse.getString("reference"),
                            translation = verse.getString("translation"),
                        )
                    }
                }
                null
            } catch (e: JSONException) {
                null
            }
        }
    }
}
