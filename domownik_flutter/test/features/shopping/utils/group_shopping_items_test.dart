import "package:domownik/features/shopping/utils/group_shopping_items.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

final _at = DateTime.utc(2026, 12, 5);

ShoppingItem _item(String name, ShopSection section, {double? quantity, String? unit, bool checked = false}) =>
    ShoppingItem(
      name: name,
      quantity: quantity,
      unit: unit,
      section: section,
      source: ShoppingSource.recipe,
      checkedAt: checked ? _at : null,
      createdAt: _at,
    );

void main() {
  test("merges the same product and sums quantities", () {
    final view = groupShoppingItems([
      _item("Cebula", ShopSection.vegetables, quantity: 2, unit: "szt."),
      _item("cebula ", ShopSection.vegetables, quantity: 1, unit: "szt."),
      _item("Cebula", ShopSection.vegetables, quantity: 200, unit: "g"),
    ], ShopSection.values);

    final groups = view.sections.single.$2;
    expect(groups.length, 2);
    expect(groups.first.quantity, 3);
    expect(groups.first.merged, isTrue);
    expect(view.toBuyCount, 2);
  });

  test("orders sections like the store and moves checked items to the end", () {
    final view = groupShoppingItems(
      [
        _item("Mleko", ShopSection.dairy),
        _item("Chleb", ShopSection.bakery),
        _item("Jabłka", ShopSection.vegetables, checked: true),
      ],
      [ShopSection.dairy, ShopSection.bakery, ShopSection.vegetables],
    );

    expect(view.sections.map((s) => s.$1), [ShopSection.dairy, ShopSection.bakery]);
    expect(view.checked.single.name, "Jabłka");
    expect(view.isEmpty, isFalse);
  });
}
