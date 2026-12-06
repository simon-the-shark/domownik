import "../models/photo_kind.dart";
import "fold_text.dart";

const _signs = {
  PhotoKind.receipt: [
    "paragon fiskalny",
    "suma pln",
    "nip",
    "sprzedaz opodatkowana",
    "ptu",
    "gotowka",
    "karta platnicza",
  ],
  PhotoKind.medicine: [
    "tabletk",
    "kapsulk",
    "substancja czynna",
    "ulotka",
    "mg",
    "dawkowanie",
    "lek ",
    "syrop",
    "masc",
  ],
  PhotoKind.document: [
    "polisa",
    "ubezpieczen",
    "okres ubezpieczenia",
    "wazn",
    "przeglad",
    "dowod osobisty",
    "paszport",
    "prawo jazdy",
    "gwarancj",
    "umowa",
    "faktura",
    "termin platnosci",
  ],
  PhotoKind.recipe: ["skladniki", "przygotowanie", "sposob przygotowania", "wykonanie", "porcj", "lyzk", "szczypt"],
};

/// The kind with the most signs in [text], or null when there are none.
PhotoKind? classifyPhotoText(String text) {
  final folded = foldText(text);
  PhotoKind? best;
  var bestScore = 0;
  for (final MapEntry(key: kind, value: signs) in _signs.entries) {
    final score = signs.where(folded.contains).length;
    if (score > bestScore) (best, bestScore) = (kind, score);
  }
  return best;
}
