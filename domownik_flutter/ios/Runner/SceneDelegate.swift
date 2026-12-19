import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  /// Scheme of the app's own links: home-screen widgets and `ShortcutsConfig.deepLinkBase`.
  private static let appScheme = "domownik"

  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    // A cold start from a widget brings its link in `connectionOptions`. Flutter forwards that link only when no plugin
    // claims the scene connection, and receive_sharing_intent (1.9.0) claims every connection, links that aren't
    // shares included, so the app opened on Today. Our own links are handed over the way a link to the running app
    // arrives (`scene(_:openURLContexts:)`, where that plugin lets them through), before the first frame:
    // `EarlyDeepLink` keeps the link until the router exists.
    let links = connectionOptions.urlContexts.filter { $0.url.scheme == SceneDelegate.appScheme }
    if !links.isEmpty {
      self.scene(scene, openURLContexts: links)
    }
  }
}
