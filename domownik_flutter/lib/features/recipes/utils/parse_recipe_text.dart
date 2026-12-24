import "../../../utils/format_quantity.dart";
import "../../../utils/parse_quantity_line.dart";

typedef IngredientLine = ({String name, double? quantity, String? unit, String? section});

/// One ingredient per line ("300 g białej kiełbasy"). A line ending with ":" starts a group ("Sos:").
List<IngredientLine> parseIngredients(String text) {
  String? section;
  final result = <IngredientLine>[];
  for (final raw in text.split("\n")) {
    final line = raw.trim().replaceFirst(RegExp(r"^[-–—•*▢]\s*"), "");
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
    if (raw.trim().replaceFirst(RegExp(r"^\d+[.)](?!\d)\s*"), "") case final step when step.isNotEmpty) step,
];

/// The reverse of [parseIngredients], for editing.
String ingredientsToText(Iterable<IngredientLine> ingredients) {
  final lines = <String>[];
  String? section;
  for (final item in ingredients) {
    if (item.section != section && item.section != null) lines.add("${item.section}:");
    section = item.section;
    lines.add([editableQuantity(item.quantity), item.unit ?? "", item.name].where((part) => part.isNotEmpty).join(" "));
  }
  return lines.join("\n");
}

String _amount(String name) => "(?<$name>\\d+(?:[.,]\\d+)?)";
const _minutes = r"min(?:utes?|ut[ay]?|\.)?(?!\w)";
final _time = RegExp(
  "(?:(?:${_amount("hours")}|(?<!\\p{L})(?<part>pół|półtorej))\\s*(?:godzin[ayę]?|godz\\.?|hours?|h)(?!\\w)"
  "|(?<!\\p{L}|co\\s)(?<hour>godzinę))(?:\\s*(?:i\\s+|and\\s+)?${_amount("rest")}\\s*$_minutes)?"
  "|${_amount("minutes")}\\s*$_minutes|(?<!\\p{L}|co\\s)(?<quarter>kwadrans)",
  caseSensitive: false,
  unicode: true,
);

/// The first time mentioned in a step ("gotuj 20 minut", "piecz 1 godzinę 30 minut", "odstaw na pół godziny"),
/// for the cooking timer.
Duration? findTimer(String step) {
  final match = _time.firstMatch(step);
  if (match == null) return null;
  double number(String group) => double.tryParse((match.namedGroup(group) ?? "").replaceAll(",", ".")) ?? 0;
  final hours = switch (match.namedGroup("part")?.toLowerCase()) {
    "pół" => 0.5,
    "półtorej" => 1.5,
    _ => match.namedGroup("hour") == null ? number("hours") : 1.0,
  };
  final minutes = number("rest") + number("minutes") + (match.namedGroup("quarter") == null ? 0 : 15);
  final time = Duration(seconds: (hours * Duration.secondsPerHour + minutes * Duration.secondsPerMinute).round());
  return time == Duration.zero ? null : time;
}
