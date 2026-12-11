import "dart:convert";
import "dart:math";

import "../config/ai_config.dart";
import "fold_text.dart";

/// How the on-device assistant's answer for one field relates to what the rules (regular expressions, keywords)
/// found in the photo's text.
enum ReviewVerdict {
  /// Both say the same.
  confirmed,

  /// The rules found nothing; the assistant did.
  filled,

  /// The same thing written better (spelling, letter case, spacing).
  corrected,

  /// Two different answers: the person picks one.
  conflict,

  /// The assistant had nothing to add; the rules' result stays.
  kept,
}

/// The verdict for one field. [same] tells equal values apart (defaults to `==`); [close] marks a different value
/// that is still a correction of the same thing (by default nothing is).
ReviewVerdict reviewVerdict<T extends Object>(
  T? rules,
  T? ai, {
  bool Function(T rules, T ai)? same,
  bool Function(T rules, T ai)? close,
}) {
  if (ai == null) return ReviewVerdict.kept;
  if (rules == null) return ReviewVerdict.filled;
  if (same?.call(rules, ai) ?? rules == ai) return ReviewVerdict.confirmed;
  if (close?.call(rules, ai) ?? false) return ReviewVerdict.corrected;
  return ReviewVerdict.conflict;
}

/// Texts equal once letter case, Polish letters and spacing are ignored.
bool sameText(String a, String b) => foldText(a) == foldText(b);

/// Texts that are the same words with a few letters read differently ("Biedronk" and "Biedronka").
bool closeText(String a, String b) {
  final (x, y) = (foldText(a), foldText(b));
  final longest = max(x.length, y.length);
  if (longest == 0) return true;
  return 1 - _distance(x, y) / longest >= AiConfig.closeTextSimilarity;
}

/// Calendar days equal (time of day ignored).
bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Levenshtein distance.
int _distance(String a, String b) {
  var previous = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final current = [i, ...List<int>.filled(b.length, 0)];
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      current[j] = min(min(current[j - 1] + 1, previous[j] + 1), previous[j - 1] + cost);
    }
    previous = current;
  }
  return previous[b.length];
}

/// A date the assistant wrote ("2026-12-31"), or null when it is not a real date or it is far from [now] (a date
/// read from a receipt or a document is within a few decades).
DateTime? parseAiDate(Object? value, {required DateTime now}) {
  if (value is! String) return null;
  final match = RegExp(r"^(\d{4})-(\d{1,2})-(\d{1,2})").firstMatch(value.trim());
  if (match == null) return null;
  final (year, month, day) = (int.parse(match[1]!), int.parse(match[2]!), int.parse(match[3]!));
  final date = DateTime(year, month, day);
  if (date.month != month || date.day != day || (year - now.year).abs() > _yearsAround) return null;
  return date;
}

const _yearsAround = 30;

/// A non-empty, trimmed text the assistant wrote, or null.
String? aiText(Object? value) => switch (value) {
  final String text when text.trim().isNotEmpty => text.trim(),
  _ => null,
};

/// A whole number the assistant wrote (as a number or digits), or null when it is not a positive one.
int? aiPositiveInt(Object? value) {
  final number = switch (value) {
    final num n => n.toInt(),
    final String text => int.tryParse(text.trim()),
    _ => null,
  };
  return number != null && number > 0 ? number : null;
}

/// The question sent with a photo: the text the phone read from it and the rules' result as JSON (null where the rules
/// found nothing), for the assistant to check against the photo.
String reviewPrompt({required String text, required Map<String, Object?> rules}) =>
    "Text read from the photo (may contain OCR mistakes):\n$text\n\n"
    "What the rules found (null = nothing found):\n${jsonEncode(rules)}";

/// A JSON schema of an object whose [properties] are all required: the model answers "" (or 0) for what it does not
/// know rather than leaving a field out.
Map<String, Object?> objectSchema(Map<String, Map<String, Object?>> properties) => {
  "type": "object",
  "properties": properties,
  "required": properties.keys.toList(),
};

/// Schema of a text field.
const stringSchema = <String, Object?>{"type": "string"};

/// Schema of a whole number field.
const integerSchema = <String, Object?>{"type": "integer"};

/// Schema of a text field holding one of [values] ("" when none fits).
Map<String, Object?> enumSchema(Iterable<String> values) => {
  "type": "string",
  "enum": ["", ...values],
};
