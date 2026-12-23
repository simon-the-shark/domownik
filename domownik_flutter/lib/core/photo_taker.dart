import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:image_picker/image_picker.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../config/assistant_config.dart";
import "../config/attachment_config.dart";
import "../models/pending_attachment.dart";
import "logger.dart";
import "sentry.dart";

part "photo_taker.g.dart";

/// Photos from the camera or the gallery, scaled down and re-encoded as JPEG (so the type holds even for a HEIC
/// original).
class PhotoTaker {
  /// The camera is offered on phones only.
  bool get isSupported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// A new photo that fills a form: attached to the record, and read by the assistant on the server. Null when cancelled
  /// or impossible.
  Future<PendingAttachment?> take({double maxSide = AssistantConfig.maxPhotoSide}) async =>
      isSupported ? _pick(ImageSource.camera, maxSide: maxSide, quality: AssistantConfig.photoQuality) : null;

  /// A photo the person already has. Null when cancelled or impossible.
  Future<PendingAttachment?> choose({double maxSide = AttachmentConfig.maxPhotoSide}) =>
      _pick(ImageSource.gallery, maxSide: maxSide, quality: AttachmentConfig.photoQuality);

  Future<PendingAttachment?> _pick(ImageSource source, {required double maxSide, required int quality}) async {
    try {
      final photo = await ImagePicker().pickImage(
        source: source,
        maxWidth: maxSide,
        maxHeight: maxSide,
        imageQuality: quality,
        requestFullMetadata: false,
      );
      if (photo == null) return null;
      return PendingAttachment(fileName: photo.name, mimeType: "image/jpeg", bytes: await photo.readAsBytes());
    } on MissingPluginException catch (e, stackTrace) {
      appLogger.warning("Photos are not available here", e, stackTrace);
      return null;
    } on PlatformException catch (e, stackTrace) {
      reportError(e, stackTrace, message: "Getting a photo failed");
      return null;
    }
  }
}

@Riverpod(keepAlive: true)
PhotoTaker photoTaker(Ref ref) => PhotoTaker();
