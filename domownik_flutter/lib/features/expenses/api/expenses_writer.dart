import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart" show DatabaseSession, Transaction;

import "../../../i18n/strings.g.dart";
import "../../../models/pending_attachment.dart";
import "../../../providers/attachments_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/inbox_provider.dart";
import "../../../utils/dates.dart";
import "../../../utils/month_key.dart";
import "../../../utils/store_changes.dart";
import "../utils/due_charges.dart";

part "expenses_writer.g.dart";

/// How a charge or a saved way of splitting is split: a custom ratio only means something with [SplitKind.custom].
const _splitColumns = {"split", "customRatioA"};

/// What [ExpensesWriter.delete] removed with an expense, for [ExpensesWriter.restore].
typedef DeletedExpense = ({List<ExpenseItem> items, List<Attachment> files});

/// A booked month of a charge: the expense and the charge before and after it, for [ExpensesWriter.undoCharge].
typedef BookedCharge = ({Expense expense, RecurringCharge before, RecurringCharge after});

/// A skipped month of a charge, for [ExpensesWriter.undoSkip].
typedef SkippedCharge = ({RecurringCharge before, RecurringCharge after});

/// Writes expenses and recurring charges. Kept alive: the editor closes before an undo can run.
@Riverpod(keepAlive: true)
class ExpensesWriter extends _$ExpensesWriter {
  @override
  void build() {}

  /// Inserts a new expense (no id; the current user is its author) or stores what changed in an existing one since
  /// [before], the row it was made from. The amount, its original currency and its split are stored as one.
  /// [items] become the expense's receipt lines (empty when it is not split per line); null leaves the saved ones.
  Future<Expense> save(Expense expense, {required List<ExpenseItem>? items, Expense? before}) =>
      writeInHousehold(ref, (session, transaction) async {
        final saved = expense.id != null
            ? await expense.storeChanges(
                session,
                since: before,
                transaction: transaction,
                together: const {"amount", "originalAmount", "currency", "split", "shareA", "shareB"},
              )
            : await Expense.db.insertRow(
                session,
                expense.copyWith(
                  createdBy: await myMemberId(ref, session, transaction: transaction),
                  createdAt: clock.now().toUtc(),
                ),
                transaction: transaction,
              );
        if (items != null) await _saveItems(session, saved.id!, items, transaction);
        return saved;
      });

  /// Changes the lines saved with the expense into [items] in place. Lines deleted and added again would double when
  /// the other person did the same offline.
  Future<void> _saveItems(
    DatabaseSession session,
    UuidValue expenseId,
    List<ExpenseItem> items,
    Transaction transaction,
  ) async {
    final left = await ExpenseItem.db.find(
      session,
      where: (t) => t.expenseId.equals(expenseId),
      orderBy: (t) => t.position,
      transaction: transaction,
    );
    final rows = [
      for (final (index, item) in items.indexed) item.copyWith(id: null, expenseId: expenseId, position: index),
    ];
    // The same line first, wherever it stands; then the changed ones in their order.
    final stored = [
      for (final row in rows)
        switch (left.indexWhere((old) => old.name == row.name && old.amount == row.amount)) {
          -1 => null,
          final index => left.removeAt(index),
        },
    ];
    for (final (index, row) in rows.indexed) {
      final old = stored[index] ?? (left.isEmpty ? null : left.removeAt(0));
      if (old == null) {
        await ExpenseItem.db.insertRow(session, row, transaction: transaction);
      } else {
        await row
            .copyWith(id: old.id)
            .storeChanges(
              session,
              since: old,
              transaction: transaction,
              together: const {"amount", "discount", "split", "shareA", "shareB"},
            );
      }
    }
    if (left.isNotEmpty) await ExpenseItem.db.delete(session, left, transaction: transaction);
  }

  /// [save] with the files waiting for the expense ([pending]). One made from the message [inbox] also takes over its
  /// files, and an invoice leaves its payment deadline.
  Future<void> saveWithFiles(
    Expense expense, {
    required List<ExpenseItem>? items,
    required List<PendingAttachment> pending,
    Expense? before,
    InboxDocument? inbox,
  }) async {
    final saved = await save(expense, items: items, before: before);
    final id = saved.id;
    if (id == null) return;
    await ref
        .read(attachmentWriterProvider.notifier)
        .addPending(kind: AttachmentOwner.expense, ownerId: id, pending: pending);
    if (inbox == null) return;
    final actions = ref.read(inboxActionsProvider.notifier);
    await actions.markSaved(inbox, kind: AttachmentOwner.expense, savedId: id);
    if (inbox.kind == InboxKind.invoice) {
      await actions.addPaymentDeadline(inbox, title: t.expenses.inbox.paymentTitle(name: saved.title));
    }
  }

  /// Deletes the expense with its receipt lines and files; returns them for [restore]. One the other person has deleted
  /// meanwhile is simply gone.
  Future<DeletedExpense> delete(Expense expense) async {
    final id = expense.id;
    final files = id == null ? const <Attachment>[] : await ref.read(attachmentWriterProvider.notifier).deleteOwned(id);
    final items = await writeInHousehold(ref, (session, transaction) async {
      final items = await ExpenseItem.db.find(
        session,
        where: (t) => t.expenseId.equals(expense.id),
        transaction: transaction,
      );
      await ExpenseItem.db.delete(session, items, transaction: transaction);
      await Expense.db.deleteWhere(session, where: (t) => t.id.equals(expense.id), transaction: transaction);
      return items;
    });
    return (items: items, files: files);
  }

