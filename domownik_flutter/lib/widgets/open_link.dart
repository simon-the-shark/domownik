import "dart:async";

import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../core/link_opener.dart";
import "../i18n/strings.g.dart";
import "../utils/web_address.dart";
import "copy_text.dart";

/// Opens the web page [link] in the browser. When that can't be done, puts the link on the clipboard and says so.
void openLink(BuildContext context, String link) => unawaited(_open(context, link));

Future<void> _open(BuildContext context, String link) async {
  final uri = webAddress(link);
  final opened = uri != null && await ProviderScope.containerOf(context, listen: false).read(linkOpenerProvider)(uri);
  if (!opened && context.mounted) copyText(context, link, message: context.t.common.openLinkFailed);
}
