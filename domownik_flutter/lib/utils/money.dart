import "package:intl/intl.dart";

import "../config/currency_config.dart";
import "../i18n/strings.g.dart";

/// Grosze per złoty.
const groszePerZloty = 100;

/// 8647 → "86,47 zł" (amounts are kept in grosze); in a foreign [currency] (its cents) "86,47 EUR".
String formatMoney(int grosze, {String currency = CurrencyConfig.home}) {
  final number = NumberFormat.decimalPatternDigits(
    locale: LocaleSettings.currentLocale.languageCode,
    decimalDigits: 2,
  ).format(grosze / groszePerZloty);
  return currency == CurrencyConfig.home
      ? t.common.money(amount: number)
      : t.common.moneyIn(amount: number, currency: currency);
}

/// "86,47", "86.47", "1 234,5" or "12" → grosze; null when it is not an amount.
int? parseMoney(String text) {
  final cleaned = text.replaceAll(RegExp(r"[\s zł]", caseSensitive: false), "").replaceAll(",", ".");
  if (!RegExp(r"^\d+(\.\d{1,2})?$").hasMatch(cleaned)) return null;
  final parts = cleaned.split(".");
  final fraction = parts.length == 2 ? parts[1].padRight(2, "0") : "00";
  return int.parse(parts[0]) * groszePerZloty + int.parse(fraction);
}

/// 123456 → "1234,56": an amount to edit in a text field, without grouping or currency.
String formatMoneyInput(int grosze) {
  final format = NumberFormat.decimalPatternDigits(locale: LocaleSettings.currentLocale.languageCode, decimalDigits: 2)
    ..turnOffGrouping();
  return format.format(grosze / groszePerZloty);
}