  Future<void> restore(Expense expense, DeletedExpense deleted) async {
    await writeInHousehold(ref, (session, transaction) async {
      await Expense.db.insertRow(session, expense, transaction: transaction);
      await ExpenseItem.db.insert(session, deleted.items, transaction: transaction);
    });
    await ref.read(attachmentWriterProvider.notifier).restoreOwned(deleted.files);
  }

  /// Inserts a new charge (no id) or stores what changed in an existing one since [before], the row it was made from.
  /// One made active again starts with this month: the months it was paused have nothing to add.
  Future<void> saveCharge(RecurringCharge charge, {RecurringCharge? before}) => writeInHousehold(
    ref,
    (session, transaction) => charge.id == null
        ? RecurringCharge.db.insertRow(
            session,
            charge.copyWith(createdAt: clock.now().toUtc()),
            transaction: transaction,
          )
        : (before != null && !before.active && charge.active ? _resumed(charge) : charge).storeChanges(
            session,
            since: before,
            transaction: transaction,
            together: _splitColumns,
          ),
  );

  RecurringCharge _resumed(RecurringCharge charge) {
    final previous = shiftMonth(monthKey(today()), -1);
    return isChargeDone(charge, previous) ? charge : charge.copyWith(lastCreatedMonth: previous);
  }

  Future<void> deleteCharge(RecurringCharge charge) => writeInHousehold(
    ref,
    (session, transaction) => RecurringCharge.db.deleteRow(session, charge, transaction: transaction),
  );

  Future<void> restoreCharge(RecurringCharge charge) => writeInHousehold(
    ref,
    (session, transaction) => RecurringCharge.db.insertRow(session, charge, transaction: transaction),
  );

  /// Books [expense] of [charge] for the month of its day and marks the month as done; returns what [undoCharge] needs,
  /// or null when the month is booked already (a double tap, or the other phone was first): then it is only marked, as
  /// the mark may have gone back when both phones booked different months offline.
  Future<BookedCharge?> bookCharge(RecurringCharge charge, Expense expense) =>
      writeInHousehold(ref, (session, transaction) async {
        final month = monthKey(readDay(expense.spentOn));
        final stored = await RecurringCharge.db.findById(session, charge.id!, transaction: transaction);
        if (stored == null || isChargeDone(stored, month)) return null;
        final id = chargeExpenseId(charge.id!, month);
        final from = storeDay(monthStart(month));
        final before = await Expense.db.findFirstRow(
          session,
          where: (t) =>
              t.id.equals(id) |
              // Earlier versions gave it an id of its own.
              (t.recurringChargeId.equals(charge.id) &
                  (t.spentOn >= from) &
                  (t.spentOn < storeDay(monthStart(shiftMonth(month, 1))))),
          transaction: transaction,
        );
        if (before != null) {
          await stored.copyWith(lastCreatedMonth: month).storeChanges(session, since: stored, transaction: transaction);
          return null;
        }
        final me = await myMemberId(ref, session, transaction: transaction);
        final booked = await Expense.db.insertRow(
          session,
          expense.copyWith(id: id, recurringChargeId: charge.id, createdBy: me, createdAt: clock.now().toUtc()),
          transaction: transaction,
        );
        final after = await stored
            .copyWith(lastCreatedMonth: month)
            .storeChanges(session, since: stored, transaction: transaction);
        return (expense: booked, before: stored, after: after);
      });

  /// Marks [month] of [charge] as done without an expense; returns the charge before and after, for [undoSkip]. Null
  /// when it is done already.
  Future<SkippedCharge?> skipCharge(RecurringCharge charge, String month) =>
      writeInHousehold(ref, (session, transaction) async {
        final stored = await RecurringCharge.db.findById(session, charge.id!, transaction: transaction);
        if (stored == null || isChargeDone(stored, month)) return null;
        final after = await stored
            .copyWith(lastCreatedMonth: month)
            .storeChanges(session, since: stored, transaction: transaction);
        return (before: stored, after: after);
      });

  Future<void> undoSkip(SkippedCharge skipped) => writeInHousehold(
    ref,
    (session, transaction) => skipped.before.storeChanges(session, since: skipped.after, transaction: transaction),
  );

  Future<void> undoCharge(BookedCharge booked) => writeInHousehold(ref, (session, transaction) async {
    await Expense.db.deleteWhere(session, where: (t) => t.id.equals(booked.expense.id), transaction: transaction);
    await booked.before.storeChanges(session, since: booked.after, transaction: transaction);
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

  /// Inserts a new way of splitting (no id) or stores what changed in an existing one since [before].
  Future<void> saveScheme(SplitScheme scheme, {SplitScheme? before}) => writeInHousehold(
    ref,
    (session, transaction) => scheme.id == null
        ? SplitScheme.db.insertRow(session, scheme.copyWith(createdAt: clock.now().toUtc()), transaction: transaction)
        : scheme.storeChanges(session, since: before, transaction: transaction, together: _splitColumns),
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
