/// Matches the server attachment endpoint (15 MB).
abstract class AttachmentConfig {
  static const maxBytes = 15 * 1024 * 1024;

  /// Files of a deleted attachment (or of a deleted record) stay this long, so undo can bring them back. Longer than
  /// the undo snackbar is visible.
  static const deletedFilesGrace = Duration(minutes: 1);
}
