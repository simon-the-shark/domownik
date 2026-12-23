/// Matches the server attachment endpoint (15 MB).
abstract class AttachmentConfig {
  static const maxBytes = 15 * 1024 * 1024;

  /// Longest side of an attached photo, in pixels, and its JPEG quality (0-100).
  static const maxPhotoSide = 3072.0;
  static const photoQuality = 85;

  /// Longest side of a profile photo, in pixels: shown small, downloaded by every phone.
  static const maxProfilePhotoSide = 512.0;

  /// Files of a deleted attachment (or of a deleted record) stay this long, so undo can bring them back. Longer than
  /// the undo snackbar is visible.
  static const deletedFilesGrace = Duration(minutes: 1);
}
