import "package:domownik/features/shopping/utils/parse_quick_item.dart";
import "package:domownik/features/shopping/utils/section_order.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("reads the quantity and unit before the name", () {
    final item = parseQuickItem("2 l mleka")!;
    expect(item.name, "Mleka");
    expect(item.quantity, 2);
    expect(item.unit, "l");
    expect(item.section, ShopSection.dairy);
  });

  test("reads the quantity after the name, with a decimal comma", () {
    final item = parseQuickItem("ziemniaki 2,5 kg")!;
    expect(item.name, "Ziemniaki");
    expect(item.quantity, 2.5);
    expect(item.unit, "kg");
    expect(item.section, ShopSection.vegetables);
  });

  test("a bare name has no quantity", () {
    final item = parseQuickItem("  chleb  żytni ")!;
    expect(item.name, "Chleb żytni");
    expect(item.quantity, isNull);
    expect(item.section, ShopSection.bakery);
  });

  test("a count without a unit", () {
    final item = parseQuickItem("3 cebule")!;
    expect((item.quantity, item.unit, item.name), (3, null, "Cebule"));
  });

  test("names with numbers inside stay whole", () {
    expect(parseQuickItem("Mleko 3,2%")!.name, "Mleko 3,2%");
  });

  test("empty input is ignored", () => expect(parseQuickItem("   "), isNull));

  test("section order keeps unknown sections at the end", () {
    final order = decodeSectionOrder("dairy,bakery,nonsense");
    expect(order.take(2), [ShopSection.dairy, ShopSection.bakery]);
    expect(order.toSet(), ShopSection.values.toSet());
    expect(decodeSectionOrder(encodeSectionOrder(order)), order);
  });
}
