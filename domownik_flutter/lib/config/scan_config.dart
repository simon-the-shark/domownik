/// What the photo readers look for on a receipt or a medicine box.
abstract class ScanConfig {
  /// Longest side of a photo before its text is read, in pixels. Enough for receipts; full-size photos crashed iOS.
  static const maxPhotoSide = 2048.0;

  /// JPEG quality of the scaled-down photo (0-100).
  static const photoQuality = 85;

  /// Store chains recognised on a receipt (the legal name on top often differs: Biedronka is "Jeronimo Martins").
  static const stores = [
    "Biedronka",
    "Lidl",
    "Żabka",
    "Kaufland",
    "Auchan",
    "Carrefour",
    "Dino",
    "Netto",
    "Stokrotka",
    "Lewiatan",
    "Aldi",
    "Rossmann",
    "Hebe",
    "Pepco",
    "Action",
    "Leroy Merlin",
    "Castorama",
    "IKEA",
    "Orlen",
    "Circle K",
    "Shell",
    "Apteka",
  ];

  /// Words in front of the total on a Polish receipt.
  static const totalWords = ["suma pln", "suma", "do zapłaty", "razem", "total"];

  /// Words in front of the expiry date on a medicine box.
  static const expiryWords = ["exp", "ważny do", "termin ważności", "data ważności", "use by"];

  /// Lines that are never a store or a medicine name.
  static const skipLines = ["paragon", "fiskalny", "nip", "lot", "exp", "ważn"];

  /// A name needs at least this many letters.
  static const minNameLetters = 3;
}
