/// Payload of a Polish domestic transfer QR (ZBP, the form bank apps scan).
///
/// ```text
/// ||
/// |PLN|12,50|Ola|12345678901234567890123456||Rozliczenie listopada|||
/// ```
///
/// Null when the account is not 26 digits, the amount is not positive, or the name is empty.
String? transferQrPayload({required String account, required int grosze, required String name, required String title}) {
  final digits = account.replaceAll(RegExp(r"\s"), "");
  if (!RegExp(r"^\d{26}$").hasMatch(digits) || grosze <= 0) return null;
  final recipient = name.replaceAll("|", " ").trim();
  final what = title.replaceAll("|", " ").trim();
  if (recipient.isEmpty || what.isEmpty) return null;
  final zloty = grosze ~/ 100;
  final cents = (grosze % 100).toString().padLeft(2, "0");
  return "||\n|PLN|$zloty,$cents|$recipient|$digits||$what|||";
}
