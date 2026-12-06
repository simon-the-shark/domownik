import "dart:typed_data";

/// A file chosen before the record it belongs to has an id. Stored with the record on save.
class PendingAttachment {
  const PendingAttachment({required this.fileName, required this.mimeType, required this.bytes});

  final String fileName;
  final String mimeType;
  final Uint8List bytes;
}
