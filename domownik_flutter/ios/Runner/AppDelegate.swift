import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    keepDataOutOfBackups()
    // Reminders (flutter_local_notifications) are shown also while the app is open.
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Leaves the directory of the local database and the attachments (path_provider's application support directory) out of
  /// iCloud and computer backups. A phone restored with an old copy of the database never gets back what it wrote after
  /// the copy: the sync server takes it for something the phone still has. Without the copy everything comes from the
  /// server. Set on the directory, so it also covers the files SQLite adds later.
  private func keepDataOutOfBackups() {
    do {
      var directory = try FileManager.default.url(
        for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
      var values = URLResourceValues()
      values.isExcludedFromBackup = true
      try directory.setResourceValues(values)
    } catch {
      NSLog("Could not leave the local data out of backups: \(error)")
    }
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
