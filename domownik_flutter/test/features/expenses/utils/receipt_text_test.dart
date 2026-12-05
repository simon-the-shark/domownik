import "package:domownik/features/expenses/utils/receipt_text.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("a Biedronka receipt: chain name, total from the next line, Polish date", () {
    const text = """
JERONIMO MARTINS POLSKA S.A.
Biedronka 3412
ul. Długa 5, Wrocław
NIP 779-10-11-327
2026-12-05 18:42
PARAGON FISKALNY
Chleb 1 x 4,99 4,99C
Mleko 2 x 3,49 6,98C
SUMA PLN
86,47
Karta 86,47""";
    final scan = parseReceipt(text);
    expect(scan.store, "Biedronka");
    expect(scan.total, 8647);
    expect(scan.day, DateTime(2026, 12, 5));
  });

  test("an unknown shop: first named line, total on the same line, day first", () {
    final scan = parseReceipt("PIEKARNIA U ZOSI\nNIP 123\n05.12.2026\nDo zapłaty: 12,50 zł");
    expect(scan.store, "Piekarnia u zosi");
    expect(scan.total, 1250);
    expect(scan.day, DateTime(2026, 12, 5));
  });

  test("nothing readable", () {
    final scan = parseReceipt("12\n--\n31.02.2026");
    expect((scan.store, scan.total, scan.day), (null, null, null));
  });
}
