/// 26 digits → "12 3456 7890 …", the way banks print them.
String groupBankAccount(String digits) {
  if (!RegExp(r"^\d{26}$").hasMatch(digits)) return digits;
  return [digits.substring(0, 2), for (var i = 2; i < 26; i += 4) digits.substring(i, i + 4)].join(" ");
}
