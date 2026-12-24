import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart" show DatabaseSession, Transaction;

import "../../../models/household_state.dart";
import "../../../providers/auth_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../utils/current_household.dart";
import "../../../utils/dates.dart";
import "../../../utils/month_key.dart";
import "../../../utils/store_changes.dart";
import "../utils/money_columns.dart";
import "../utils/reratio.dart";

part "ratio_writer.g.dart";

/// A changed household ratio, for [RatioWriter.undo]: the ratios it replaced, its own row and the expenses split again,
/// each as it was and as it is now.
typedef RatioChange = ({
  List<HouseholdRatio> before,
  UuidValue after,
  List<({ReratioedExpense before, ReratioedExpense after})> expenses,
});

/// Changes the household ratio from a month on. Kept alive: the screen may be gone before an undo runs.
@Riverpod(keepAlive: true)
class RatioWriter extends _$RatioWriter {
  @override
  void build() {}

  /// Splits shared expenses by [ratioA] from [fromMonth] on, instead of whatever was set for it and later months. The
  /// saved expenses of those months are split again, except in closed months and where they were split another way.
  Future<RatioChange> setFrom(String fromMonth, int ratioA) {
    final userId = ref.read(authProvider)!.authUserId;
    return writeInHousehold(ref, (session, transaction) async {
      final ratios = await HouseholdRatio.db.find(session, transaction: transaction);
      // Read here and not from householdStateProvider, so the ratio replaced is the one stored now.
      final state = HouseholdState.of(
        userId: userId,
        household: await currentHousehold(session, transaction: transaction),
        all: await Member.db.find(session, orderBy: (t) => t.joinedAt, transaction: transaction),
        ratios: ratios,
      );
      // Month keys sort as strings.
      final replaced = ratios.where((ratio) => ratio.fromMonth.compareTo(fromMonth) >= 0).toList();
      await HouseholdRatio.db.delete(session, replaced, transaction: transaction);
      // The same id on both phones, so one set on each of them offline is one ratio after the sync.
      final id = const Uuid().v5obj(state.household?.id?.uuid ?? userId.uuid, "ratio:$fromMonth");
      await HouseholdRatio.db.insertRow(
        session,
        HouseholdRatio(id: id, fromMonth: fromMonth, ratioA: ratioA, createdAt: clock.now().toUtc()),
        transaction: transaction,
      );

      final closed = {
        for (final settlement in await Settlement.db.find(session, transaction: transaction)) settlement.month,
      };
      final exceptions = {
        for (final ratio in await CategoryRatio.db.find(session, transaction: transaction)) ratio.category,
      };
      final expenses = <({ReratioedExpense before, ReratioedExpense after})>[];
      final saved = await Expense.db.find(
        session,
        where: (t) => t.spentOn >= storeDay(monthStart(fromMonth)),
        transaction: transaction,
      );
      for (final expense in saved) {
        final month = monthKey(readDay(expense.spentOn));
        if (closed.contains(month) || exceptions.contains(expense.category)) continue;
        final items = await _itemsOf(session, expense, transaction);
        final after = withHouseholdRatio(
          expense,
          items,
          from: state.ratioIn(month),
          to: ratioA,
          payer: state.slotOf(expense.payerId),
        );
        if (after == null) continue;
        final before = (expense: expense, items: items);
        await _store(session, before, after, transaction);
        expenses.add((before: before, after: after));
      }
      return (before: replaced, after: id, expenses: expenses);
    });
  }

  /// Takes [change] back. An expense somebody has split differently meanwhile stays as they left it.
  Future<void> undo(RatioChange change) => writeInHousehold(ref, (session, transaction) async {
    await HouseholdRatio.db.deleteWhere(session, where: (t) => t.id.equals(change.after), transaction: transaction);
    await HouseholdRatio.db.insert(session, change.before, transaction: transaction);
    for (final (:before, :after) in change.expenses) {
      final expense = await Expense.db.findById(session, after.expense.id!, transaction: transaction);
      if (expense == null) continue;
      final items = await _itemsOf(session, expense, transaction);
      final untouched =
          _sharesOf(expense.shareA, expense.shareB, items) ==
          _sharesOf(after.expense.shareA, after.expense.shareB, after.items);
      if (untouched) await _store(session, after, before, transaction);
    }
  });

  static String _sharesOf(int a, int b, List<ExpenseItem> items) =>
      ["$a/$b", for (final item in items) "${item.id}:${item.shareA}/${item.shareB}"].join(",");

  Future<List<ExpenseItem>> _itemsOf(DatabaseSession session, Expense expense, Transaction transaction) =>
      ExpenseItem.db.find(
        session,
        where: (t) => t.expenseId.equals(expense.id),
        orderBy: (t) => t.position,
        transaction: transaction,
      );

  Future<void> _store(
    DatabaseSession session,
    ReratioedExpense from,
    ReratioedExpense to,
    Transaction transaction,
  ) async {
    await to.expense.storeChanges(
      session,
      since: from.expense,
      transaction: transaction,
      together: expenseMoneyColumns,
    );
    for (final (index, item) in to.items.indexed) {
      await item.storeChanges(session, since: from.items[index], transaction: transaction, together: itemMoneyColumns);
    }
  }
}
