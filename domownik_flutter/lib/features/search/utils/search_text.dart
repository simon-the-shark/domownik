import "../../../utils/fold_text.dart";

/// Lower case without Polish diacritics, so "zolw" finds "Żółw".
String foldForSearch(String text) => foldText(text).replaceAll(RegExp(r"\s+"), " ");

/// Whether every word of the (folded) [query] occurs in [text].
bool matchesSearch(String query, String? text) {
  if (text == null) return false;
  final folded = foldForSearch(text);
  return query.split(" ").every(folded.contains);
}
