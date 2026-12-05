import "package:domownik/features/shopping/utils/section_order.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("section order keeps unknown sections at the end", () {
    final order = decodeSectionOrder("dairy,bakery,nonsense");
    expect(order.take(2), [ShopSection.dairy, ShopSection.bakery]);
    expect(order.toSet(), ShopSection.values.toSet());
    expect(decodeSectionOrder(encodeSectionOrder(order)), order);
  });
}
