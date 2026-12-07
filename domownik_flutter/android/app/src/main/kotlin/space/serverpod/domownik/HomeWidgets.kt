package space.serverpod.domownik

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject

/**
 * Home-screen widgets. The app writes what they show as JSON under [SNAPSHOT], already worded in its language
 * (lib/utils/home_widget_snapshot.dart); here it is only laid out. Taps open the app through `domownik://app/…`
 * links; ticking off a shopping row is written to the [QUEUE] the app applies when it next opens
 * (lib/providers/quick_commands_provider.dart).
 */
object WidgetData {
  const val SNAPSHOT = "domownik.snapshot"
  const val QUEUE = "domownik.queue"

  fun snapshot(prefs: SharedPreferences): JSONObject? =
      prefs.getString(SNAPSHOT, null)?.let { runCatching { JSONObject(it) }.getOrNull() }

  /** Opens the app at [link] (a `domownik://app/…` route). */
  fun open(context: Context, link: String?): PendingIntent {
    val intent =
        Intent(Intent.ACTION_VIEW, link?.let(Uri::parse), context, MainActivity::class.java).apply {
          flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
    return PendingIntent.getActivity(
        context,
        (link ?: "").hashCode(),
        intent,
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )
  }

  /** Appends one command (a JSON line) for the app. */
  fun enqueue(context: Context, command: JSONObject) {
    val prefs = HomeWidgetPlugin.getData(context)
    val queue = prefs.getString(QUEUE, null)
    val line = command.toString()
    prefs.edit().putString(QUEUE, if (queue.isNullOrEmpty()) line else "$queue\n$line").apply()
  }

  /** Fills [containerId] with one row per item of [rows]. */
  fun fillRows(context: Context, views: RemoteViews, containerId: Int, emptyId: Int, section: JSONObject?) {
    views.removeAllViews(containerId)
    val rows = section?.optJSONArray("rows") ?: JSONArray()
    for (i in 0 until rows.length()) {
      val row = rows.optJSONObject(i) ?: continue
      val item = RemoteViews(context.packageName, R.layout.widget_row)
      item.setTextViewText(R.id.label, row.optString("label"))
      item.setTextViewText(R.id.detail, row.optString("detail"))
      views.addView(containerId, item)
    }
    views.setTextViewText(emptyId, section?.optString("empty") ?: "")
    views.setViewVisibility(emptyId, if (rows.length() == 0) View.VISIBLE else View.GONE)
  }

  fun refresh(context: Context, provider: Class<*>) {
    val manager = AppWidgetManager.getInstance(context)
    val ids = manager.getAppWidgetIds(ComponentName(context, provider))
    if (ids.isEmpty()) return
    context.sendBroadcast(
        Intent(context, provider).apply {
          action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
          putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
        },
    )
  }
}

/** The shopping list; tapping a row ticks it off, the title opens the list. */
class ShoppingWidget : HomeWidgetProvider() {
  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    val shopping = WidgetData.snapshot(widgetData)?.optJSONObject("shopping")
    for (id in appWidgetIds) {
      val views = RemoteViews(context.packageName, R.layout.widget_shopping)
      if (shopping != null) {
        views.setTextViewText(R.id.title, shopping.optString("title"))
        val count = shopping.optInt("count")
        views.setTextViewText(R.id.count, if (count > 0) count.toString() else "")
        views.setTextViewText(R.id.more, shopping.optString("more"))
        views.setOnClickPendingIntent(R.id.header, WidgetData.open(context, shopping.optString("open")))
        views.removeAllViews(R.id.rows)
        val rows = shopping.optJSONArray("rows") ?: JSONArray()
        for (i in 0 until rows.length()) {
          val row = rows.optJSONObject(i) ?: continue
          val item = RemoteViews(context.packageName, R.layout.widget_row_check)
          item.setTextViewText(R.id.label, row.optString("label"))
          item.setTextViewText(R.id.detail, row.optString("detail"))
          item.setOnClickPendingIntent(R.id.row, checkIntent(context, row.optString("id")))
          views.addView(R.id.rows, item)
        }
        views.setTextViewText(R.id.empty, shopping.optString("empty"))
        views.setViewVisibility(R.id.empty, if (rows.length() == 0) View.VISIBLE else View.GONE)
      }
      appWidgetManager.updateAppWidget(id, views)
    }
  }

