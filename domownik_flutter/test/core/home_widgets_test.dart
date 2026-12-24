import "package:domownik/config/shortcuts_config.dart";
import "package:domownik/core/home_widgets.dart";
import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:flutter_test/flutter_test.dart";

/// Stands in for macos/Runner/WidgetBridge.swift.
class _FakeBridge {
  _FakeBridge() {
    _messenger.setMockMethodCallHandler(_channel, _handle);
    addTearDown(() => _messenger.setMockMethodCallHandler(_channel, null));
  }

  static const _channel = MethodChannel("dev.kowalinski.domownik/widgets");
  static TestDefaultBinaryMessenger get _messenger => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  final stored = <String, String>{};
  List<String> waitingLinks = [];
  var redraws = 0;

  Future<Object?> _handle(MethodCall call) async {
    final arguments = call.arguments is Map
        ? (call.arguments as Map).cast<String, String?>()
        : const <String, String?>{};
    final key = arguments["key"] ?? "";
    switch (call.method) {
      case "read":
        return stored[key];
      case "take":
        return stored.remove(key);
      case "write":
        final value = arguments["value"];
        value == null ? stored.remove(key) : stored[key] = value;
      case "redraw":
        redraws++;
      case "takeLinks":
        return waitingLinks;
    }
    return null;
  }

  /// A call from the native side.
  Future<void> send(String method, [Object? arguments]) => _messenger.handlePlatformMessage(
    _channel.name,
    _channel.codec.encodeMethodCall(MethodCall(method, arguments)),
    (_) {},
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group("on a Mac", () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.macOS);
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test("stores what the widgets show and redraws them", () async {
      final bridge = _FakeBridge();

      await HomeWidgets.publish("{}");
      expect(bridge.stored, {ShortcutsConfig.snapshotKey: "{}"});
      await HomeWidgets.publish(null);
      expect(bridge.stored, isEmpty);
      expect(bridge.redraws, 2);
    });

    test("empties the queue and puts a failed one back ahead of newer commands", () async {
      final bridge = _FakeBridge()..stored[ShortcutsConfig.queueKey] = "a";

      expect(await HomeWidgets.takeQueue(), "a");
      expect(await HomeWidgets.takeQueue(), null);
      bridge.stored[ShortcutsConfig.queueKey] = "b";
      await HomeWidgets.putBack("a");
      expect(bridge.stored[ShortcutsConfig.queueKey], "a\nb");
    });

    test("opens the link that started the app, then the later ones, and hears of new commands", () async {
      final bridge = _FakeBridge()..waitingLinks = ["domownik://app/shopping"];
      final links = <String>[];
      var queued = 0;

      await HomeWidgets.listen(onLink: (link) => links.add(link.path), onQueued: () => queued++);
      await bridge.send("link", "domownik://app/calendar");
      await bridge.send("queued");

      expect(links, ["/shopping", "/calendar"]);
      expect(queued, 1);
    });
  });

  test("does nothing on Windows", () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final bridge = _FakeBridge();

    await HomeWidgets.publish("{}");
    expect(await HomeWidgets.takeQueue(), null);
    expect(bridge.stored, isEmpty);
    debugDefaultTargetPlatformOverride = null;
  });
}
