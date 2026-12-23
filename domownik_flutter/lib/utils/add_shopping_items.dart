import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:serverpod_database/serverpod_database.dart";

typedef NewShoppingItem = ({String name, double? quantity, String? unit, ShopSection section});

/// Puts [items] on the shared shopping list.
Future<List<ShoppingItem>> addShoppingItems(
  DatabaseSession session,
  Transaction transaction,
  List<NewShoppingItem> items, {
  required ShoppingSource source,
  required UuidValue? addedBy,
  String? sourceLabel,
}) {
  final now = clock.now().toUtc();
  return ShoppingItem.db.insert(session, [
    for (final item in items)
      ShoppingItem(
        name: item.name,
        quantity: item.quantity,
        unit: item.unit,
        section: item.section,
        source: source,
        sourceLabel: sourceLabel,
        addedBy: addedBy,
        createdAt: now,
      ),
  ], transaction: transaction);
}
