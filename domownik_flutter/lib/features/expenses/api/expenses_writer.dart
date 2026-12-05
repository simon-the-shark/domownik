import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/household_provider.dart";
import "../../../utils/dates.dart";
import "../../../utils/month_key.dart";

part "expenses_writer.g.dart";

/// Writes expenses and recurring charges. Kept alive: the editor closes before an undo can run.
@Riverpod(keepAlive: true)
class ExpensesWriter extends _$ExpensesWriter {
  @override
  void build() {}

  /// Inserts a new expense (no id; the current user is its author) or updates an existing one.
  Future<Expense> save(Expense expense) => writeInHousehold(ref, (session, transaction) async {
    if (expense.id != null) return Expense.db.updateRow(session, expense, transaction: transaction);
    final me = await myMemberId(ref, session, transaction: transaction);
    return Expense.db.insertRow(
      session,
      expense.copyWith(createdBy: me, createdAt: clock.now().toUtc()),
      transaction: transaction,
    );
  });

  Future<void> delete(Expense expense) =>
      writeInHousehold(ref, (session, transaction) => Expense.db.deleteRow(session, expense, transaction: transaction));

  Future<void> restore(Expense expense) =>
      writeInHousehold(ref, (session, transaction) => Expense.db.insertRow(session, expense, transaction: transaction));

  Future<void> saveCharge(RecurringCharge charge) => writeInHousehold(
    ref,
    (session, transaction) => charge.id == null
        ? RecurringCharge.db.insertRow(
            session,
            charge.copyWith(createdAt: clock.now().toUtc()),
            transaction: transaction,
          )
        : RecurringCharge.db.updateRow(session, charge, transaction: transaction),
  );

  Future<void> deleteCharge(RecurringCharge charge) => writeInHousehold(
    ref,
    (session, transaction) => RecurringCharge.db.deleteRow(session, charge, transaction: transaction),
  );

  Future<void> restoreCharge(RecurringCharge charge) => writeInHousehold(
    ref,
    (session, transaction) => RecurringCharge.db.insertRow(session, charge, transaction: transaction),
  );

  /// Books this month's [expense] of [charge] and marks the month as done; returns what [undoCharge] needs.
  Future<({Expense expense, RecurringCharge before})> bookCharge(RecurringCharge charge, Expense expense) =>
      writeInHousehold(ref, (session, transaction) async {
        final me = await myMemberId(ref, session, transaction: transaction);
        final booked = await Expense.db.insertRow(
          session,
          expense.copyWith(recurringChargeId: charge.id, createdBy: me, createdAt: clock.now().toUtc()),
          transaction: transaction,
        );
        await RecurringCharge.db.updateRow(
          session,
          charge.copyWith(lastCreatedMonth: monthKey(readDay(expense.spentOn))),
          transaction: transaction,
        );
        return (expense: booked, before: charge);
      });

  Future<void> undoCharge(({Expense expense, RecurringCharge before}) booked) =>
      writeInHousehold(ref, (session, transaction) async {
        await Expense.db.deleteRow(session, booked.expense, transaction: transaction);
        await RecurringCharge.db.updateRow(session, booked.before, transaction: transaction);
      });

  /// Sets [category]'s exception to the household ratio; null removes it. Returns the rows it replaced, for undo.
  Future<List<CategoryRatio>> setCategoryRatio(ExpenseCategory category, int? ratioA) =>
      writeInHousehold(ref, (session, transaction) async {
        final before = await CategoryRatio.db.find(
          session,
          where: (t) => t.category.equals(category),
          transaction: transaction,
        );
        await CategoryRatio.db.delete(session, before, transaction: transaction);
        if (ratioA != null) {
          await CategoryRatio.db.insertRow(
            session,
            CategoryRatio(category: category, ratioA: ratioA, createdAt: clock.now().toUtc()),
            transaction: transaction,
          );
        }
        return before;
      });

  /// Puts back the exceptions replaced by [setCategoryRatio].
  Future<void> restoreCategoryRatio(ExpenseCategory category, List<CategoryRatio> before) =>
      writeInHousehold(ref, (session, transaction) async {
        final now = await CategoryRatio.db.find(
          session,
          where: (t) => t.category.equals(category),
          transaction: transaction,
        );
        await CategoryRatio.db.delete(session, now, transaction: transaction);
        await CategoryRatio.db.insert(session, before, transaction: transaction);
      });

  Future<void> saveScheme(SplitScheme scheme) => writeInHousehold(
    ref,
    (session, transaction) => scheme.id == null
        ? SplitScheme.db.insertRow(session, scheme.copyWith(createdAt: clock.now().toUtc()), transaction: transaction)
        : SplitScheme.db.updateRow(session, scheme, transaction: transaction),
  );

  Future<void> deleteScheme(SplitScheme scheme) => writeInHousehold(
    ref,
    (session, transaction) => SplitScheme.db.deleteRow(session, scheme, transaction: transaction),
  );

  Future<void> restoreScheme(SplitScheme scheme) => writeInHousehold(
    ref,
    (session, transaction) => SplitScheme.db.insertRow(session, scheme, transaction: transaction),
  );
}
