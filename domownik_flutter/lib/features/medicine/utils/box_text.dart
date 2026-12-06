import "../../../config/scan_config.dart";
import "../../../utils/scan_text.dart";

/// What could be read from a medicine box; each part is null when not found.
typedef BoxScan = ({String? name, DateTime? expires});

final _monthYear = RegExp(r"(\d{1,2})\s*[./-]\s*(20\d{2})");
final _yearMonth = RegExp(r"(20\d{2})\s*[./-]\s*(\d{1,2})(?![./-]?\d)");

/// Name and expiry ("EXP 03.2027": valid to the end of March 2027) from the text of a medicine box.
BoxScan parseMedicineBox(String text) {
  final lines = scanLines(text);
  return (name: firstNameLine(lines), expires: _expires(lines));
}

DateTime? _expires(List<String> lines) {
  for (final (index, line) in lines.indexed) {
    final lower = line.toLowerCase();
    if (!ScanConfig.expiryWords.any(lower.contains)) continue;
    for (final candidate in [line, if (index + 1 < lines.length) lines[index + 1]]) {
      final (year, month) = switch ((_monthYear.firstMatch(candidate), _yearMonth.firstMatch(candidate))) {
        (final match?, _) => (int.parse(match.group(2)!), int.parse(match.group(1)!)),
        (_, final match?) => (int.parse(match.group(1)!), int.parse(match.group(2)!)),
        _ => (0, 0),
      };
      if (month >= 1 && month <= DateTime.monthsPerYear) return DateTime(year, month + 1, 0);
    }
  }
  return null;
}
