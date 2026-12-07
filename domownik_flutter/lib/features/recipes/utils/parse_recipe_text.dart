import "../../../utils/parse_quantity_line.dart";

typedef IngredientLine = ({String name, double? quantity, String? unit, String? section});

/// One ingredient per line ("300 g białej kiełbasy"). A line ending with ":" starts a group ("Sos:").
List<IngredientLine> parseIngredients(String text) {
  String? section;
  final result = <IngredientLine>[];
  for (final raw in text.split("\n")) {
    final line = raw.trim().replaceFirst(RegExp(r"^[-•*]\s*"), "");
    if (line.isEmpty) continue;
    if (line.endsWith(":")) {
      section = line.substring(0, line.length - 1).trim();
      continue;
    }
    if (parseQuantityLine(line) case final parsed?) {
      result.add((name: parsed.name, quantity: parsed.quantity, unit: parsed.unit, section: section));
    }
  }
  return result;
}

/// One step per non-empty line; "1." / "2)" numbering is dropped.
List<String> parseSteps(String text) => [
  for (final raw in text.split("\n"))
    if (raw.trim().replaceFirst(RegExp(r"^\d+[.)]\s*"), "") case final step when step.isNotEmpty) step,
];

/// The reverse of [parseIngredients], for editing.
String ingredientsToText(Iterable<IngredientLine> ingredients, String Function(double?, String?) quantity) {
  final lines = <String>[];
  String? section;
  for (final item in ingredients) {
    if (item.section != section && item.section != null) lines.add("${item.section}:");
    section = item.section;
    lines.add([quantity(item.quantity, item.unit), item.name].where((part) => part.isNotEmpty).join(" "));
  }
  return lines.join("\n");
}

/// Time mentioned in a step ("gotuj 20 minut", "piecz 1,5 h"), for the cooking timer.
Duration? findTimer(String step) {
  final match = RegExp(
    r"(\d+(?:[.,]\d+)?)\s*(min(?:utes?|ut[ay]?|\.)?|godzin[ayę]?|godz\.?|hours?|h)(?!\w)",
    caseSensitive: false,
    unicode: true,
  ).firstMatch(step);
  if (match == null) return null;
  final value = double.parse(match.group(1)!.replaceAll(",", "."));
  final perUnit = match.group(2)!.toLowerCase().startsWith("m") ? Duration.secondsPerMinute : Duration.secondsPerHour;
  return Duration(seconds: (value * perUnit).round());
}
