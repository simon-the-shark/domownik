import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../i18n/strings.g.dart";
import "../../../models/pending_attachment.dart";
import "../../../providers/attachments_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/inbox_provider.dart";
import "../../../utils/dates.dart";
import "../../../utils/month_key.dart";
import "../../../utils/store_changes.dart";

part "expenses_writer.g.dart";

/// How a charge or a saved way of splitting is split: a custom ratio only means something with [SplitKind.custom].
const _splitColumns = {"split", "customRatioA"};

/// What [ExpensesWriter.delete] removed with an expense, for [ExpensesWriter.restore].
typedef DeletedExpense = ({List<ExpenseItem> items, List<Attachment> files});

/// A booked month of a charge: the expense and the charge before and after it, for [ExpensesWriter.undoCharge].
typedef BookedCharge = ({Expense expense, RecurringCharge before, RecurringCharge after});

/// Writes expenses and recurring charges. Kept alive: the editor closes before an undo can run.
@Riverpod(keepAlive: true)
class ExpensesWriter extends _$ExpensesWriter {
  @override
  void build() {}

  /// Inserts a new expense (no id; the current user is its author) or stores what changed in an existing one since
  /// [before], the row it was made from. The amount, its original currency and its split are stored as one.
  /// [items] replace the expense's receipt lines (empty when it is not split per line).
  Future<Expense> save(Expense expense, {required List<ExpenseItem> items, Expense? before}) =>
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
        final old = await ExpenseItem.db.find(
          session,
          where: (t) => t.expenseId.equals(saved.id),
          transaction: transaction,
        );
        await ExpenseItem.db.delete(session, old, transaction: transaction);
        await ExpenseItem.db.insert(session, [
          for (final (index, item) in items.indexed) item.copyWith(id: null, expenseId: saved.id, position: index),
        ], transaction: transaction);
        return saved;
      });

  /// [save] with the files waiting for the expense ([pending]). One made from the message [inbox] also takes over its
  /// files, and an invoice leaves its payment deadline.
  Future<void> saveWithFiles(
    Expense expense, {
    required List<ExpenseItem> items,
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

  /// Deletes the expense with its receipt lines and files; returns them for [restore].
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
      await Expense.db.deleteRow(session, expense, transaction: transaction);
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
  Future<void> saveCharge(RecurringCharge charge, {RecurringCharge? before}) => writeInHousehold(
    ref,
    (session, transaction) => charge.id == null
        ? RecurringCharge.db.insertRow(
            session,
            charge.copyWith(createdAt: clock.now().toUtc()),
            transaction: transaction,
          )
        : charge.storeChanges(session, since: before, transaction: transaction, together: _splitColumns),
  );

  Future<void> deleteCharge(RecurringCharge charge) => writeInHousehold(
    ref,
    (session, transaction) => RecurringCharge.db.deleteRow(session, charge, transaction: transaction),
  );

  Future<void> restoreCharge(RecurringCharge charge) => writeInHousehold(
    ref,
    (session, transaction) => RecurringCharge.db.insertRow(session, charge, transaction: transaction),
  );

  /// Books this month's [expense] of [charge] and marks the month as done; returns what [undoCharge] needs, or null
  /// when the month is booked already (a double tap, or the other phone was first).
  Future<BookedCharge?> bookCharge(RecurringCharge charge, Expense expense) =>
      writeInHousehold(ref, (session, transaction) async {
        final month = monthKey(readDay(expense.spentOn));
        final stored = await RecurringCharge.db.findById(session, charge.id!, transaction: transaction);
        if (stored == null || stored.lastCreatedMonth == month) return null;
        final me = await myMemberId(ref, session, transaction: transaction);
        final booked = await Expense.db.insertRow(
          session,
          expense.copyWith(recurringChargeId: charge.id, createdBy: me, createdAt: clock.now().toUtc()),
          transaction: transaction,
        );
        final after = await stored
            .copyWith(lastCreatedMonth: month)
            .storeChanges(session, since: stored, transaction: transaction);
        return (expense: booked, before: stored, after: after);
      });

  Future<void> undoCharge(BookedCharge booked) => writeInHousehold(ref, (session, transaction) async {
    await Expense.db.deleteRow(session, booked.expense, transaction: transaction);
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
