import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../api/stores_repository.dart";

part "selected_store_provider.g.dart";

/// The store you're shopping in now; defaults to the first one. In memory only.
@riverpod
class SelectedStore extends _$SelectedStore {
  UuidValue? _id;

  @override
  Store? build() {
    final stores = ref.watch(storesRepositoryProvider).value ?? const IListConst<Store>([]);
    if (stores.isEmpty) return null;
    return stores.where((store) => store.id == _id).firstOrNull ?? stores.first;
  }

  void select(Store store) {
    _id = store.id;
    state = store;
  }
}
