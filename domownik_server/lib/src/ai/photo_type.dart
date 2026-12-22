import "dart:typed_data";

/// The MIME type of a photo by its first bytes, or null when it is not one the model reads. The gallery gives PNG for
/// screenshots even when the app asks for JPEG.
String? photoType(Uint8List bytes) {
  bool at(int offset, String text) =>
      bytes.length >= offset + text.length && String.fromCharCodes(bytes, offset, offset + text.length) == text;
  if (bytes.length > 3 && bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) return "image/jpeg";
  if (at(0, "\x89PNG")) return "image/png";
  if (at(0, "RIFF") && at(8, "WEBP")) return "image/webp";
  if (at(4, "ftyp") && (at(8, "heic") || at(8, "heix") || at(8, "mif1"))) return "image/heic";
  return null;
}
