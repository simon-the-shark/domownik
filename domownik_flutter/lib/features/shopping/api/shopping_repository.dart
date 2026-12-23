import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/store_changes.dart";

part "shopping_repository.g.dart";

/// The shared shopping list from the local database. Writes go to the household space and sync in the background.
@riverpod
class ShoppingRepository extends _$ShoppingRepository {
  @override
  Stream<IList<ShoppingItem>> build() async* {
    final session = await ref.watch(syncSessionProvider.future);
    yield* ShoppingItem.db.watch(session, orderBy: (t) => t.createdAt).map((rows) => rows.toIList());
  }

  /// Checks or unchecks [items] (a merged product checks all its positions).
  Future<void> setChecked(Iterable<ShoppingItem> items, {required bool checked}) async {
    final now = clock.now().toUtc();
    await writeInHousehold(ref, (session, transaction) async {
      final me = await myMemberId(ref, session, transaction: transaction);
      for (final item in items) {
        await item.changeStored(
          session,
          (stored) => stored.copyWith(checkedAt: checked ? now : null, checkedBy: checked ? me : null),
          transaction: transaction,
        );
      }
    });
  }

  /// Stores the edited [item]; [before] is the row it was made from.
  Future<void> save(ShoppingItem item, {required ShoppingItem before}) => writeInHousehold(
    ref,
    (session, transaction) => item.storeChanges(session, since: before, transaction: transaction),
  );

  /// Deletes [items] and returns them, so the "Cofnij" snackbar can [restore] them.
  Future<List<ShoppingItem>> delete(List<ShoppingItem> items) =>
      writeInHousehold(ref, (session, transaction) => ShoppingItem.db.delete(session, items, transaction: transaction));

  /// Deletes every checked row (read from the database, not the possibly stale stream) and returns them.
  Future<List<ShoppingItem>> clearChecked() => writeInHousehold(ref, (session, transaction) async {
    final items = await ShoppingItem.db.find(
      session,
      where: (t) => t.checkedAt.notEquals(null),
      transaction: transaction,
    );
    return items.isEmpty ? items : ShoppingItem.db.delete(session, items, transaction: transaction);
  });

  Future<void> restore(List<ShoppingItem> items) => writeInHousehold(
    ref,
    (session, transaction) =>
        ShoppingItem.db.insert(session, [for (final item in items) item.copyWith(id: null)], transaction: transaction),
  );
}
