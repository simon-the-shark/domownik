import "package:url_launcher/url_launcher.dart";

/// Opens [url] outside the app (the browser, or the bank's app when it claims the link). False when nothing could.
Future<bool> openExternalUrl(Uri url) => launchUrl(url, mode: LaunchMode.externalApplication);
