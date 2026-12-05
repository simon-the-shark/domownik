import "../../../config/scan_config.dart";
import "../../../utils/money.dart";
import "../../../utils/scan_text.dart";

/// What could be read from a receipt photo; each part is null when not found.
typedef ReceiptScan = ({String? store, int? total, DateTime? day});

final _amount = RegExp(r"(\d{1,6})[.,](\d{2})(?!\d)");
final _isoDate = RegExp(r"(20\d{2})[-./](\d{2})[-./](\d{2})");
final _plDate = RegExp(r"(\d{2})[-./](\d{2})[-./](20\d{2})");

/// Store, total and date from the text of a Polish receipt.
ReceiptScan parseReceipt(String text) {
  final lines = scanLines(text);
  return (store: _store(text, lines), total: _total(lines), day: _day(text));
}

String? _store(String text, List<String> lines) {
  final lower = text.toLowerCase();
  for (final store in ScanConfig.stores) {
    if (lower.contains(store.toLowerCase())) return store;
  }
  return firstNameLine(lines);
}

int? _total(List<String> lines) {
  for (final word in ScanConfig.totalWords) {
    for (final (index, line) in lines.indexed) {
      if (!line.toLowerCase().startsWith(word)) continue;
      // OCR often puts the amount column on the next line.
      for (final candidate in [line, if (index + 1 < lines.length) lines[index + 1]]) {
        final match = _amount.allMatches(candidate).lastOrNull;
        if (match != null) return parseMoney("${match.group(1)},${match.group(2)}");
      }
    }
  }
  return null;
}

DateTime? _day(String text) {
  if (_isoDate.firstMatch(text) case final match?) {
    return _validDay(int.parse(match.group(1)!), int.parse(match.group(2)!), int.parse(match.group(3)!));
  }
  if (_plDate.firstMatch(text) case final match?) {
    return _validDay(int.parse(match.group(3)!), int.parse(match.group(2)!), int.parse(match.group(1)!));
  }
  return null;
}

DateTime? _validDay(int year, int month, int day) {
  final date = DateTime(year, month, day);
  return date.month == month && date.day == day ? date : null;
}
