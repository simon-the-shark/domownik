import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart";
import "package:image_picker/image_picker.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "logger.dart";
import "sentry.dart";

part "text_scanner.g.dart";

/// Where the photo to read comes from.
enum ScanSource { camera, gallery }

/// Reads the text of a photo on the phone (ML Kit, offline; Android and iOS only). The text never leaves the phone.
class TextScanner {
  /// ML Kit runs only on Android and iOS.
  bool get isSupported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// The photo's text, or null when cancelled, unsupported or unreadable.
  Future<String?> scan(ScanSource source) async {
    if (!isSupported) return null;
    final recognizer = TextRecognizer();
    try {
      final photo = await ImagePicker().pickImage(
        source: source == ScanSource.camera ? ImageSource.camera : ImageSource.gallery,
      );
      if (photo == null) return null;
      final recognized = await recognizer.processImage(InputImage.fromFilePath(photo.path));
      return recognized.text;
    } on MissingPluginException catch (e, stackTrace) {
      appLogger.warning("Text recognition is not available here", e, stackTrace);
      return null;
    } on PlatformException catch (e, stackTrace) {
      reportError(e, stackTrace, message: "Reading a photo failed");
      return null;
    } finally {
      await recognizer.close();
    }
  }
}

@Riverpod(keepAlive: true)
TextScanner textScanner(Ref ref) => TextScanner();
