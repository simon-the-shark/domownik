import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "household_provider.dart";

part "shopping_list_writer.g.dart";

/// Adding to the shared shopping list from any module (recipes, medicine, the list itself).
@Riverpod(keepAlive: true)
class ShoppingListWriter extends _$ShoppingListWriter {
  @override
  void build() {}

  Future<List<ShoppingItem>> add(
    List<({String name, double? quantity, String? unit, ShopSection section})> items, {
    required ShoppingSource source,
    String? sourceLabel,
  }) {
    final now = clock.now().toUtc();
    return writeInHousehold(ref, (session, transaction) async {
      final me = await myMemberId(ref, session, transaction: transaction);
      final rows = [
        for (final item in items)
          ShoppingItem(
            name: item.name,
            quantity: item.quantity,
            unit: item.unit,
            section: item.section,
            source: source,
            sourceLabel: sourceLabel,
            addedBy: me,
            createdAt: now,
          ),
      ];
      return ShoppingItem.db.insert(session, rows, transaction: transaction);
    });
  }

  /// Takes back what [add] added (the "Cofnij" in the snackbar).
  Future<void> remove(List<ShoppingItem> items) =>
      writeInHousehold(ref, (session, transaction) => ShoppingItem.db.delete(session, items, transaction: transaction));
}
