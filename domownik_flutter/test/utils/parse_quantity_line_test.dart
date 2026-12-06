import "package:domownik/utils/parse_quantity_line.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("reads the quantity and unit before the name", () {
    final item = parseQuantityLine("2 l mleka")!;
    expect(item.name, "Mleka");
    expect(item.quantity, 2);
    expect(item.unit, "l");
    expect(item.section, ShopSection.dairy);
  });

  test("reads the quantity after the name, with a decimal comma", () {
    final item = parseQuantityLine("ziemniaki 2,5 kg")!;
    expect(item.name, "Ziemniaki");
    expect(item.quantity, 2.5);
    expect(item.unit, "kg");
    expect(item.section, ShopSection.vegetables);
  });

  test("a bare name has no quantity", () {
    final item = parseQuantityLine("  chleb  żytni ")!;
    expect(item.name, "Chleb żytni");
    expect(item.quantity, isNull);
    expect(item.section, ShopSection.bakery);
  });

  test("a count without a unit", () {
    final item = parseQuantityLine("3 cebule")!;
    expect((item.quantity, item.unit, item.name), (3, null, "Cebule"));
  });

  test("names with numbers inside stay whole", () {
    expect(parseQuantityLine("Mleko 3,2%")!.name, "Mleko 3,2%");
  });

  test("empty input is ignored", () => expect(parseQuantityLine("   "), isNull));
}
