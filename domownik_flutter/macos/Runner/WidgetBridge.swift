import Cocoa
import FlutterMacOS
import WidgetKit

/// What `home_widget` does on phones, for the desktop widgets (target DomownikWidgets), which it does not support:
/// the storage shared with them and their redrawing. It also passes on `domownik://` links, which Flutter opens by
/// itself on phones only. The Dart side: lib/core/mac_widget_bridge.dart.
final class WidgetBridge {
  static let shared = WidgetBridge()

  /// Starts with the team id: such a group needs no provisioning profile. Same as in DomownikWidgets.swift.
  private static let group = "KWQW4NSRZ4.dev.kowalinski.domownik"

  private let defaults = UserDefaults(suiteName: WidgetBridge.group)
  private var channel: FlutterMethodChannel?
  /// Links that came before Dart asked for them; nil once it has, and they go straight through.
  private var waitingLinks: [String]? = []

  func attach(to messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "dev.kowalinski.domownik/widgets", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in self?.handle(call, result: result) }
    self.channel = channel

    // Posted by the widgets after a row is ticked off.
    CFNotificationCenterAddObserver(
      CFNotificationCenterGetDarwinNotifyCenter(), nil,
      { _, _, _, _, _ in
        DispatchQueue.main.async { WidgetBridge.shared.channel?.invokeMethod("queued", arguments: nil) }
      },
      "\(WidgetBridge.group).queue" as CFString, nil, .deliverImmediately)
  }

  func open(_ urls: [URL]) {
    for link in urls.filter({ $0.scheme == "domownik" }).map(\.absoluteString) {
      if waitingLinks == nil {
        channel?.invokeMethod("link", arguments: link)
      } else {
        waitingLinks?.append(link)
      }
    }
  }

  private func handle(_ call: FlutterMethodCall, result: FlutterResult) {
    let arguments = call.arguments as? [String: Any]
    switch call.method {
    case "read":
      result((arguments?["key"] as? String).flatMap { defaults?.string(forKey: $0) })
    case "take":
      // In one step: a row ticked off between a separate read and write would be lost.
      defaults?.synchronize()
      let value = (arguments?["key"] as? String).flatMap { key -> String? in
        defer { defaults?.removeObject(forKey: key) }
        return defaults?.string(forKey: key)
      }
      result(value)
    case "write":
      guard let key = arguments?["key"] as? String else {
        result(FlutterError(code: "no-key", message: "write needs a key", details: nil))
        return
      }
      if let value = arguments?["value"] as? String {
        defaults?.set(value, forKey: key)
      } else {
        defaults?.removeObject(forKey: key)
      }
      result(nil)
    case "redraw":
      WidgetCenter.shared.reloadAllTimelines()
      result(nil)
    case "takeLinks":
      result(waitingLinks ?? [])
      waitingLinks = nil
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
