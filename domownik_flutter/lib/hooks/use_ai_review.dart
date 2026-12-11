import "dart:async";

import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../core/local_ai.dart";
import "../core/logger.dart";
import "../models/ai_field.dart";
import "../providers/local_ai_provider.dart";
import "../utils/ai_review.dart";

/// The on-device assistant's check of one form, see [useAiReview].
class AiReview {
  const AiReview({
    required this.running,
    required this.fields,
    required this.usingAi,
    required this.start,
    required this.pick,
  });

  /// The assistant is looking at the photo.
  final bool running;

  /// What it said about each field, after it answered.
  final List<AiField> fields;

  /// For each field key: the form holds the assistant's version.
  final Map<String, bool> usingAi;

  /// Runs `review` with the assistant in the background (nothing when there is none); a new start drops an
  /// unfinished one.
  final void Function(Future<List<AiField>?> Function(LocalAi ai) review) start;

  /// The person picked a version of a field.
  final void Function(AiField field, {required bool useAi}) pick;
}

/// Checks a form filled from a photo with the on-device assistant, without making the person wait: the form shows
/// the rules' result at once and changes when the answer comes. Filled-in and corrected fields take the assistant's
/// version unless the person already changed them; for a conflict the rules' version stays until the person picks.
AiReview useAiReview(WidgetRef ref) {
  final assistant = ref.watch(aiAssistantProvider);
  final running = useState(false);
  final fields = useState<List<AiField>>(const []);
  final usingAi = useState<Map<String, bool>>(const {});
  final run = useRef(0);
  final context = useContext();

  void start(Future<List<AiField>?> Function(LocalAi ai) review) {
    // Known to be off: no "checking" line at all. Still loading (a cold start): it is awaited below.
    if (assistant case AsyncData(value: null)) return;
    final ai = ref.read(aiAssistantProvider.future);
    final id = ++run.value;
    running.value = true;
    fields.value = const [];
    usingAi.value = const {};
    unawaited(() async {
      List<AiField>? result;
      try {
        if (await ai case final ai?) result = await review(ai);
      } on Exception catch (e, stackTrace) {
        appLogger.warning("The assistant's review failed", e, stackTrace);
      }
      if (!context.mounted || id != run.value) return;
      final using = <String, bool>{};
      for (final field in result ?? const <AiField>[]) {
        switch (field.verdict) {
          case ReviewVerdict.filled || ReviewVerdict.corrected when field.untouched():
            field.apply(useAi: true);
            using[field.key] = true;
          case ReviewVerdict.conflict:
            using[field.key] = false;
          case _:
            break;
        }
      }
      fields.value = [
        for (final field in result ?? const <AiField>[])
          if (field.verdict != ReviewVerdict.kept) field,
      ];
      usingAi.value = using;
      running.value = false;
    }());
  }

  void pick(AiField field, {required bool useAi}) {
    field.apply(useAi: useAi);
    usingAi.value = {...usingAi.value, field.key: useAi};
  }

  return AiReview(running: running.value, fields: fields.value, usingAi: usingAi.value, start: start, pick: pick);
}
