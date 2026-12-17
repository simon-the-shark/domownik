package dev.kowalinski.domownik

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject

/**
 * Home-screen widgets. The app writes what they show as JSON under [SNAPSHOT], already worded in its language
 * (lib/utils/home_widget_snapshot.dart); here it is only laid out. Taps open the app through `domownik://app/…`
 * links; ticking off a shopping row or a task is written to the [QUEUE] the app applies when it next opens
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

  /** The widget's size in dp: width and height as the launcher shows it in portrait. */
  fun size(manager: AppWidgetManager, id: Int): Pair<Int, Int> {
    val options = manager.getAppWidgetOptions(id)
    return Pair(
        options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH),
        options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT),
    )
  }

  /**
   * How many rows of [rowDimen] fit under the header of a widget [heightDp] tall; at least [least]. An unknown
   * height (0, before the launcher reports it) gets [fallback].
   */
  fun rowsThatFit(context: Context, heightDp: Int, rowDimen: Int, least: Int, fallback: Int): Int {
    if (heightDp <= 0) return fallback
    val res = context.resources
    val density = res.displayMetrics.density
    val padding = res.getDimension(R.dimen.widget_padding) / density
    val header = res.getDimension(R.dimen.widget_header_height) / density
    val row = res.getDimension(rowDimen) / density
    return maxOf(least, ((heightDp - 2 * padding - header) / row).toInt())
  }

  /** The first rows of [rows] that fit in [limit], and how many are left out ("+N" takes the last place). */
  fun fitting(rows: JSONArray?, limit: Int, total: Int? = null): Pair<List<JSONObject>, Int> {
    val all = mutableListOf<JSONObject>()
    for (i in 0 until (rows?.length() ?: 0)) rows?.optJSONObject(i)?.let(all::add)
    val count = total ?: all.size
    if (count <= limit) return Pair(all.take(limit), 0)
    val shown = all.take(maxOf(limit - 1, 0))
    return Pair(shown, count - shown.size)
  }

  /** Shows "+N" in [moreId], or hides it. */
  fun more(views: RemoteViews, moreId: Int, hidden: Int) {
    views.setTextViewText(moreId, if (hidden > 0) "+$hidden" else "")
    views.setViewVisibility(moreId, if (hidden > 0) View.VISIBLE else View.GONE)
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

/** A widget drawn again when the person resizes it, so it shows as many rows as fit. */
abstract class SizedWidget : HomeWidgetProvider() {
  override fun onAppWidgetOptionsChanged(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetId: Int,
      newOptions: Bundle,
  ) {
    onUpdate(context, appWidgetManager, intArrayOf(appWidgetId), HomeWidgetPlugin.getData(context))
  }
}

/**
 * The shopping list; tapping a row ticks it off, the title opens the list, "+" opens it ready to type. When everything
 * is bought it shows "Wszystko kupione" and a "Dodaj" button instead of empty space.
 */
class ShoppingWidget : SizedWidget() {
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
        val count = shopping.optInt("count")
        val add = shopping.optJSONObject("add")
        views.setTextViewText(R.id.title, shopping.optString("title"))
        views.setTextViewText(R.id.count, if (count > 0) count.toString() else "")
        views.setOnClickPendingIntent(R.id.widget_root, WidgetData.open(context, shopping.optString("open")))
        views.setOnClickPendingIntent(R.id.header, WidgetData.open(context, shopping.optString("open")))
        views.removeAllViews(R.id.rows)
        if (count == 0) {
          views.setViewVisibility(R.id.add, View.GONE)
          views.setViewVisibility(R.id.empty_box, View.VISIBLE)
          views.setTextViewText(R.id.empty, shopping.optString("empty"))
          views.setTextViewText(R.id.empty_add, add?.optString("label") ?: "")
          views.setViewVisibility(R.id.empty_add, if (add != null) View.VISIBLE else View.GONE)
          views.setOnClickPendingIntent(R.id.empty_add, WidgetData.open(context, add?.optString("open")))
          WidgetData.more(views, R.id.more, 0)
        } else {
          views.setViewVisibility(R.id.empty_box, View.GONE)
          views.setViewVisibility(R.id.add, if (add != null) View.VISIBLE else View.GONE)
          views.setOnClickPendingIntent(R.id.add, WidgetData.open(context, add?.optString("open")))
          if (add != null) views.setContentDescription(R.id.add, add.optString("label"))
          val (_, height) = WidgetData.size(appWidgetManager, id)
          val limit = WidgetData.rowsThatFit(context, height, R.dimen.widget_row_height, least = 2, fallback = 4)
          val (rows, hidden) = WidgetData.fitting(shopping.optJSONArray("rows"), limit, count)
          for (row in rows) {
            val item = RemoteViews(context.packageName, R.layout.widget_row_check)
            item.setTextViewText(R.id.label, row.optString("label"))
            item.setTextViewText(R.id.detail, row.optString("detail"))
            item.setOnClickPendingIntent(R.id.row, checkIntent(context, row.optString("id")))
            views.addView(R.id.rows, item)
          }
          WidgetData.more(views, R.id.more, hidden)
        }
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
    const val ACTION_CHECK = "dev.kowalinski.domownik.widget.CHECK"
    const val EXTRA_ID = "id"
  }
}

