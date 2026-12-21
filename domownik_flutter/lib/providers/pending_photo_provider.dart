import "package:riverpod_annotation/riverpod_annotation.dart";

import "../models/pending_attachment.dart";

part "pending_photo_provider.g.dart";

/// The photo taken with the camera button, waiting for the form it was sorted to. Kept only in memory: the form that
/// opens takes it once, attaches it and fills itself from it.
@Riverpod(keepAlive: true)
class PendingPhoto extends _$PendingPhoto {
  @override
  PendingAttachment? build() => null;

  void put(PendingAttachment photo) => state = photo;

  /// The waiting photo, now cleared.
  PendingAttachment? take() {
    final photo = state;
    state = null;
    return photo;
  }
}
