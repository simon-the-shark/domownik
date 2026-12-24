import "dart:convert";
import "dart:io";
import "dart:typed_data";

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
    for (final address in [
      "::1",
      "fd00::1",
      "::ffff:10.0.0.1",
      "::",
      "2002:0a00:0001::1",
      "64:ff9b::a9fe:a9fe",
      "64:ff9b:1::a00:1",
    ]) {
      test("refuses $address", () => expect(isPublicAddress(InternetAddress(address)), isFalse));
    }
    test("allows public addresses", () {
      expect(isPublicAddress(InternetAddress("193.0.96.129")), isTrue);
      expect(isPublicAddress(InternetAddress("2001:4860:4860::8888")), isTrue);
      expect(isPublicAddress(InternetAddress("64:ff9b::c100:6081")), isTrue);
    });
  });

  test("decodeBody reads the charset from the header, then from the page, else UTF-8", () {
    final latin2 = Uint8List.fromList([0xbf, 0xf3, 0xb3, 0x74, 0x79]);
    expect(decodeBody(latin2, "ISO-8859-2"), "żółty");
    final page = [
      ...ascii.encode('<meta http-equiv="Content-Type" content="text/html; charset=iso-8859-2">'),
      ...latin2,
    ];
    expect(decodeBody(Uint8List.fromList(page), null), endsWith("żółty"));
    expect(decodeBody(utf8.encode("żółty"), null), "żółty");
  });

  test("a picture is told by its bytes, not by its name", () {
    expect(isPicture([0xff, 0xd8, 0xff, 0xe0]), isTrue);
    expect(isPicture([0x89, 0x50, 0x4e, 0x47, 0x0d]), isTrue);
    expect(isPicture([...ascii.encode("RIFF"), 1, 2, 3, 4, ...ascii.encode("WEBPVP8 ")]), isTrue);
    expect(isPicture(ascii.encode("RIFF1234WAVE")), isFalse);
    expect(isPicture(ascii.encode("<html>")), isFalse);
    expect(isPicture(const []), isFalse);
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
