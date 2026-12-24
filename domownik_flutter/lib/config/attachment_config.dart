/// Matches the server attachment endpoint (15 MB).
abstract class AttachmentConfig {
  static const maxBytes = 15 * 1024 * 1024;

  /// Files up to this size (profile photos, most scans) go to the server in the call itself, larger ones straight to
  /// the storage. Matches the server.
  static const maxCallBytes = 5 * 1024 * 1024;

  /// A direct upload gets this long. Without a limit one to an address that can't be reached never ends, and keeps the
  /// files after it from going.
  static const directUploadTimeout = Duration(minutes: 3);

  /// Longest side of an attached photo, in pixels, and its JPEG quality (0-100).
  static const maxPhotoSide = 3072.0;
  static const photoQuality = 85;

  /// Longest side of a profile photo, in pixels: shown small, downloaded by every phone.
  static const maxProfilePhotoSide = 512.0;

  /// A profile photo that could not be downloaded is asked for again after this long.
  static const profilePhotoRetryDelay = Duration(minutes: 1);

  /// Files of a deleted attachment (or of a deleted record) stay this long, so undo can bring them back. Longer than
  /// the undo snackbar is visible.
  static const deletedFilesGrace = Duration(minutes: 1);

  /// Shared preferences key of the deleted files that are still to go (path by attachment id and when it was deleted).
  static const deletedFilesKey = "attachments.deleted";

  /// The server is asked this long to delete a file; then the household was probably left or changed.
  static const deletedFilesMaxAge = Duration(days: 30);
}
