import "package:flutter/services.dart";

/// The storage shared with the macOS desktop widgets, their redrawing and the links they open
/// (`macos/Runner/WidgetBridge.swift`): `home_widget` supports phones only. Used through `HomeWidgets`.
abstract class MacWidgetBridge {
  static const _channel = MethodChannel("dev.kowalinski.domownik/widgets");

  static Future<String?> read(String key) => _channel.invokeMethod<String>("read", {"key": key});

  /// Reads the value and removes it in one step.
  static Future<String?> take(String key) => _channel.invokeMethod<String>("take", {"key": key});

  static Future<void> write(String key, String? value) =>
      _channel.invokeMethod<void>("write", {"key": key, "value": value});

  static Future<void> redraw() => _channel.invokeMethod<void>("redraw");

  /// Calls [onLink] with every `domownik://` link, first the one that started the app, and [onQueued] when a widget
  /// leaves a command while the app is running.
  static Future<void> listen({required void Function(Uri link) onLink, required void Function() onQueued}) async {
    void open(String link) {
      final uri = Uri.tryParse(link);
      if (uri != null) onLink(uri);
    }

    _channel.setMethodCallHandler((call) async {
      switch ((call.method, call.arguments)) {
        case ("link", final String link):
          open(link);
        case ("queued", _):
          onQueued();
      }
    });
    final waiting = await _channel.invokeListMethod<String>("takeLinks");
    waiting?.forEach(open);
  }
}
