import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  /// A click on a desktop widget (`domownik://app/<route>`).
  override func application(_ application: NSApplication, open urls: [URL]) {
    WidgetBridge.shared.open(urls)
    super.application(application, open: urls)
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }
}
