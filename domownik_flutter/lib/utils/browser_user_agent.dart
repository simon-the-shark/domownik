/// The user agent of the phone's own browser, from the user agent of its embedded WebView. Some sites (and
/// reCAPTCHA's scoring) treat a WebView worse than the browser, and the only difference they see is the user agent:
///
/// - iOS WKWebView leaves out Safari's `Version/x.y … Safari/604.1`;
/// - Android System WebView adds `; wv` and `Version/4.0`, which Chrome doesn't send.
///
/// A user agent that already looks like a browser comes back unchanged.
String browserUserAgent(String webViewUserAgent) {
  final ios = _iosVersion.firstMatch(webViewUserAgent);
  if (ios != null) {
    if (webViewUserAgent.contains("Safari/")) return webViewUserAgent;
    final mobile = _iosMobile.firstMatch(webViewUserAgent);
    if (mobile == null) return webViewUserAgent;
    final version = "${ios.group(1)}.${ios.group(2) ?? "0"}";
    return "${webViewUserAgent.substring(0, mobile.start)}Version/$version ${mobile.group(0)} Safari/604.1"
        "${webViewUserAgent.substring(mobile.end)}";
  }
  if (webViewUserAgent.contains("Android")) {
    return webViewUserAgent.replaceFirst(_androidWv, "").replaceFirst(_androidVersion, "");
  }
  return webViewUserAgent;
}

/// `iPhone OS 18_6` / `CPU OS 18_6` (iPad).
final _iosVersion = RegExp(r"(?:iPhone|CPU) OS (\d+)(?:_(\d+))?");

/// `Mobile/15E148`, where Safari puts its version before and `Safari/…` after.
final _iosMobile = RegExp(r"Mobile/\w+");

final _androidWv = RegExp(r"; wv(?=\))");
final _androidVersion = RegExp(r"Version/[\d.]+ ");
