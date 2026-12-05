import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../models/shopping_group.dart";

final _createdAt = DateTime.utc(2026);

ShoppingGroup _group(String name, ShopSection section, double quantity, String unit) => ShoppingGroup(
  name: name,
  section: section,
  quantity: quantity,
  unit: unit,
  items: [
    ShoppingItem(
      name: name,
      quantity: quantity,
      unit: unit,
      section: section,
      source: ShoppingSource.manual,
      createdAt: _createdAt,
    ),
  ].toIList(),
);

/// Fake list rendered under the skeleton while the real one loads.
final shoppingScreenFixture = ShoppingListView(
  sections: [
    (
      ShopSection.vegetables,
      [
        _group("Pomidory malinowe", ShopSection.vegetables, 1, "kg"),
        _group("Pietruszka", ShopSection.vegetables, 1, "pęczek"),
      ].toIList(),
    ),
    (ShopSection.dairy, [_group("Mleko 3,2%", ShopSection.dairy, 2, "l")].toIList()),
  ].toIList(),
);
