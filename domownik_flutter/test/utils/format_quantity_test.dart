import "package:domownik/i18n/strings.g.dart";
import "package:domownik/utils/format_quantity.dart";
import "package:domownik/utils/parse_quantity_line.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  tearDown(() => LocaleSettings.setLocale(AppLocale.pl));

  test("what a text field shows is read back as the same number, in every language", () async {
    for (final locale in AppLocale.values) {
      await LocaleSettings.setLocale(locale);
      for (final quantity in [1500.0, 12000.0, 1234.5, 0.125, 2.5, 3.0]) {
        expect(parseQuantity(editableQuantity(quantity)), quantity, reason: "${locale.name} $quantity");
        expect(parseQuantityLine("${editableQuantity(quantity)} g mąka")!.quantity, quantity);
      }
    }
    expect(editableQuantity(null), "");
  });
}
