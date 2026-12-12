import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "household_provider.dart";
import "sync_session_provider.dart";

part "bank_transactions_provider.g.dart";

/// Payments the server read from the household's bank, waiting in "Do przejrzenia", newest first. Nothing becomes
/// an expense until someone saves it through the expense form.
@riverpod
Stream<IList<BankTransaction>> pendingBankTransactions(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* BankTransaction.db
      .watch(session, where: (t) => t.status.equals(InboxStatus.pending), orderBy: (t) => t.bookedOn)
      .map((rows) => rows.reversed.toIList());
}

/// One bank payment, for the expense form it is being saved through.
@riverpod
Future<BankTransaction?> bankTransaction(Ref ref, String id) async {
  final session = await ref.watch(syncSessionProvider.future);
  return BankTransaction.db.findById(session, UuidValue.fromString(id));
}

@Riverpod(keepAlive: true)
class BankTransactionActions extends _$BankTransactionActions {
  @override
  void build() {}

  /// Marks [payment] saved as the expense [savedId].
  Future<void> markSaved(BankTransaction payment, UuidValue savedId) => writeInHousehold(
    ref,
    (session, transaction) => BankTransaction.db.updateRow(
      session,
      payment.copyWith(status: InboxStatus.saved, savedId: savedId),
      transaction: transaction,
    ),
  );

  /// Dismisses or brings back [payments] in one transaction.
  Future<void> setStatus(Iterable<BankTransaction> payments, InboxStatus status) => writeInHousehold(
    ref,
    (session, transaction) => BankTransaction.db.update(session, [
      for (final payment in payments) payment.copyWith(status: status),
    ], transaction: transaction),
  );
}
