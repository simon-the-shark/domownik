const _knownExtensions = {
  "image/jpeg": "jpg",
  "image/png": "png",
  "image/webp": "webp",
  "image/heic": "heic",
  "application/pdf": "pdf",
};

const _mimeTypes = {
  "jpg": "image/jpeg",
  "jpeg": "image/jpeg",
  "png": "image/png",
  "webp": "image/webp",
  "heic": "image/heic",
  "gif": "image/gif",
  "pdf": "application/pdf",
  "txt": "text/plain",
  "csv": "text/csv",
  "doc": "application/msword",
  "docx": "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
  "xls": "application/vnd.ms-excel",
  "xlsx": "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
  "odt": "application/vnd.oasis.opendocument.text",
  "ods": "application/vnd.oasis.opendocument.spreadsheet",
  "zip": "application/zip",
};

/// The type of a file picked with any extension, so sharing it opens the right app.
String attachmentMimeType(String fileName) {
  final dot = fileName.lastIndexOf(".");
  final ext = dot == -1 ? "" : fileName.substring(dot + 1).toLowerCase();
  return _mimeTypes[ext] ?? "application/octet-stream";
}

/// Whether a file of this type is shown as a picture.
bool isPhoto(String mimeType) => mimeType.toLowerCase().startsWith("image/");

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
