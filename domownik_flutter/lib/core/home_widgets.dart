import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:home_widget/home_widget.dart";

import "../config/shortcuts_config.dart";
import "logger.dart";

/// Home-screen widgets and the storage they share with Siri / Assistant intents. Does nothing on web and desktop;
/// never fails the caller.
abstract class HomeWidgets {
  static bool get supported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  static Future<void> init() => _guard(() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) await HomeWidget.setAppGroupId(ShortcutsConfig.appGroupId);
  });

  /// Takes the commands waiting in the queue and leaves it empty.
  static Future<String?> takeQueue() => _guard(() async {
    final queue = await HomeWidget.getWidgetData<String>(ShortcutsConfig.queueKey);
    if (queue != null && queue.isNotEmpty) await HomeWidget.saveWidgetData<String>(ShortcutsConfig.queueKey, null);
    return queue;
  });

  /// Returns commands taken with [takeQueue] that could not be applied, ahead of any that came since.
  static Future<void> putBack(String queue) => _guard(() async {
    final since = await HomeWidget.getWidgetData<String>(ShortcutsConfig.queueKey);
    await HomeWidget.saveWidgetData<String>(
      ShortcutsConfig.queueKey,
      since == null || since.isEmpty ? queue : "$queue\n$since",
    );
  });

  /// Stores what the widgets show and redraws them; null empties them.
  static Future<void> publish(String? snapshot) => _guard(() async {
    await HomeWidget.saveWidgetData<String>(ShortcutsConfig.snapshotKey, snapshot);
    for (final name in ShortcutsConfig.widgetNames) {
      await HomeWidget.updateWidget(name: name, androidName: name, iOSName: name);
    }
  });

  static Future<T?> _guard<T>(Future<T?> Function() action) async {
    if (!supported) return null;
    try {
      return await action();
    } on MissingPluginException catch (error, stackTrace) {
      appLogger.warning("Home widgets are not available here", error, stackTrace);
    } on PlatformException catch (error, stackTrace) {
      appLogger.warning("Home widgets failed", error, stackTrace);
    }
    return null;
  }
}
