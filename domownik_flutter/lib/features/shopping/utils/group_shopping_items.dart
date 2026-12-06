import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../models/shopping_group.dart";

/// Merges rows of the same product, splits them into "to buy" by section (in the store's [order]) and "checked".
ShoppingListView groupShoppingItems(Iterable<ShoppingItem> items, List<ShopSection> order) {
  final groups = <String, List<ShoppingItem>>{};
  for (final item in items) {
    final checked = item.checkedAt != null;
    final key = "$checked|${item.name.trim().toLowerCase()}|${item.unit?.trim().toLowerCase() ?? ""}";
    (groups[key] ??= []).add(item);
  }
  final all = [
    for (final rows in groups.values)
      ShoppingGroup(
        name: rows.first.name.trim(),
        section: rows.first.section,
        items: rows.toIList(),
        unit: rows.first.unit,
        quantity: rows.any((row) => row.quantity != null)
            ? rows.fold<double>(0, (sum, row) => sum + (row.quantity ?? 0))
            : null,
      ),
  ];
  return ShoppingListView(
    sections: [
      for (final section in order)
        if (all.where((group) => !group.checked && group.section == section).toList() case final groups
            when groups.isNotEmpty)
          (section, groups.toIList()),
    ].toIList(),
    checked: all.where((group) => group.checked).toIList(),
  );
}
