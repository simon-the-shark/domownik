import "package:riverpod_annotation/riverpod_annotation.dart";

import "../api/shopping_repository.dart";
import "../models/shopping_group.dart";
import "../utils/group_shopping_items.dart";
import "../utils/section_order.dart";
import "selected_store_provider.dart";

part "shopping_list_provider.g.dart";

/// The list as the screen shows it: merged, in the selected store's section order.
@riverpod
AsyncValue<ShoppingListView> shoppingList(Ref ref) {
  final order = decodeSectionOrder(ref.watch(selectedStoreProvider)?.sectionOrder);
  return ref.watch(shoppingRepositoryProvider).whenData((items) => groupShoppingItems(items, order));
}
