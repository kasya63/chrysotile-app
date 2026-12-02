package kz.chrysotile.chrysotile_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import kotlin.concurrent.thread

/**
 * Home-screen widget «Хризотил КМ»: three latest news. Loads the feed by
 * itself (every 30 min by the system, and when the app asks after a refresh).
 * A tap opens the article via chrysotile://open/post/<id>.
 */
class NewsWidgetProvider : AppWidgetProvider() {

    private data class Item(val id: Int, val title: String, val time: String)

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val pending = goAsync()
        thread {
            try {
                val items = load()
                for (id in ids) {
                    manager.updateAppWidget(id, render(context, items))
                }
            } finally {
                pending.finish()
            }
        }
    }

    private fun load(): List<Item> = try {
        val conn = URL(FEED_URL).openConnection() as HttpURLConnection
        conn.connectTimeout = 8000
        conn.readTimeout = 8000
        conn.setRequestProperty("Accept", "application/json")
        val body = conn.inputStream.bufferedReader().use { it.readText() }
        conn.disconnect()
        val arr = JSONObject(body).optJSONArray("items")
        (0 until minOf(3, arr?.length() ?: 0)).map { i ->
            val o = arr!!.getJSONObject(i)
            val date = o.optString("date")
            Item(
                id = o.optInt("id"),
                title = o.optString("title"),
                time = date.substringAfter('T', "").take(5),
            )
        }
    } catch (e: Exception) {
        emptyList()
    }

    private fun render(context: Context, items: List<Item>): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.news_widget)
        val rows = listOf(
            Triple(R.id.row1, R.id.title1, R.id.time1),
            Triple(R.id.row2, R.id.title2, R.id.time2),
            Triple(R.id.row3, R.id.title3, R.id.time3),
        )
        views.setViewVisibility(R.id.empty, if (items.isEmpty()) View.VISIBLE else View.GONE)
        rows.forEachIndexed { i, (row, title, time) ->
            val item = items.getOrNull(i)
            if (item == null) {
                views.setViewVisibility(row, View.GONE)
            } else {
                views.setViewVisibility(row, View.VISIBLE)
                views.setTextViewText(title, item.title)
                views.setTextViewText(time, item.time)
                views.setOnClickPendingIntent(row, openIntent(context, "post/${item.id}", i + 1))
            }
        }
        views.setTextViewText(R.id.updated, items.firstOrNull()?.time?.let { "↻ $it" } ?: "")
        views.setOnClickPendingIntent(R.id.header, openIntent(context, "", 0))
        return views
    }

    private fun openIntent(context: Context, path: String, code: Int): PendingIntent {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse("chrysotile://open/$path"))
            .setClass(context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        return PendingIntent.getActivity(
            context,
            code,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    companion object {
        private const val FEED_URL =
            "https://chrysotile.kz/wp-json/chrysotile/v1/feed?per_page=3"
    }
}
