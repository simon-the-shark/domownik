/// Texts the server writes into the household's rows (the app is Polish-first; people edit them freely afterwards).
abstract class ApartmentTexts {
  static const rent = "Czynsz";
  static const due = "Opłata za mieszkanie";
  static const meeting = "Zebranie wspólnoty";
  static const opening = "Saldo otwarcia";
  static const interest = "Odsetki";
  static const payment = "Wpłata";
  static const other = "Inne";

  /// The last line of the notes. In a meeting it also tells the app that the event is only to read
  /// (`isTomojdomMeeting` in the calendar feature), so the two must stay the same.
  static const fromTomojdom = "Z ToMojDom";

  /// "Do zapłaty: 412,50 zł".
  static String toPay(String amount) => "Do zapłaty: $amount";

  /// "Konto: 12 3456 …".
  static String account(String number) => "Konto: $number";
}

/// 41250 → "412,50 zł".
String formatZloty(int grosze) {
  final sign = grosze < 0 ? "-" : "";
  final value = grosze.abs();
  final zloty = "${value ~/ 100}".replaceAllMapped(RegExp(r"\B(?=(\d{3})+$)"), (_) => " ");
  return "$sign$zloty,${(value % 100).toString().padLeft(2, "0")} zł";
}

/// 26 digits → "12 3456 7890 …", the way banks print them.
String formatBankAccount(String digits) {
  if (!RegExp(r"^\d{26}$").hasMatch(digits)) return digits;
  final groups = [digits.substring(0, 2), for (var i = 2; i < 26; i += 4) digits.substring(i, i + 4)];
  return groups.join(" ");
}
