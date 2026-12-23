import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";

import "../../../config/currency_config.dart";
import "../../../models/person_slot.dart";
import "../../../utils/blank_to_null.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/expense_split.dart";
import "../../../utils/parse_id.dart";
import "../models/expense_draft.dart";
import "../models/expense_form.dart";
import "../models/receipt_line.dart";
import "store_hints.dart";

/// The row to save from the form: [before] with its changes, or a new expense. [entered] is the amount as typed,
/// [amount] and [shares] are in the currency saved.
Expense expenseRow({
  required Expense? before,
  required ExpenseDraft draft,
  required ExpenseForm form,
  required int entered,
  required int amount,
  required Shares shares,
}) {
  final store = form.store.blankToNull;
  final base =
      before ??
      Expense(
        title: "",
        amount: 0,
        currency: CurrencyConfig.home,
        category: draft.category,
        spentOn: storeDay(draft.day),
        split: draft.split,
        shareA: 0,
        shareB: 0,
        createdAt: clock.now().toUtc(),
      );
  return base.copyWith(
    title: form.title.blankToNull ?? store ?? expenseCategoryName(draft.category),
    store: store,
    amount: amount,
    currency: draft.currency,
    originalAmount: draft.converted ? entered : null,
    category: draft.category,
    spentOn: storeDay(draft.day),
    payerId: draft.payerId,
    split: draft.split,
    shareA: shares.a,
    shareB: shares.b,
    notes: form.notes.blankToNull,
  );
}

/// The receipt lines to save with the expense, when it is split by them; the writer sets their expense and position.
List<ExpenseItem> expenseItemRows(ExpenseDraft draft, {required int ratioA, required PersonSlot? payer}) => [
  if (draft.byLines)
    for (final line in draft.lines) _itemRow(line, ratioA: ratioA, payer: payer),
];

ExpenseItem _itemRow(ReceiptLine line, {required int ratioA, required PersonSlot? payer}) {
  final shares = splitLine(amount: line.amount, split: line.split, ratioA: ratioA, payer: payer);
  return ExpenseItem(
    expenseId: nilId,
    name: line.name,
    amount: line.amount,
    discount: line.discount,
    split: line.split,
    shareA: shares.a,
    shareB: shares.b,
    position: 0,
  );
}

/// The way of splitting in the form, to save under [name]. It repeats a rule, not one receipt's amounts.
SplitScheme schemeRow(ExpenseDraft draft, {required String name, required String? store}) => SplitScheme(
  name: name,
  store: store,
  split: draft.split,
  customRatioA: draft.split == SplitKind.custom ? draft.customRatioA : null,
  category: draft.category,
  itemRules: draft.byLines ? encodeRules(draft.lines.map((line) => (name: line.name, split: line.split))) : null,
  createdAt: clock.now().toUtc(),
);
