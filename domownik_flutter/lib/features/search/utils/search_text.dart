const _folded = {"ą": "a", "ć": "c", "ę": "e", "ł": "l", "ń": "n", "ó": "o", "ś": "s", "ź": "z", "ż": "z"};

/// Lower case without Polish diacritics, so "zolw" finds "Żółw".
String foldForSearch(String text) =>
    text.toLowerCase().split("").map((char) => _folded[char] ?? char).join().replaceAll(RegExp(r"\s+"), " ").trim();

/// Whether every word of the (folded) [query] occurs in [text].
bool matchesSearch(String query, String? text) {
  if (text == null) return false;
  final folded = foldForSearch(text);
  return query.split(" ").every(folded.contains);
}