/**
 * "Dziś": one list, most pressing first (tasks due today or overdue, then supplies and deadlines of the coming week),
 * as many rows as fit. Empty sections are not shown; with nothing at all, it says what comes next.
 */
class TodayWidget : SizedWidget() {
  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    val today = WidgetData.snapshot(widgetData)?.optJSONObject("today")
    for (id in appWidgetIds) {
      val views = RemoteViews(context.packageName, R.layout.widget_today)
      if (today != null) {
        views.setTextViewText(R.id.title, today.optString("title"))
        views.setTextViewText(R.id.date, today.optString("date"))
        views.setOnClickPendingIntent(R.id.widget_root, WidgetData.open(context, today.optString("open")))
        views.removeAllViews(R.id.rows)
        val all = today.optJSONArray("rows")
        if (all == null || all.length() == 0) {
          views.setViewVisibility(R.id.empty_box, View.VISIBLE)
          views.setTextViewText(R.id.empty, today.optString("empty"))
          val next = today.optString("next")
          views.setTextViewText(R.id.next, next)
          views.setViewVisibility(R.id.next, if (next.isEmpty()) View.GONE else View.VISIBLE)
          WidgetData.more(views, R.id.more, 0)
        } else {
          views.setViewVisibility(R.id.empty_box, View.GONE)
          val (_, height) = WidgetData.size(appWidgetManager, id)
          val limit = WidgetData.rowsThatFit(context, height, R.dimen.widget_line_height, least = 2, fallback = 4)
          val (rows, hidden) = WidgetData.fitting(all, limit)
          for (row in rows) {
            val item = RemoteViews(context.packageName, R.layout.widget_row_today)
            item.setImageViewResource(
                R.id.dot,
                when (row.optString("kind")) {
                  "supply" -> R.drawable.widget_dot_supply
                  "deadline" -> R.drawable.widget_dot_deadline
                  else -> R.drawable.widget_dot_task
                },
            )
            item.setTextViewText(R.id.label, row.optString("label"))
            item.setTextViewText(R.id.detail, row.optString("detail"))
            item.setTextColor(
                R.id.detail,
                context.getColor(
                    if (row.optBoolean("urgent")) R.color.widget_danger else R.color.widget_ink_muted,
                ),
            )
            item.setOnClickPendingIntent(R.id.row, WidgetData.open(context, row.optString("open")))
            views.addView(R.id.rows, item)
          }
          WidgetData.more(views, R.id.more, hidden)
        }
      }
      appWidgetManager.updateAppWidget(id, views)
    }
  }
}

/**
 * "Zadania": my and shared tasks still to do, overdue first, as many as fit; tapping a row ticks it off, the header
 * opens the tasks. Tasks without a due date are listed only when the app's setting says so (decided by the app).
 */
class TasksWidget : SizedWidget() {
  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    val tasks = WidgetData.snapshot(widgetData)?.optJSONObject("tasks")
    for (id in appWidgetIds) {
      val views = RemoteViews(context.packageName, R.layout.widget_tasks)
      if (tasks != null) {
        val count = tasks.optInt("count")
        views.setTextViewText(R.id.title, tasks.optString("title"))
        views.setTextViewText(R.id.count, if (count > 0) count.toString() else "")
        views.setOnClickPendingIntent(R.id.widget_root, WidgetData.open(context, tasks.optString("open")))
        views.setOnClickPendingIntent(R.id.header, WidgetData.open(context, tasks.optString("open")))
        views.removeAllViews(R.id.rows)
        if (count == 0) {
          views.setViewVisibility(R.id.empty_box, View.VISIBLE)
          views.setTextViewText(R.id.empty, tasks.optString("empty"))
          WidgetData.more(views, R.id.more, 0)
        } else {
          views.setViewVisibility(R.id.empty_box, View.GONE)
          val (_, height) = WidgetData.size(appWidgetManager, id)
          val limit = WidgetData.rowsThatFit(context, height, R.dimen.widget_row_height, least = 2, fallback = 4)
          val (rows, hidden) = WidgetData.fitting(tasks.optJSONArray("rows"), limit, count)
          for (row in rows) {
            val item = RemoteViews(context.packageName, R.layout.widget_row_check)
            item.setTextViewText(R.id.label, row.optString("label"))
            item.setTextViewText(R.id.detail, row.optString("detail"))
            item.setTextColor(
                R.id.detail,
                context.getColor(
                    if (row.optBoolean("urgent")) R.color.widget_danger else R.color.widget_ink_muted,
                ),
            )
            item.setOnClickPendingIntent(R.id.row, doneIntent(context, row.optString("id")))
            views.addView(R.id.rows, item)
          }
          WidgetData.more(views, R.id.more, hidden)
        }
      }
      appWidgetManager.updateAppWidget(id, views)
    }
  }

  override fun onReceive(context: Context, intent: Intent) {
    if (intent.action != ACTION_DONE) return super.onReceive(context, intent)
    val taskId = intent.getStringExtra(EXTRA_ID) ?: return
    WidgetData.enqueue(context, JSONObject().put("op", "task.done").put("id", taskId))
    // Drawn without the row at once; the app redraws from the database when it next opens.
    val prefs = HomeWidgetPlugin.getData(context)
    val snapshot = WidgetData.snapshot(prefs)
    val tasks = snapshot?.optJSONObject("tasks")
    val rows = tasks?.optJSONArray("rows")
    if (snapshot != null && tasks != null && rows != null) {
      val left = JSONArray()
      for (i in 0 until rows.length()) {
        val row = rows.optJSONObject(i) ?: continue
        if (row.optString("id") != taskId) left.put(row)
      }
      tasks.put("rows", left)
      tasks.put("count", maxOf(0, tasks.optInt("count") - (rows.length() - left.length())))
      prefs.edit().putString(WidgetData.SNAPSHOT, snapshot.toString()).apply()
    }
    WidgetData.refresh(context, TasksWidget::class.java)
  }

  private fun doneIntent(context: Context, taskId: String): PendingIntent =
      PendingIntent.getBroadcast(
          context,
          taskId.hashCode(),
          Intent(context, TasksWidget::class.java).apply {
            action = ACTION_DONE
            putExtra(EXTRA_ID, taskId)
          },
          PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
      )

  companion object {
    const val ACTION_DONE = "dev.kowalinski.domownik.widget.TASK_DONE"
    const val EXTRA_ID = "id"
  }
}

