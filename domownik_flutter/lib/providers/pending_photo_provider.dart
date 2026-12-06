import "package:riverpod_annotation/riverpod_annotation.dart";

part "pending_photo_provider.g.dart";

/// The text of the photo taken with the camera button, waiting for the form it was sorted to. Kept only in memory:
/// the form that opens takes it once.
@Riverpod(keepAlive: true)
class PendingPhoto extends _$PendingPhoto {
  @override
  String? build() => null;

  void put(String text) => state = text;

  /// The waiting text, now cleared.
  String? take() {
    final text = state;
    state = null;
    return text;
  }
}
