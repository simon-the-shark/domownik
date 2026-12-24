import "package:intl/intl.dart";

import "../i18n/strings.g.dart";

/// 2.5 → "2,5" (in Polish), 3.0 → "3", with an optional unit: "2,5 kg".
String formatQuantity(double? quantity, String? unit) {
  final parts = [
    if (quantity != null)
      NumberFormat.decimalPatternDigits(
        locale: LocaleSettings.currentLocale.languageCode,
        decimalDigits: _digits(quantity),
      ).format(quantity),
    if (unit != null && unit.isNotEmpty) unit,
  ];
  return parts.join(" ");
}

int _digits(double value) {
  if (value == value.roundToDouble()) return 0;
  if (value * 10 == (value * 10).roundToDouble()) return 1;
  return 2;
}

/// [quantity] for a text field that is parsed back on save: exact to four decimals and without thousands separators,
/// "1500" or "0,125" (in Polish).
String editableQuantity(double? quantity) =>
    quantity == null ? "" : NumberFormat("0.####", LocaleSettings.currentLocale.languageCode).format(quantity);
