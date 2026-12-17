import "package:riverpod_annotation/riverpod_annotation.dart";

import "../models/scanned_photo.dart";

part "pending_photo_provider.g.dart";

/// The photo taken with the camera button (its text and the file), waiting for the form it was sorted to. Kept only in
/// memory: the form that opens takes it once, fills itself from the text and attaches the photo.
@Riverpod(keepAlive: true)
class PendingPhoto extends _$PendingPhoto {
  @override
  ScannedPhoto? build() => null;

  void put(ScannedPhoto photo) => state = photo;

  /// The waiting photo, now cleared.
  ScannedPhoto? take() {
    final photo = state;
    state = null;
    return photo;
  }
}