/** "Terminy": days left to the nearest deadline in big type; from a wider size, the ones after it too. */
class DeadlinesWidget : SizedWidget() {
  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    val deadlines = WidgetData.snapshot(widgetData)?.optJSONObject("deadlines")
    for (id in appWidgetIds) {
      val views = RemoteViews(context.packageName, R.layout.widget_deadlines)
      if (deadlines != null) {
        views.setTextViewText(R.id.title, deadlines.optString("title"))
        views.setOnClickPendingIntent(R.id.widget_root, WidgetData.open(context, deadlines.optString("open")))
        val nearest = deadlines.optJSONObject("nearest")
        val (width, _) = WidgetData.size(appWidgetManager, id)
        val density = context.resources.displayMetrics.density
        val wide = width >= context.resources.getDimension(R.dimen.widget_deadlines_list_width) / density
        val rows = deadlines.optJSONArray("rows")
        val showList = wide && nearest != null && rows != null && rows.length() > 0
        if (nearest == null) {
          views.setTextViewText(R.id.value, "")
          views.setTextViewText(R.id.unit, "")
          views.setTextViewText(R.id.label, deadlines.optString("empty"))
          views.setTextViewText(R.id.more, "")
        } else {
          views.setTextViewText(R.id.value, nearest.optString("value"))
          views.setTextColor(
              R.id.value,
              context.getColor(
                  if (nearest.optBoolean("urgent")) R.color.widget_danger else R.color.widget_on_mustard_soft,
              ),
          )
          views.setTextViewText(R.id.unit, nearest.optString("unit"))
          views.setViewVisibility(R.id.unit, if (nearest.optString("unit").isEmpty()) View.GONE else View.VISIBLE)
          views.setTextViewText(R.id.label, nearest.optString("label"))
          // The list on the right says the same in detail.
          views.setTextViewText(R.id.more, if (showList) "" else deadlines.optString("more"))
        }
        views.removeAllViews(R.id.list)
        views.setViewVisibility(R.id.list, if (showList) View.VISIBLE else View.GONE)
        if (showList) {
          for (i in 0 until rows!!.length()) {
            val row = rows.optJSONObject(i) ?: continue
            val item = RemoteViews(context.packageName, R.layout.widget_row_deadline)
            item.setTextViewText(R.id.label, row.optString("label"))
            item.setTextViewText(R.id.detail, row.optString("detail"))
            if (row.optBoolean("urgent")) item.setTextColor(R.id.detail, context.getColor(R.color.widget_danger))
            views.addView(R.id.list, item)
          }
        }
      }
      appWidgetManager.updateAppWidget(id, views)
    }
  }
}

/** The month's balance (a tick in place of "0,00 zł" when settled) and a button for a quick expense. */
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
        val settled = balance.optBoolean("settled")
        views.setTextViewText(R.id.title, balance.optString("title"))
        views.setViewVisibility(R.id.settled, if (settled) View.VISIBLE else View.GONE)
        views.setTextViewText(R.id.label, balance.optString("label"))
        views.setInt(R.id.label, "setMaxLines", if (settled) 2 else 1)
        // Kept (empty) when settled: it holds the space above the button.
        views.setTextViewText(R.id.amount, if (settled) "" else balance.optString("amount"))
        views.setTextViewText(R.id.expense, expense.optString("label"))
        views.setOnClickPendingIntent(R.id.widget_root, WidgetData.open(context, balance.optString("open")))
        views.setOnClickPendingIntent(R.id.expense, WidgetData.open(context, expense.optString("open")))
      }
      appWidgetManager.updateAppWidget(id, views)
    }
  }
}
