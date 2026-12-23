/// Payload of a Polish domestic transfer QR (recommendation of the Polish Bank Association, the form bank apps scan):
/// `NIP|PL|account|amount in grosze|recipient|title|||`, without the tax number for a private person.
///
/// ```text
/// |PL|12345678901234567890123456|001250|Ola|Rozliczenie listopada|||
/// ```
///
/// Null when the account is not 26 digits, the amount is not positive, or the name or title is empty. An amount over
/// what fits in the code goes as zeros: the bank app then asks for it.
String? transferQrPayload({required String account, required int grosze, required String name, required String title}) {
  final digits = account.replaceAll(RegExp(r"\s"), "").replaceFirst(RegExp("^PL", caseSensitive: false), "");
  if (!RegExp(r"^\d{26}$").hasMatch(digits) || grosze <= 0) return null;
  final recipient = _field(name, _maxName);
  final what = _field(title, _maxTitle);
  if (recipient.isEmpty || what.isEmpty) return null;
  final amount = "$grosze".padLeft(_amountDigits, "0");
  return "|PL|$digits|${amount.length > _amountDigits ? "0" * _amountDigits : amount}|$recipient|$what|||";
}

const _amountDigits = 6;
const _maxName = 20;
const _maxTitle = 32;

String _field(String text, int maxLength) {
  final clean = text.replaceAll(RegExp(r"[|\s]+"), " ").trim();
  return clean.length <= maxLength ? clean : clean.substring(0, maxLength).trimRight();
}
