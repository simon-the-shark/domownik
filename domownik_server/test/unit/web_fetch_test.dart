import "dart:io";

import "package:domownik_server/src/web/exchange_rate_endpoint.dart";
import "package:domownik_server/src/web/web_fetch.dart";
import "package:test/test.dart";

void main() {
  group("isPublicAddress", () {
    for (final address in [
      "127.0.0.1",
      "10.1.2.3",
      "172.20.0.1",
      "192.168.1.1",
      "169.254.169.254",
      "100.64.0.1",
      "224.0.0.1",
      "255.255.255.255",
      "198.18.0.1",
      "192.0.0.8",
    ]) {
      test("refuses $address", () => expect(isPublicAddress(InternetAddress(address)), isFalse));
    }
    for (final address in ["::1", "fd00::1", "::ffff:10.0.0.1", "::"]) {
      test("refuses $address", () => expect(isPublicAddress(InternetAddress(address)), isFalse));
    }
    test("allows public addresses", () {
      expect(isPublicAddress(InternetAddress("193.0.96.129")), isTrue);
      expect(isPublicAddress(InternetAddress("2001:4860:4860::8888")), isTrue);
    });
  });

  test("parseNbpRates takes the last table of the range", () {
    const body =
        '{"table":"A","currency":"euro","code":"EUR","rates":['
        '{"no":"230/A/NBP/2026","effectiveDate":"2026-11-27","mid":4.2311},'
        '{"no":"231/A/NBP/2026","effectiveDate":"2026-11-28","mid":4.2402}]}';
    final rate = parseNbpRates("EUR", body)!;
    expect(rate.rate, 4.2402);
    expect(rate.effectiveOn, DateTime.utc(2026, 11, 28));
    expect(parseNbpRates("EUR", "Brak danych"), isNull);
  });
}
