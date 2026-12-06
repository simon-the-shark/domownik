import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/household_provider.dart";

part "settlement_writer.g.dart";

/// Closes and reopens months. Kept alive so an undo still works after leaving the screen.
@Riverpod(keepAlive: true)
class SettlementWriter extends _$SettlementWriter {
  @override
  void build() {}

  /// Freezes the month's balance; later changes to its expenses no longer move it.
  Future<Settlement> close({required String month, required int balanceA, required int ratioA}) => writeInHousehold(
    ref,
    (session, transaction) => Settlement.db.insertRow(
      session,
      Settlement(month: month, balanceA: balanceA, ratioA: ratioA, closedAt: clock.now().toUtc()),
      transaction: transaction,
    ),
  );

  Future<void> reopen(Settlement settlement) => writeInHousehold(
    ref,
    (session, transaction) => Settlement.db.deleteRow(session, settlement, transaction: transaction),
  );

  Future<void> restore(Settlement settlement) => writeInHousehold(
    ref,
    (session, transaction) => Settlement.db.insertRow(session, settlement, transaction: transaction),
  );

  /// Marks the transfer as done (or not, with [done] false).
  Future<void> setTransferred(Settlement settlement, {required bool done}) => writeInHousehold(
    ref,
    (session, transaction) => Settlement.db.updateRow(
      session,
      settlement.copyWith(transferredAt: done ? clock.now().toUtc() : null),
      transaction: transaction,
    ),
  );
}
