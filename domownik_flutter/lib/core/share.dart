import "dart:convert";

import "package:flutter/services.dart";
import "package:share_plus/share_plus.dart";

import "logger.dart";
import "sentry.dart";

/// The system share sheet (a message, a file for a spreadsheet). Never fails the caller: without support it logs.
abstract class AppShare {
  static Future<void> text(String text, {String? subject}) => _share(ShareParams(text: text, subject: subject));

  /// Shares raw bytes, e.g. an .xlsx workbook or a stored photo.
  static Future<void> bytesFile(Uint8List bytes, {required String name, required String mimeType}) => _share(
    ShareParams(
      files: [XFile.fromData(bytes, mimeType: mimeType, name: name)],
      fileNameOverrides: [name],
    ),
  );

  /// Shares a UTF-8 text file, e.g. a CSV export.
  static Future<void> textFile(String content, {required String name, required String mimeType}) => _share(
    ShareParams(
      files: [XFile.fromData(utf8.encode(content), mimeType: mimeType, name: name)],
      fileNameOverrides: [name],
    ),
  );

  static Future<void> _share(ShareParams params) async {
    try {
      await SharePlus.instance.share(params);
    } on MissingPluginException catch (e, stackTrace) {
      appLogger.warning("Sharing is not available here", e, stackTrace);
    } on PlatformException catch (e, stackTrace) {
      reportError(e, stackTrace, message: "Sharing failed");
    }
  }
}
