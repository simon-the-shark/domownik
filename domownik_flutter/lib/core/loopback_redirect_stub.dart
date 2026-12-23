import "../models/browser_page.dart";

/// The web signs in with its own redirect and cannot listen on a port.
Future<Uri?> waitForRedirect({
  required bool Function(Uri address) isAnswer,
  required BrowserPage page,
  required Future<void> Function() onListening,
  required Future<void> stopped,
}) => throw UnsupportedError("No local address on the web");

Future<void> openWithDesktop(Uri url) => throw UnsupportedError("No desktop on the web");
