import "package:domownik_server/src/ai/ai_model.dart";

/// Answers every question with [answer], or fails.
class FakeAiModel implements AiModel {
  FakeAiModel(this.answer, {this.fails = false});

  final Map<String, Object?>? answer;
  final bool fails;
  final prompts = <String>[];
  final schemas = <Map<String, Object?>>[];
  final files = <List<AiFile>>[];

  @override
  Future<Map<String, Object?>?> ask({
    required String instruction,
    required String prompt,
    required Map<String, Object?> schema,
    List<AiFile> files = const [],
  }) async {
    if (fails) throw const AiException("timeout");
    prompts.add(prompt);
    schemas.add(schema);
    this.files.add(files);
    return answer;
  }
}
