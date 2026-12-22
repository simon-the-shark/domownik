/// The assistant on the server (Gemini, through `core/assistant.dart`) and the photos sent to it.
abstract class AssistantConfig {
  /// Longest wait for an answer, the upload of the photo included. Longer than the server's own limit for Gemini.
  static const timeout = Duration(seconds: 60);

  /// Longest side of a photo, in pixels, and its JPEG quality (0-100): small print stays readable, the file is about
  /// 1 MB (the server takes up to 5 MB).
  static const maxPhotoSide = 2048.0;
  static const photoQuality = 85;

  /// Previous requests of one conversation about packing rules sent along with a new one.
  static const maxEarlierRequests = 5;
}
