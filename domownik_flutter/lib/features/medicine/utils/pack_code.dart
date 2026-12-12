/// What the barcode on a medicine box says: the package's GTIN (14 digits) and, from the square 2D code (GS1
/// DataMatrix, on every prescription medicine since 2019), its expiry date and batch.
typedef PackCode = ({String gtin, DateTime? expires, String? batch});

const _groupSeparator = "\u001d";

/// GS1 application identifiers of a fixed length (value digits), by their first two digits.
const _fixedLength = {"00": 18, "01": 14, "02": 14, "11": 6, "12": 6, "13": 6, "15": 6, "16": 6, "17": 6, "20": 2};

/// Reads a scanned code: a plain EAN-13 / EAN-8 / GTIN-14, or GS1 element strings, raw (with group separators) or in
/// the printed form "(01)05909990022994(17)271231(10)AB12". Null when there is no valid GTIN in it.
PackCode? parsePackCode(String raw) {
  var text = raw.trim();
  // Symbology identifier some readers put first: "]d2" (DataMatrix), "]C1" (GS1-128), "]Q3" (QR).
  if (RegExp(r"^\][A-Za-z]\d").hasMatch(text)) text = text.substring(3);
  if (text.startsWith(_groupSeparator)) text = text.substring(1);

  if (RegExp(r"^(\d{8}|\d{12,14})$").hasMatch(text)) {
    final gtin = text.padLeft(14, "0");
    return validGtin(gtin) ? (gtin: gtin, expires: null, batch: null) : null;
  }
  final fields = text.startsWith("(") ? _printed(text) : _elements(text);
  final gtin = fields["01"];
  if (gtin == null || !validGtin(gtin)) return null;
  return (gtin: gtin, expires: _expiry(fields["17"]), batch: fields["10"]);
}

/// Whether [gtin] (14 digits) has the right GS1 check digit.
bool validGtin(String gtin) {
  if (!RegExp(r"^\d{14}$").hasMatch(gtin)) return false;
  var sum = 0;
  for (var i = 0; i < 13; i++) {
    final digit = gtin.codeUnitAt(i) - 0x30;
    sum += i.isEven ? digit * 3 : digit;
  }
  return (10 - sum % 10) % 10 == gtin.codeUnitAt(13) - 0x30;
}

Map<String, String> _printed(String text) => {
  for (final match in RegExp(r"\((\d{2,4})\)([^(]*)").allMatches(text)) match.group(1)!: match.group(2)!.trim(),
};

Map<String, String> _elements(String text) {
  final fields = <String, String>{};
  var at = 0;
  while (at + 2 <= text.length) {
    final head = text.substring(at, at + 2);
    final String ai;
    if (_fixedLength[head] case final length?) {
      ai = head;
      final end = at + 2 + length;
      if (end > text.length) break;
      fields[ai] = text.substring(at + 2, end);
      at = end;
      if (at < text.length && text[at] == _groupSeparator) at++;
      continue;
    }
    // Variable length up to a group separator: batch (10), serial (21), company internal (9x) have two-digit
    // identifiers; national reimbursement numbers (71x) and the like three.
    final twoDigits = head == "10" || head == "21" || head == "22" || head.startsWith("9");
    final threeDigits = head == "24" || head == "25" || head == "71";
    if (!twoDigits && !threeDigits) break;
    ai = text.substring(at, (at + (twoDigits ? 2 : 3)).clamp(0, text.length));
    final start = at + ai.length;
    final separator = text.indexOf(_groupSeparator, start);
    final end = separator == -1 ? text.length : separator;
    fields[ai] = text.substring(start, end);
    at = separator == -1 ? text.length : separator + 1;
  }
  return fields;
}

/// "YYMMDD"; a day of 00 means the end of the month.
DateTime? _expiry(String? value) {
  if (value == null || !RegExp(r"^\d{6}$").hasMatch(value)) return null;
  final year = 2000 + int.parse(value.substring(0, 2));
  final month = int.parse(value.substring(2, 4));
  final day = int.parse(value.substring(4, 6));
  if (month < 1 || month > DateTime.monthsPerYear) return null;
  final last = DateTime(year, month + 1, 0).day;
  if (day > last) return null;
  return DateTime(year, month, day == 0 ? last : day);
}
