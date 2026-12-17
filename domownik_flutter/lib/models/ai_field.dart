import "../utils/ai_review.dart";

/// One form field the on-device assistant checked, with both versions as shown to the person and how to put either
/// into the form.
class AiField {
  const AiField({
    required this.key,
    required this.label,
    required this.verdict,
    required this.rules,
    required this.ai,
    required this.apply,
    required this.untouched,
  });

  /// Tells the fields of one form apart.
  final String key;

  /// The field's name in the form ("Kwota").
  final String label;
  final ReviewVerdict verdict;

  /// What the rules found and what the assistant answered, formatted for the person; null when it found nothing.
  final String? rules;
  final String? ai;

  /// Puts the assistant's version (`useAi`) or the rules' one into the form.
  final void Function({required bool useAi}) apply;

  /// The field still holds what the rules put there: the person has not changed it, so the assistant may.
  final bool Function() untouched;
}
