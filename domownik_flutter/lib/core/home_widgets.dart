import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:home_widget/home_widget.dart";

import "../config/shortcuts_config.dart";
import "logger.dart";
import "mac_widget_bridge.dart";

/// Home-screen widgets (on a Mac: desktop widgets) and the storage they share with Siri / Assistant intents. Does
/// nothing on web, Windows and Linux; never fails the caller.
abstract class HomeWidgets {
  static bool get supported =>
      !kIsWeb &&
      switch (defaultTargetPlatform) {
        TargetPlatform.android || TargetPlatform.iOS || TargetPlatform.macOS => true,
        _ => false,
      };

  static bool get _mac => defaultTargetPlatform == TargetPlatform.macOS;

  static Future<void> init() => _guard(() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) await HomeWidget.setAppGroupId(ShortcutsConfig.appGroupId);
  });

  /// Macs only: links from the widgets and word of a command left while the app is running. Phones open links by
  /// themselves, and there the app is never in front of a widget.
  static Future<void> listen({required void Function(Uri link) onLink, required void Function() onQueued}) =>
      _guard(() async {
        if (_mac) await MacWidgetBridge.listen(onLink: onLink, onQueued: onQueued);
      });

  /// Takes the commands waiting in the queue and leaves it empty.
  static Future<String?> takeQueue() => _guard(() async {
    if (_mac) return MacWidgetBridge.take(ShortcutsConfig.queueKey);
    final queue = await _read(ShortcutsConfig.queueKey);
    if (queue != null && queue.isNotEmpty) await _write(ShortcutsConfig.queueKey, null);
    return queue;
  });

  /// Returns commands taken with [takeQueue] that could not be applied, ahead of any that came since.
  static Future<void> putBack(String queue) => _guard(() async {
    final since = await _read(ShortcutsConfig.queueKey);
    await _write(ShortcutsConfig.queueKey, since == null || since.isEmpty ? queue : "$queue\n$since");
  });

  /// Stores what the widgets show and redraws them; null empties them.
  static Future<void> publish(String? snapshot) => _guard(() async {
    await _write(ShortcutsConfig.snapshotKey, snapshot);
    if (_mac) return MacWidgetBridge.redraw();
    for (final name in ShortcutsConfig.widgetNames) {
      await HomeWidget.updateWidget(name: name, androidName: name, iOSName: name);
    }
  });

  static Future<String?> _read(String key) => _mac ? MacWidgetBridge.read(key) : HomeWidget.getWidgetData<String>(key);

  static Future<void> _write(String key, String? value) =>
      _mac ? MacWidgetBridge.write(key, value) : HomeWidget.saveWidgetData<String>(key, value);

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
