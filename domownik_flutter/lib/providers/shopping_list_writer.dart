import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../utils/add_shopping_items.dart";
import "household_provider.dart";

part "shopping_list_writer.g.dart";

/// Adding to the shared shopping list from any module (recipes, medicine, the list itself).
@Riverpod(keepAlive: true)
class ShoppingListWriter extends _$ShoppingListWriter {
  @override
  void build() {}

  Future<List<ShoppingItem>> add(List<NewShoppingItem> items, {required ShoppingSource source, String? sourceLabel}) =>
      writeInHousehold(
        ref,
        (session, transaction) async => addShoppingItems(
          session,
          transaction,
          items,
          source: source,
          sourceLabel: sourceLabel,
          addedBy: await myMemberId(ref, session, transaction: transaction),
        ),
      );

  /// Takes back what [add] added (the "Cofnij" in the snackbar).
  Future<void> remove(List<ShoppingItem> items) =>
      writeInHousehold(ref, (session, transaction) => ShoppingItem.db.delete(session, items, transaction: transaction));
}
