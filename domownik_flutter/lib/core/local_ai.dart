import "dart:async";
import "dart:convert";

import "package:flutter/foundation.dart";
import "package:flutter_edge_ai/flutter_edge_ai.dart";
import "package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../config/ai_config.dart";
import "logger.dart";

part "local_ai.g.dart";

/// The on-device language model (Gemma 4 E2B) that checks what the photo readers found. The only file that talks to
/// `flutter_edge_ai`. It runs on the phone: the photo and its text never leave it. The model (about 2.6 GB) is
/// downloaded once from Settings; until then, and on the web and desktop, nothing here is available.
abstract interface class LocalAi {
  /// The model runs on this phone (Android or iOS, arm64).
  bool get isSupported;

  /// Size of the download, in bytes.
  int get downloadSize;

  Future<bool> isInstalled();

  /// Downloads the model; [onProgress] gets 0-100. Throws [DownloadCancelledException] when [cancel] is used.
  Future<void> install({required ValueChanged<int> onProgress, required CancelToken cancel});

  Future<void> remove();

  /// One answer to [prompt] (with the JPEG `photo`, when there is one) as a JSON object matching [schema],
  /// or null when the model is not ready, fails or takes too long. [instruction] is the system instruction.
  Future<Map<String, Object?>?> ask({
    required String instruction,
    required String prompt,
    required Map<String, Object?> schema,
    Uint8List? photo,
  });

  /// Frees the model's memory now (the app went to the background).
  Future<void> release();
}

@Riverpod(keepAlive: true)
LocalAi localAi(Ref ref) {
  final ai = EdgeLocalAi();
  ref.onDispose(() => unawaited(ai.release()));
  return ai;
}

/// [LocalAi] on `flutter_edge_ai` with its LiteRT-LM engine.
class EdgeLocalAi implements LocalAi {
  static final _variant = LiteRtLmModels.gemma4E2bIt.generic;

  Future<void>? _initialized;
  InferenceModel? _model;
  Timer? _releaseTimer;
  Future<void> _queue = Future.value();

  @override
  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS) &&
      _variant.backendsHere.isNotEmpty;

  @override
  int get downloadSize => _variant.file.sizeBytes;

  Future<void> _init() => _initialized ??= FlutterEdgeAi.initialize(inferenceEngines: [const LiteRtLmEngine()]);

  /// Ids the library may store the model under: its file name, with or without the extension.
  Set<String> get _ids {
    final file = _variant.file.installFilename;
    final dot = file.lastIndexOf(".");
    return {file, if (dot > 0) file.substring(0, dot)};
  }

  @override
  Future<bool> isInstalled() async {
    if (!isSupported) return false;
    await _init();
    final installed = await FlutterEdgeAi.listInstalledModels();
    return installed.any(_ids.contains);
  }

  @override
  Future<void> install({required ValueChanged<int> onProgress, required CancelToken cancel}) async {
    await _init();
    await FlutterEdgeAi.installModelFromCatalog(_variant).withProgress(onProgress).withCancelToken(cancel).install();
  }

  @override
  Future<void> remove() async {
    await release();
    await _init();
    for (final id in await FlutterEdgeAi.listInstalledModels()) {
      if (_ids.contains(id)) await FlutterEdgeAi.uninstallModel(id);
    }
  }

  @override
  Future<Map<String, Object?>?> ask({
    required String instruction,
    required String prompt,
    required Map<String, Object?> schema,
    Uint8List? photo,
  }) {
    // One answer at a time: the model holds one conversation in memory.
    final answer = _queue.then((_) => _ask(instruction, prompt, schema, photo));
    _queue = answer.then((_) {}, onError: (Object _) {});
    return answer;
  }

  Future<Map<String, Object?>?> _ask(
    String instruction,
    String prompt,
    Map<String, Object?> schema,
    Uint8List? photo,
  ) async {
    if (!await isInstalled()) return null;
    _releaseTimer?.cancel();
    final watch = Stopwatch()..start();
    InferenceModelSession? session;
    try {
      // Installing again only marks the downloaded file active; it downloads nothing.
      if (!FlutterEdgeAi.hasActiveModel()) await FlutterEdgeAi.installModelFromCatalog(_variant).install();
      final model = _model = await FlutterEdgeAi.getActiveModel(
        maxTokens: AiConfig.contextTokens,
        supportImage: true,
        maxNumImages: 1,
      );
      final format = ResponseFormat.jsonSchema(schema);
      // Where the engine cannot constrain the answer, the prompt asks for JSON and the answer is parsed leniently.
      final constrained = model.refusalFor(format) == null;
      session = await model.openSession(
        systemInstruction: instruction,
        enableVisionModality: photo != null,
        topK: 1,
        maxOutputTokens: AiConfig.maxAnswerTokens,
        responseFormat: constrained ? format : null,
      );
      final text = prompt.length > AiConfig.maxTextChars ? prompt.substring(0, AiConfig.maxTextChars) : prompt;
      final message = switch (photo) {
        final bytes? => Message.withImage(text: text, imageBytes: bytes, isUser: true),
        null => Message.text(text: text, isUser: true),
      };
      await session.addQueryChunk(message);
      final reply = await session.getResponse().timeout(AiConfig.answerTimeout);
      appLogger.info("Local AI answered in ${watch.elapsedMilliseconds} ms (constrained: $constrained)");
      return decodeJsonObject(reply);
    } on TimeoutException {
      appLogger.warning("Local AI took longer than ${AiConfig.answerTimeout.inSeconds} s");
      unawaited(session?.stopGeneration());
      return null;
    } on Exception catch (e, stackTrace) {
      // Not reported to Sentry: an old phone running out of memory is expected, and the form works without it.
      appLogger.warning("Local AI failed", e, stackTrace);
      return null;
    } finally {
      await session?.close();
      _releaseTimer = Timer(AiConfig.releaseAfter, () => unawaited(release()));
    }
  }

  @override
  Future<void> release() async {
    _releaseTimer?.cancel();
    final model = _model;
    _model = null;
    if (model != null && !model.isClosed) await model.close();
  }
}

/// The JSON object in a model's [reply]: the whole reply, or the part between the first "{" and the last "}" when the
/// model wrapped it in text or a code block. Null when there is none.
@visibleForTesting
Map<String, Object?>? decodeJsonObject(String reply) {
  final start = reply.indexOf("{");
  final end = reply.lastIndexOf("}");
  if (start < 0 || end <= start) return null;
  try {
    final json = jsonDecode(reply.substring(start, end + 1));
    return json is Map<String, Object?> ? json : null;
  } on FormatException {
    return null;
  }
}
