import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../utils/product_key.dart";
import "sync_session_provider.dart";

part "shopping_list_keys_provider.g.dart";

/// [productKey]s of everything still to buy, so other modules (recipes, medicine) can show "already on the list".
@riverpod
Stream<ISet<String>> shoppingListKeys(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* ShoppingItem.db
      .watch(session, where: (t) => t.checkedAt.equals(null))
      .map((items) => items.map((item) => productKey(item.name)).toISet());
}