  override fun onReceive(context: Context, intent: Intent) {
    if (intent.action != ACTION_CHECK) return super.onReceive(context, intent)
    val itemId = intent.getStringExtra(EXTRA_ID) ?: return
    WidgetData.enqueue(context, JSONObject().put("op", "shopping.check").put("id", itemId))
    // Drawn without the row at once; the app redraws from the database when it next opens.
    val prefs = HomeWidgetPlugin.getData(context)
    val snapshot = WidgetData.snapshot(prefs)
    val shopping = snapshot?.optJSONObject("shopping")
    val rows = shopping?.optJSONArray("rows")
    if (snapshot != null && shopping != null && rows != null) {
      val left = JSONArray()
      for (i in 0 until rows.length()) {
        val row = rows.optJSONObject(i) ?: continue
        if (row.optString("id") != itemId) left.put(row)
      }
      shopping.put("rows", left)
      shopping.put("count", maxOf(0, shopping.optInt("count") - (rows.length() - left.length())))
      prefs.edit().putString(WidgetData.SNAPSHOT, snapshot.toString()).apply()
    }
    WidgetData.refresh(context, ShoppingWidget::class.java)
  }

  private fun checkIntent(context: Context, itemId: String): PendingIntent =
      PendingIntent.getBroadcast(
          context,
          itemId.hashCode(),
          Intent(context, ShoppingWidget::class.java).apply {
            action = ACTION_CHECK
            putExtra(EXTRA_ID, itemId)
          },
          PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
      )

  companion object {
    const val ACTION_CHECK = "space.serverpod.domownik.widget.CHECK"
    const val EXTRA_ID = "id"
  }
}

/** Tasks for today, diabetes supplies and the nearest deadlines. */
class TodayWidget : HomeWidgetProvider() {
  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    val snapshot = WidgetData.snapshot(widgetData)
    for (id in appWidgetIds) {
      val views = RemoteViews(context.packageName, R.layout.widget_today)
      if (snapshot != null) {
        val sections =
            listOf(
                Triple("tasks", R.id.tasks_title, Pair(R.id.tasks_rows, R.id.tasks_empty)),
                Triple("supplies", R.id.supplies_title, Pair(R.id.supplies_rows, R.id.supplies_empty)),
                Triple("deadlines", R.id.deadlines_title, Pair(R.id.deadlines_rows, R.id.deadlines_empty)),
            )
        for ((key, titleId, ids) in sections) {
          val section = snapshot.optJSONObject(key)
          views.setTextViewText(titleId, section?.optString("title") ?: "")
          views.setOnClickPendingIntent(titleId, WidgetData.open(context, section?.optString("open")))
          WidgetData.fillRows(context, views, ids.first, ids.second, section)
        }
      }
      appWidgetManager.updateAppWidget(id, views)
    }
  }
}

/** The month's balance and a button for a quick expense. */
class BalanceWidget : HomeWidgetProvider() {
  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    val snapshot = WidgetData.snapshot(widgetData)
    val balance = snapshot?.optJSONObject("balance")
    val expense = snapshot?.optJSONObject("expense")
    for (id in appWidgetIds) {
      val views = RemoteViews(context.packageName, R.layout.widget_balance)
      if (balance != null && expense != null) {
        views.setTextViewText(R.id.title, balance.optString("title"))
        views.setTextViewText(R.id.label, balance.optString("label"))
        views.setTextViewText(R.id.amount, balance.optString("amount"))
        views.setTextViewText(R.id.expense, expense.optString("label"))
        views.setOnClickPendingIntent(R.id.widget_root, WidgetData.open(context, balance.optString("open")))
        views.setOnClickPendingIntent(R.id.expense, WidgetData.open(context, expense.optString("open")))
      }
      appWidgetManager.updateAppWidget(id, views)
    }
  }
}
