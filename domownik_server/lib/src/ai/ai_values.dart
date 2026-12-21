/// Building response schemas (Gemini's OpenAPI subset) and checking every value the model gives back.
library;

/// An object with all [properties] required: the model answers null for what it does not know.
Map<String, Object?> objectSchema(Map<String, Map<String, Object?>> properties) => {
  "type": "OBJECT",
  "properties": properties,
  "required": properties.keys.toList(),
};

Map<String, Object?> textSchema(String description, {bool nullable = true}) => {
  "type": "STRING",
  "nullable": nullable,
  "description": description,
};

Map<String, Object?> numberSchema(String description) => {
  "type": "NUMBER",
  "nullable": true,
  "description": description,
};

Map<String, Object?> integerSchema(String description, {bool nullable = true}) => {
  "type": "INTEGER",
  "nullable": nullable,
  "description": description,
};

/// One of [values] by name, or null.
Map<String, Object?> enumSchema(Iterable<Enum> values, String description, {bool nullable = true}) => {
  "type": "STRING",
  "enum": [for (final value in values) value.name],
  "nullable": nullable,
  "description": description,
};

T? aiEnum<T extends Enum>(List<T> values, Object? name) =>
    name is String ? values.where((value) => value.name == name.trim()).firstOrNull : null;

/// A trimmed text, or null when empty or longer than [maxLength].
String? aiText(Object? value, {int maxLength = 500}) {
  if (value is! String) return null;
  final text = value.trim();
  return text.isEmpty || text.length > maxLength || text.toLowerCase() == "null" ? null : text;
}

/// An amount in currency units as grosze (cents); null when it is not a sensible positive one.
int? aiGrosze(Object? value) {
  final number = switch (value) {
    final num number => number.toDouble(),
    final String text => double.tryParse(text.replaceAll(",", ".").replaceAll(RegExp(r"\s"), "")),
    _ => null,
  };
  if (number == null || number.isNaN || number <= 0 || number > 100000000) return null;
  final grosze = (number * 100).round();
  return grosze > 0 ? grosze : null;
}

/// An ISO 4217 code, uppercase.
String? aiCurrency(Object? value) => switch (value) {
  final String code when RegExp(r"^[A-Za-z]{3}$").hasMatch(code.trim()) => code.trim().toUpperCase(),
  _ => null,
};

/// A `YYYY-MM-DD` date as midnight UTC; null when there is no such day.
DateTime? aiDate(Object? value) {
  if (value is! String) return null;
  final match = RegExp(r"^(\d{4})-(\d{2})-(\d{2})$").firstMatch(value.trim());
  if (match == null) return null;
  final [year, month, day] = [for (var i = 1; i <= 3; i++) int.parse(match.group(i)!)];
  final date = DateTime.utc(year, month, day);
  if (date.year != year || date.month != month || date.day != day || year < 2000 || year > 2100) return null;
  return date;
}

/// A whole number from 1 to [max].
int? aiCount(Object? value, {required int max}) {
  final number = switch (value) {
    final num number when number.isFinite => number.toInt(),
    final String text => int.tryParse(text.trim()),
    _ => null,
  };
  return number != null && number > 0 && number <= max ? number : null;
}
