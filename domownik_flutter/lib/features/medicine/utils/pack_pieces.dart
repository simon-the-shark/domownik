/// How many separate pieces (cartridges, pens, vials, sachets) a package holds, read from its contents as the register
/// of medicinal products writes them: "5 × 3 ml" → 5, "20 sasz." → 20. Null when there is nothing to count one by one:
/// a single bottle, or tablets and capsules, also in blisters ("2 × 10 tabl.").
int? packPieces(String? contents) {
  if (contents == null) return null;
  var pieces = 0;
  for (final part in contents.split(_unitSeparator)) {
    final match = _portions.firstMatch(part) ?? _named.firstMatch(part);
    pieces += int.tryParse(match?.group(1) ?? "") ?? 0;
  }
  return pieces > 1 ? pieces : null;
}

/// Units of one package are joined with ", "; a decimal comma ("1,5 ml") has no space after it.
final _unitSeparator = RegExp(r",\s+");

/// Several containers with a measured amount in each: "5 × 3 ml", "10 x 1,5 g", "2 × 60 dawek".
final _portions = RegExp(
  r"^\s*(\d+)\s*[×x*]\s*\d+(?:[.,]\d+)?\s*(?:ml|l|g|mg|µg|mcg|j\.m\.|j\.|daw\S*)(?![a-ząćęłńóśźż])",
  caseSensitive: false,
);

/// Containers named outright: "20 sasz.", "5 × wkład", "3 peny".
final _named = RegExp(
  r"^\s*(\d+)\s*(?:[×x*]\s*)?(?:wkład|wstrzykiwacz|pen(?:y|ów)?(?![a-ząćęłńóśźż])|fiol|amp|sasz|strzyk)",
  caseSensitive: false,
);
