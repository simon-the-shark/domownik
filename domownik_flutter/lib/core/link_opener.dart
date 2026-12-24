import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:url_launcher/url_launcher.dart";

import "logger.dart";

part "link_opener.g.dart";

/// Opens a web page outside the app, in the browser or the app the page belongs to. False when nothing could.
typedef LinkOpener = Future<bool> Function(Uri uri);

/// Overridden in tests.
@Riverpod(keepAlive: true)
LinkOpener linkOpener(Ref ref) => (uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Exception catch (error, stackTrace) {
    appLogger.warning("Could not open a link", error, stackTrace);
    return false;
  }
};
