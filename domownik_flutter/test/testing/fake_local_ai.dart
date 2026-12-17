import "package:domownik/core/local_ai.dart";
import "package:flutter/foundation.dart";
import "package:flutter_edge_ai/flutter_edge_ai.dart" show CancelToken;

/// The on-device assistant without a model: `answer` gives the JSON object for a question (null: it did not answer).
/// Unsupported by default, as on the web; `ready` makes it downloaded.
class FakeLocalAi implements LocalAi {
  FakeLocalAi({this.answer, bool ready = false}) : _installed = ready, isSupported = ready;

  final Map<String, Object?>? Function(String prompt)? answer;
  bool _installed;

  @override
  final bool isSupported;

  /// The prompts asked, in order.
  final prompts = <String>[];

  /// Photos sent with them.
  final photos = <Uint8List?>[];

  @override
  int get downloadSize => 2583085056;

  @override
  Future<bool> isInstalled() async => _installed;

  @override
  Future<void> install({required ValueChanged<int> onProgress, required CancelToken cancel}) async {
    onProgress(100);
    _installed = true;
  }

  @override
  Future<void> remove() async => _installed = false;

  @override
  Future<Map<String, Object?>?> ask({
    required String instruction,
    required String prompt,
    required Map<String, Object?> schema,
    Uint8List? photo,
  }) async {
    prompts.add(prompt);
    photos.add(photo);
    return answer?.call(prompt);
  }

  @override
  Future<void> release() async {}
}
