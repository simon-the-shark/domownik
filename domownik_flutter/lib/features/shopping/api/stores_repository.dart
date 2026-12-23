import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/store_changes.dart";
import "../utils/section_order.dart";

part "stores_repository.g.dart";

/// Store profiles: the order of sections on your route through the store.
@riverpod
class StoresRepository extends _$StoresRepository {
  @override
  Stream<IList<Store>> build() async* {
    final session = await ref.watch(syncSessionProvider.future);
    yield* Store.db.watch(session, orderBy: (t) => t.name).map((rows) => rows.toIList());
  }

  Future<Store> create(String name) => writeInHousehold(
    ref,
    (session, transaction) => Store.db.insertRow(
      session,
      Store(name: name.trim(), sectionOrder: encodeSectionOrder(ShopSection.values), createdAt: clock.now().toUtc()),
      transaction: transaction,
    ),
  );

  Future<void> saveOrder(Store store, List<ShopSection> order) => writeInHousehold(
    ref,
    (session, transaction) => store
        .copyWith(sectionOrder: encodeSectionOrder(order))
        .storeChanges(session, since: store, transaction: transaction),
  );

  /// Deletes the store; returns it as it was stored, for [restore].
  Future<Store> delete(Store store) => writeInHousehold(ref, (session, transaction) async {
    final stored = await Store.db.findById(session, store.id!, transaction: transaction) ?? store;
    await Store.db.deleteRow(session, stored, transaction: transaction);
    return stored;
  });

  /// Takes back [delete].
  Future<void> restore(Store store) =>
      writeInHousehold(ref, (session, transaction) => Store.db.insertRow(session, store, transaction: transaction));
}
