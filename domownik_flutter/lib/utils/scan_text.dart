import "../config/scan_config.dart";

/// Non-empty, trimmed lines of a photo's text.
List<String> scanLines(String text) =>
    text.split("\n").map((line) => line.trim()).where((line) => line.isNotEmpty).toList();

/// The first line that looks like a name (enough letters, not a fiscal header or a batch line);
/// all capitals become a capitalised word: "APAP" → "Apap".
String? firstNameLine(List<String> lines) {
  for (final line in lines) {
    final lower = line.toLowerCase();
    if (ScanConfig.skipLines.any(lower.contains)) continue;
    if (_letter.allMatches(line).length < ScanConfig.minNameLetters) continue;
    return line == line.toUpperCase() ? "${line[0]}${line.substring(1).toLowerCase()}" : line;
  }
  return null;
}

final _letter = RegExp(r"\p{L}", unicode: true);
