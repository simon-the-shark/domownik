import "../models/ai_field.dart";
import "ai_review.dart";

/// One checked field of a form: the verdict on [rules] and [ai], both versions shown with [show], and how to put a
/// version back with [put]. [current] reads the field now (null when empty): it still holds the rules' value means
/// the person has not changed it.
AiField reviewField<T extends Object>({
  required String key,
  required String label,
  required T? rules,
  required T? ai,
  required String Function(T value) show,
  required void Function(T? value) put,
  required T? Function() current,
  bool Function(T rules, T ai)? same,
  bool Function(T rules, T ai)? close,
}) {
  bool equal(T? a, T? b) => a == null || b == null ? a == b : (same?.call(a, b) ?? a == b);
  return AiField(
    key: key,
    label: label,
    verdict: reviewVerdict(rules, ai, same: same, close: close),
    rules: rules == null ? null : show(rules),
    ai: ai == null ? null : show(ai),
    apply: ({required useAi}) => put(useAi ? ai : rules),
    untouched: () => equal(current(), rules),
  );
}

/// A text field's value, null when empty.
String? filledText(String? text) => text == null || text.trim().isEmpty ? null : text.trim();
