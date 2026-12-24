import "package:domownik/i18n/strings.g.dart";
import "package:domownik/utils/money.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  tearDown(() => LocaleSettings.setLocale(AppLocale.pl));

  test("the sign comes first in every language, also before the currency", () async {
    expect((signedMoney(4925696), signedMoney(-4925696)), ("+49\u00a0256,96 zł", "−49\u00a0256,96 zł"));
    expect(signedMoney(0), formatMoney(0));
    await LocaleSettings.setLocale(AppLocale.en);
    expect((signedMoney(4925696), signedMoney(-4925696)), ("+PLN 49,256.96", "−PLN 49,256.96"));
    expect(formatMoney(-100, currency: "EUR"), "−EUR 1.00");
  });
}
