import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:image_picker/image_picker.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../config/assistant_config.dart";
import "../models/pending_attachment.dart";
import "logger.dart";
import "sentry.dart";

part "photo_taker.g.dart";

/// Takes the photos that fill the forms: attached to the record, and read by the assistant on the server.
class PhotoTaker {
  /// The camera is offered on phones only.
  bool get isSupported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// A new photo, scaled down and re-encoded as JPEG (so the type holds even for a HEIC original), or null when
  /// cancelled or impossible.
  Future<PendingAttachment?> take() async {
    if (!isSupported) return null;
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: AssistantConfig.maxPhotoSide,
        maxHeight: AssistantConfig.maxPhotoSide,
        imageQuality: AssistantConfig.photoQuality,
        requestFullMetadata: false,
      );
      if (photo == null) return null;
      return PendingAttachment(fileName: photo.name, mimeType: "image/jpeg", bytes: await photo.readAsBytes());
    } on MissingPluginException catch (e, stackTrace) {
      appLogger.warning("The camera is not available here", e, stackTrace);
      return null;
    } on PlatformException catch (e, stackTrace) {
      reportError(e, stackTrace, message: "Taking a photo failed");
      return null;
    }
  }
}

@Riverpod(keepAlive: true)
PhotoTaker photoTaker(Ref ref) => PhotoTaker();
