/// Ways into the app from outside it: icon shortcuts, home-screen widgets, Siri / Google Assistant and sharing.
abstract class ShortcutsConfig {
  /// iOS App Group shared by the app, its widget extension, its share extension and Siri intents. Android keeps the
  /// same data in the app's own preferences.
  static const appGroupId = "group.dev.kowalinski.domownik";

  /// Commands left by widgets and voice assistants while the app was closed (JSON lines).
  static const queueKey = "domownik.queue";

  /// What the widgets show, as JSON prepared by the app (labels already translated).
  static const snapshotKey = "domownik.snapshot";

  /// Widget kinds: Android `AppWidgetProvider` class names and iOS WidgetKit kinds.
  static const widgetNames = ["ShoppingWidget", "TodayWidget", "TasksWidget", "DeadlinesWidget", "BalanceWidget"];

  /// How long the widgets wait for the data to settle before they are redrawn.
  static const publishDelay = Duration(seconds: 2);

  /// Rows each widget list gets at most; the widget shows as many as fit its size.
  static const shoppingRows = 8;
  static const todayRows = 10;
  static const taskRows = 12;

  /// Deadlines the "Terminy" widget lists after the nearest one.
  static const deadlineRows = 3;

  /// Supplies to buy and deadlines show on "Dziś" this many days ahead.
  static const todayHorizonDays = 7;

  /// Longest shared text kept in the inbox.
  static const sharedTextLength = 2000;

  /// Scheme and host of links that open the app (widget buttons, Google Assistant); a route location follows.
  static const deepLinkBase = "domownik://app";

  /// Icon shortcut types (long press on the app icon).
  static const actionCamera = "camera";
  static const actionShopping = "shopping";
  static const actionExpense = "expense";
}
