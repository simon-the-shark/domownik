import "package:flutter/widgets.dart";

/// Keeps a link that opens the app before the router exists.
///
/// On iOS a cold start from a home-screen widget or a `domownik://` link reaches Flutter as a "push route" message
/// once the first frame is drawn (see `BootSplash`; `ios/Runner/SceneDelegate.swift` makes sure it is sent), while
/// `bootstrap()` is still opening the database. With no router listening yet, Flutter dropped it and the app opened on
/// Today. Created first thing in `bootstrap()`; [take] hands the link to the router as its initial location.
class EarlyDeepLink with WidgetsBindingObserver {
  EarlyDeepLink() {
    WidgetsBinding.instance.addObserver(this);
  }

  Uri? _uri;

  @override
  Future<bool> didPushRouteInformation(RouteInformation routeInformation) async {
    _uri = routeInformation.uri;
    return true;
  }

  /// Stops listening and returns the link that came in meanwhile as an app location ("/shopping"), or null.
  String? take() {
    WidgetsBinding.instance.removeObserver(this);
    final uri = _uri;
    return uri == null ? null : locationOf(uri);
  }
}

/// The app location of [uri]: `domownik://app/shopping?x=1` and `/shopping?x=1` are both "/shopping?x=1".
String locationOf(Uri uri) =>
    Uri(path: uri.path.isEmpty ? "/" : uri.path, query: uri.hasQuery ? uri.query : null).toString();
