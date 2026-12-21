import "dart:typed_data";

/// A photo or PDF sent to the model.
typedef AiFile = ({String name, String mimeType, Uint8List bytes});

/// A language model that answers with a JSON object shaped by a schema. The household inbox and the app's assistant
/// (`AssistantEndpoint`) use it; tests use a fake.
abstract interface class AiModel {
  /// The model's answer for [prompt] and [files], or null when it gave none. Throws [AiException] when the service
  /// can't be reached or refuses.
  Future<Map<String, Object?>?> ask({
    required String instruction,
    required String prompt,
    required Map<String, Object?> schema,
    List<AiFile> files = const [],
  });
}

class AiException implements Exception {
  const AiException(this.message);

  final String message;

  @override
  String toString() => "AiException: $message";
}
