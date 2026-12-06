import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/sync_session_provider.dart";

part "settlement_approvals_provider.g.dart";

/// Who approved the balance of [month] ("2026-11") and at what amount.
@riverpod
Stream<IList<SettlementApproval>> settlementApprovals(Ref ref, String month) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* SettlementApproval.db
      .watch(session, where: (t) => t.month.equals(month), orderBy: (t) => t.approvedAt)
      .map((rows) => rows.toIList());
}
