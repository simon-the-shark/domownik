import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart" show Transaction;
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show OfflineSyncDatabaseSession;

import "../../../providers/household_provider.dart";
import "../../../utils/store_changes.dart";

part "settlement_writer.g.dart";

/// Approves, closes and reopens months. Kept alive so an undo still works after leaving the screen.
@Riverpod(keepAlive: true)
class SettlementWriter extends _$SettlementWriter {
  @override
  void build() {}

  /// Records the signed-in person's approval of [balanceA]. The month closes once the other person of the settlement
  /// (A or B) has approved the same balance, or right away while there is no B yet. Members outside the settlement
  /// don't approve. Returns the settlement when it closed.
  Future<Settlement?> approve({
    required String month,
    required int balanceA,
    required int ratioA,
    required int correctionA,
  }) => writeInHousehold(ref, (session, transaction) async {
    final me = await myMemberId(ref, session, transaction: transaction);
    if (me == null) return null;
    final (settlingA, settlingB) = await _settling(session, transaction);
    if (me != settlingA && me != settlingB) return null;
    final partner = me == settlingA ? settlingB : settlingA;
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
    final partnerAgrees = approvals.any((approval) => approval.memberId == partner && approval.balanceA == balanceA);
    if (partner != null && !partnerAgrees) return null;
    return _close(session, transaction, month: month, balanceA: balanceA, ratioA: ratioA, correctionA: correctionA);
  });

  /// The member ids of A and B who are here now, the earliest of each slot as in `HouseholdState.memberBySlot`.
  Future<(UuidValue?, UuidValue?)> _settling(OfflineSyncDatabaseSession session, Transaction transaction) async {
    final members = await Member.db.find(
      session,
      where: (t) => t.leftAt.equals(null),
      orderBy: (t) => t.joinedAt,
      transaction: transaction,
    );
    UuidValue? first(MemberSlot slot) => members.where((member) => member.slot == slot).firstOrNull?.id;
    return (first(MemberSlot.a), first(MemberSlot.b));
  }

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

  /// Closes [month] unless the other phone's settlement of it synced in already. If both close it offline, the unique
  /// index on month makes sync keep one (see `closedMonths`).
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

  /// Opens a closed month again; its approvals go too. Returns them for [restore].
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
    (session, transaction) => settlement.changeStored(
      session,
      (stored) => stored.copyWith(transferredAt: done ? clock.now().toUtc() : null),
      transaction: transaction,
    ),
  );
}
