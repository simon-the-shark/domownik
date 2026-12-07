import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart" show Transaction;
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show OfflineSyncDatabaseSession;

import "../../../providers/household_provider.dart";

part "settlement_writer.g.dart";

/// Approves, closes and reopens months. Kept alive so an undo still works after leaving the screen.
@Riverpod(keepAlive: true)
class SettlementWriter extends _$SettlementWriter {
  @override
  void build() {}

  /// Records the signed-in person's approval of [balanceA]. The month closes once the other person has approved
  /// the same balance, or right away in a household of one. Returns the settlement when it closed.
  Future<Settlement?> approve({
    required String month,
    required int balanceA,
    required int ratioA,
    required int correctionA,
  }) => writeInHousehold(ref, (session, transaction) async {
    final me = await myMemberId(ref, session, transaction: transaction);
    if (me == null) return null;
    final approvals = await SettlementApproval.db.find(
      session,
      where: (t) => t.month.equals(month),
      transaction: transaction,
    );
    final mine = approvals.where((approval) => approval.memberId == me).toList();
    if (mine.isNotEmpty) await SettlementApproval.db.delete(session, mine, transaction: transaction);
    await SettlementApproval.db.insertRow(
      session,
      SettlementApproval(month: month, memberId: me, balanceA: balanceA, approvedAt: clock.now().toUtc()),
      transaction: transaction,
    );
    final members = await Member.db.count(session, transaction: transaction);
    final partnerAgrees = approvals.any((approval) => approval.memberId != me && approval.balanceA == balanceA);
    if (members > 1 && !partnerAgrees) return null;
    return _close(session, transaction, month: month, balanceA: balanceA, ratioA: ratioA, correctionA: correctionA);
  });

  /// Closes the month when both have approved the same balance but neither write closed it (approved offline).
  Future<Settlement> close({
    required String month,
    required int balanceA,
    required int ratioA,
    required int correctionA,
  }) => writeInHousehold(
    ref,
    (session, transaction) =>
        _close(session, transaction, month: month, balanceA: balanceA, ratioA: ratioA, correctionA: correctionA),
  );

  /// Closes [month] unless it is closed already (the other phone may have closed it too).
  Future<Settlement> _close(
    OfflineSyncDatabaseSession session,
    Transaction transaction, {
    required String month,
    required int balanceA,
    required int ratioA,
    required int correctionA,
  }) async {
    final closed = await Settlement.db.findFirstRow(
      session,
      where: (t) => t.month.equals(month),
      transaction: transaction,
    );
    return closed ??
        await Settlement.db.insertRow(
          session,
          Settlement(
            month: month,
            balanceA: balanceA,
            ratioA: ratioA,
            correctionA: correctionA == 0 ? null : correctionA,
            closedAt: clock.now().toUtc(),
          ),
          transaction: transaction,
        );
  }

  /// Withdraws the signed-in person's approval.
  Future<void> withdraw(String month) => writeInHousehold(ref, (session, transaction) async {
    final me = await myMemberId(ref, session, transaction: transaction);
    if (me == null) return;
    await SettlementApproval.db.deleteWhere(
      session,
      where: (t) => t.month.equals(month) & t.memberId.equals(me),
      transaction: transaction,
    );
  });

  /// Opens a closed month again; its approvals go too. Returns them for [restore]. Both phones may have closed the
  /// month while offline, so every settlement row of the month is removed.
  Future<List<SettlementApproval>> reopen(Settlement settlement) => writeInHousehold(ref, (session, transaction) async {
    final approvals = await SettlementApproval.db.find(
      session,
      where: (t) => t.month.equals(settlement.month),
      transaction: transaction,
    );
    if (approvals.isNotEmpty) await SettlementApproval.db.delete(session, approvals, transaction: transaction);
    await Settlement.db.deleteWhere(session, where: (t) => t.month.equals(settlement.month), transaction: transaction);
    return approvals;
  });

  Future<void> restore(Settlement settlement, List<SettlementApproval> approvals) =>
      writeInHousehold(ref, (session, transaction) async {
        await Settlement.db.insertRow(session, settlement, transaction: transaction);
        if (approvals.isNotEmpty) await SettlementApproval.db.insert(session, approvals, transaction: transaction);
      });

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
