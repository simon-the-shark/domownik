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

  test("fractions, mixed numbers, thousands and long unit names", () {
    const expected = {
      "1/2 szklanki mąki": (0.5, "szklanki", "Mąki"),
      "½ łyżeczki soli": (0.5, "łyżeczki", "Soli"),
      "1 1/2 szklanki mleka": (1.5, "szklanki", "Mleka"),
      "1½ szklanki mąki": (1.5, "szklanki", "Mąki"),
      "1 500 g mąki": (1500.0, "g", "Mąki"),
      "1\u00a0500 g mąki": (1500.0, "g", "Mąki"),
      "250 gramów mąki": (250.0, "g", "Mąki"),
      "0,5 litra mleka": (0.5, "l", "Mleka"),
      "pół kilo mąki": (0.5, "kg", "Mąki"),
      "2 plastry szynki": (2.0, "plastry", "Szynki"),
      "2x mleko": (2.0, null, "Mleko"),
      "2 x mleko": (2.0, null, "Mleko"),
      "mleko x2": (2.0, null, "Mleko"),
      "2 100% sok": (2.0, null, "100% sok"),
      "2 plastry": (2.0, null, "Plastry"),
    };
    for (final MapEntry(key: line, value: (quantity, unit, name)) in expected.entries) {
      final item = parseQuantityLine(line)!;
      expect((item.quantity, item.unit, item.name), (quantity, unit, name), reason: line);
    }
  });

  test("lines without one quantity stay whole", () {
    for (final line in [
      "2-3 ząbki czosnku",
      "2–3 ząbki czosnku",
      "Mąka typ 500",
      "Mąka 450",
      "Coca cola 0",
      "2 kg",
      "2 x 200 g masła",
    ]) {
      final item = parseQuantityLine(line)!;
      expect((item.quantity, item.unit, item.name), (null, null, line));
    }
  });

  test("a quantity on its own", () {
    expect(["1500", "1 500", "1,5", "1.5", "1/2", "1 1/2", "½", "", "dwa", "1/0"].map(parseQuantity), [
      1500,
      1500,
      1.5,
      1.5,
      0.5,
      1.5,
      0.5,
      null,
      null,
      null,
    ]);
  });
}
