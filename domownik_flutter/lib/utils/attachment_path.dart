const _knownExtensions = {
  "image/jpeg": "jpg",
  "image/png": "png",
  "image/webp": "webp",
  "image/heic": "heic",
  "application/pdf": "pdf",
};

/// Lower-case extension without the dot. The storage path only allows `[a-z0-9]{1,5}`.
String attachmentExtension({required String mimeType, required String fileName}) {
  final known = _knownExtensions[mimeType.toLowerCase()];
  if (known != null) return known;
  final dot = fileName.lastIndexOf(".");
  if (dot != -1) {
    final ext = fileName.substring(dot + 1).toLowerCase();
    if (RegExp(r"^[a-z0-9]{1,5}$").hasMatch(ext)) return ext;
  }
  return "bin";
}

/// `attachments/<space>/<id>.<ext>`, the only shape the server accepts.
String attachmentStoragePath({required String spaceId, required String fileId, required String extension}) =>
    "attachments/$spaceId/$fileId.$extension";
