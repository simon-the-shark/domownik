import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";

import "../../../config/currency_config.dart";
import "../../../models/household_state.dart";
import "../../../models/pending_attachment.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_currency.dart";
import "../utils/entered_split.dart";
import "../utils/store_hints.dart";
import "receipt_line.dart";

part "expense_draft.freezed.dart";

/// What is picked in the expense form with chips and sheets; the typed texts are in `ExpenseForm`.
@freezed
abstract class ExpenseDraft with _$ExpenseDraft {
  const factory ExpenseDraft({
    /// A local date.
    required DateTime day,
    required String currency,

    /// Whether a foreign amount is converted to złoty; otherwise it is kept and settled in its own currency.
    required bool convert,

    /// Null for the joint account.
    required UuidValue? payerId,
    required SplitKind split,

    /// Person A's share for "Inaczej" by percent, in basis points.
    required int customRatioA,

    /// "Inaczej" by typed amounts instead of percent.
    required bool amountsMode,
    required ExpenseCategory category,
    @Default(IListConst([])) IList<ReceiptLine> lines,

    /// Files that wait for the expense to be saved.
    @Default(IListConst([])) IList<PendingAttachment> pending,

    /// The category (and split) came from what the household usually does at the store.
    @Default(false) bool suggested,

    /// The name of the saved scheme they came from.
    String? scheme,

    /// That scheme's rules for receipt lines.
    String? lineRules,

    /// Picked by hand, so the store's usual one doesn't replace it.
    @Default(false) bool categoryTouched,
    @Default(false) bool splitTouched,
  }) = _ExpenseDraft;

  const ExpenseDraft._();

  static const _defaultCategory = ExpenseCategory.groceries;

  /// A new expense, also one filled from a message of the household e-mail.
  factory ExpenseDraft.fresh({required HouseholdState household, InboxDocument? inbox}) => ExpenseDraft(
    day: switch (inbox?.issuedOn) {
      final issued? => readDay(issued),
      null => today(),
    },
    currency: inbox?.currency ?? CurrencyConfig.home,
    convert: true,
    payerId: household.defaultPayerId,
    split: SplitKind.household,
    customRatioA: household.ratioA,
    amountsMode: false,
    category: inbox?.category ?? _defaultCategory,
    categoryTouched: inbox?.category != null,
  );

  /// The saved [expense] with its receipt lines ([items]), split as [entered] says.
  factory ExpenseDraft.of(Expense expense, {required Iterable<ExpenseItem> items, required EnteredSplit entered}) =>
      ExpenseDraft(
        day: readDay(expense.spentOn),
        currency: expense.currency,
        // A saved foreign expense without the original amount was kept in its own currency.
        convert: expense.inZloty,
        payerId: expense.payerId,
        split: expense.split,
        customRatioA: entered.ratioA,
        amountsMode: entered.shares != null,
        category: expense.category,
        lines: items.map(receiptLineOf).toIList(),
        categoryTouched: true,
        splitTouched: true,
      );

  bool get foreign => currency != CurrencyConfig.home;

  /// Whether the typed amount is converted to złoty.
  bool get converted => foreign && convert;

  bool get byLines => split == SplitKind.items;

  bool get byAmounts => split == SplitKind.custom && amountsMode;

  /// Amounts typed for each person say on their own what is for someone else, and so do the receipt lines.
  bool get withOthers => !byLines && !byAmounts;

  /// With the usual category and split of [store]: from a saved scheme, else from the expenses there so far. What was
  /// picked by hand stays.
  ExpenseDraft withStoreHint(String store, {required IList<SplitScheme> schemes, required IList<Expense> history}) {
    if (categoryTouched) return this;
    if (schemeFor(store, schemes) case final found?) {
      return copyWith(
        split: splitTouched ? split : found.split,
        customRatioA: splitTouched ? customRatioA : found.customRatioA ?? customRatioA,
        category: found.category ?? category,
        lineRules: found.itemRules,
        scheme: found.name,
        suggested: true,
      );
    }
    // The scheme of the store typed before says nothing about this one.
    final plain = copyWith(scheme: null, lineRules: null);
    final hint = storeHint(store, history);
    if (hint == null) {
      // Neither does what the store typed before usually is.
      return suggested
          ? plain.copyWith(
              category: _defaultCategory,
              split: splitTouched ? split : SplitKind.household,
              suggested: false,
            )
          : plain;
    }
    return plain.copyWith(category: hint.category, split: splitTouched ? split : hint.split, suggested: true);
  }
}
