import "../config/shortcuts_config.dart";

/// A file another app shared into Domownik.
typedef SharedFile = ({String path, String? mimeType});

/// What was shared, sorted by where it goes.
sealed class SharedContent {
  const SharedContent();
}

/// A link: read as a recipe.
final class SharedLink extends SharedContent {
  const SharedLink(this.url);

  final Uri url;
}

/// Files (a PDF invoice, a photo of a receipt) or text (an e-receipt): into "Do przejrzenia".
final class SharedDocuments extends SharedContent {
  const SharedDocuments({required this.files, this.text});

  final List<SharedFile> files;
  final String? text;
}

final _link = RegExp(r"https?://[^\s<>]+", caseSensitive: false);

/// Sorts what came in. Text that is only a link (maybe with a page title around it) is a [SharedLink]; null when
/// nothing usable came: also for the app's own links (a tapped widget), which receive_sharing_intent reports like
/// shares on Android and which the router opens.
SharedContent? classifyShared({required List<SharedFile> files, required String text}) {
  final message = text.trim();
  if (files.isEmpty) {
    if (message.isEmpty || message.startsWith(ShortcutsConfig.deepLinkBase)) return null;
    final links = _link.allMatches(message).toList();
    final rest = message.replaceAll(_link, "").trim();
    if (links.length == 1 && !rest.contains("\n") && rest.length <= _titleLength) {
      final url = Uri.tryParse(links.single.group(0)!);
      if (url != null) return SharedLink(url);
    }
  }
  return SharedDocuments(files: files, text: message.isEmpty ? null : message);
}

/// A page title shared together with a link ("Szarlotka babci – Kwestia Smaku https://…").
const _titleLength = 160;

/// A percent sign that starts no code: the name is plain ("50% rabatu.pdf"), not an encoded address.
final _strayPercent = RegExp("%(?![0-9A-Fa-f]{2})");

/// The file name at the end of [path].
String sharedFileName(String path) {
  final name = path.split("/").lastWhere((part) => part.isNotEmpty, orElse: () => path);
  if (name.contains(_strayPercent)) return name;
  try {
    return Uri.decodeComponent(name);
  } on FormatException {
    // Codes that are not text: also a plain name.
    return name;
  }
}

/// The MIME type a share did not state, from the file name.
String sharedMimeType(SharedFile file) {
  if (file.mimeType case final mime? when mime.contains("/") && !mime.endsWith("/*")) return mime;
  final name = file.path.toLowerCase();
  return switch (name.substring(name.lastIndexOf(".") + 1)) {
    "pdf" => "application/pdf",
    "jpg" || "jpeg" => "image/jpeg",
    "png" => "image/png",
    "heic" => "image/heic",
    "webp" => "image/webp",
    "txt" => "text/plain",
    "html" || "htm" => "text/html",
    _ => "application/octet-stream",
  };
}
