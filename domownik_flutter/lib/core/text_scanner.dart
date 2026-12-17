import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart";
import "package:image_picker/image_picker.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../config/scan_config.dart";
import "../models/pending_attachment.dart";
import "../models/scanned_photo.dart";
import "logger.dart";
import "sentry.dart";

part "text_scanner.g.dart";

/// Where the photo to read comes from.
enum ScanSource { camera, gallery }

/// Reads the text of a photo on the phone (ML Kit, offline; Android and iOS only). The text never leaves the phone; the
/// photo itself goes with the scan, so the form can keep it as an attachment of the record.
class TextScanner {
  /// ML Kit runs only on Android and iOS.
  bool get isSupported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// The photo's text and the photo, or null when cancelled, unsupported or unreadable.
  ///
  /// The photo is scaled down before reading: a full-size iPhone photo (up to 48 Mpx) made ML Kit run out of memory
  /// and the system closed the app. Text on a receipt or a box stays readable at [ScanConfig.maxPhotoSide].
  Future<ScannedPhoto?> scan(ScanSource source) async {
    if (!isSupported) return null;
    final XFile? photo;
    try {
      photo = await ImagePicker().pickImage(
        source: source == ScanSource.camera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: ScanConfig.maxPhotoSide,
        maxHeight: ScanConfig.maxPhotoSide,
        imageQuality: ScanConfig.photoQuality,
        requestFullMetadata: false,
      );
    } on MissingPluginException catch (e, stackTrace) {
      appLogger.warning("The camera is not available here", e, stackTrace);
      return null;
    } on PlatformException catch (e, stackTrace) {
      reportError(e, stackTrace, message: "Taking a photo failed");
      return null;
    }
    if (photo == null) return null;
    appLogger.info("Reading a photo (${source.name})");
    final recognizer = TextRecognizer();
    try {
      final recognized = await recognizer.processImage(InputImage.fromFilePath(photo.path));
      // Re-encoded as JPEG by the picker (ScanConfig.photoQuality), so the type holds even for a HEIC original.
      final file = PendingAttachment(fileName: photo.name, mimeType: "image/jpeg", bytes: await photo.readAsBytes());
      return (text: recognized.text, file: file);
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
