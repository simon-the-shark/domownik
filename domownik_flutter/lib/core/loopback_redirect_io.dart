import "dart:async";
import "dart:convert";
import "dart:io";

import "../config/browser_sign_in_config.dart";
import "../models/browser_page.dart";
import "logger.dart";

/// Listens on this computer's own address until the browser brings Google's answer ([isAnswer]) and returns it.
/// [onListening] opens the browser, once there is someone to answer it. Ends with a [TimeoutException] after
/// `BrowserSignInConfig.timeout`, and with null when [stopped] completes first.
Future<Uri?> waitForRedirect({
  required bool Function(Uri address) isAnswer,
  required BrowserPage page,
  required Future<void> Function() onListening,
  required Future<void> stopped,
}) async {
  final server = await HttpServer.bind(BrowserSignInConfig.host, BrowserSignInConfig.port);
  final answer = Completer<Uri>();
  final requests = server.listen((request) async {
    final address = request.uri;
    final expected = request.method == "GET" && !answer.isCompleted && isAnswer(address);
    try {
      await _reply(request.response, expected ? page : null);
    } on Exception catch (error, stackTrace) {
      // The browser may close the connection early; the answer it brought still counts.
      appLogger.warning("Could not answer the browser", error, stackTrace);
    }
    if (expected && !answer.isCompleted) answer.complete(address);
  });
  try {
    await onListening();
    return await Future.any<Uri?>([answer.future, stopped.then((_) => null)]).timeout(BrowserSignInConfig.timeout);
  } finally {
    await requests.cancel();
    await server.close(force: true);
  }
}

Future<void> _reply(HttpResponse response, BrowserPage? page) {
  response
    ..statusCode = page == null ? HttpStatus.notFound : HttpStatus.ok
    ..persistentConnection = false
    ..headers.contentType = ContentType.html
    ..headers.set(HttpHeaders.cacheControlHeader, "no-store")
    ..headers.set("Referrer-Policy", "no-referrer");
  if (page != null) {
    const escape = HtmlEscape();
    final title = escape.convert(page.title);
    response.write("""
<!doctype html>
<html>
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width">
<meta name="color-scheme" content="light dark">
<title>$title</title>
</head>
<body style="font-family: system-ui, sans-serif; text-align: center; padding: 20vh 24px 0">
<h1>$title</h1>
<p>${escape.convert(page.message)}</p>
</body>
</html>
""");
  }
  return response.close();
}

/// Opens [url] in the browser on Linux, where no plugin of ours does.
Future<void> openWithDesktop(Uri url) => Process.run("xdg-open", ["$url"]);
