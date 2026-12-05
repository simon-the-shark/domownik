import "package:domownik/features/medicine/utils/box_text.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("name and expiry to the end of the month", () {
    final scan = parseMedicineBox("APAP\n500 mg\n12 tabletek\nLOT 2B45\nEXP 03.2027");
    expect(scan.name, "Apap");
    expect(scan.expires, DateTime(2027, 3, 31));
  });

  test("year first and the date on the next line", () {
    final scan = parseMedicineBox("Ibuprom Max\nTermin ważności:\n2027/11");
    expect(scan.name, "Ibuprom Max");
    expect(scan.expires, DateTime(2027, 11, 30));
  });

  test("no expiry", () {
    expect(parseMedicineBox("Witamina C").expires, isNull);
  });
}
