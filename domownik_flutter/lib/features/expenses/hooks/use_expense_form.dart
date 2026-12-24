import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/currency_config.dart";
import "../../../config/expenses_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../models/household_state.dart";
import "../../../models/person_slot.dart";
import "../../../providers/category_ratios_provider.dart";
import "../../../providers/month_expenses_provider.dart";
import "../../../utils/blank_to_null.dart";
import "../../../utils/category_ratio.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_duplicates.dart";
import "../../../utils/expense_split.dart";
import "../../../utils/money.dart";
import "../../../utils/month_key.dart";
import "../../../utils/validate_form.dart";
import "../api/exchange_rate_provider.dart";
import "../api/split_schemes_provider.dart";
import "../api/store_history_provider.dart";
import "../models/expense_draft.dart";
import "../models/expense_form.dart";
import "../utils/convert_currency.dart";
import "../utils/entered_split.dart";
import "../utils/expense_rows.dart";
import "../utils/expense_shares.dart";
import "../utils/kept_money.dart";
import "../utils/store_hints.dart";

/// The expense form as it stands: the typed texts, what is picked, and what follows from both.
class ExpenseEditing {
  const ExpenseEditing._({
    required this.form,
    required this.draft,
    required this.entered,
    required this.rate,
    required this.amount,
    required this.householdRatioA,
    required this.payerSlot,
    required this.split,
    required this.storeName,
    required this.duplicate,
    required this.storeSuggestions,
    required this._keepsSplit,
    required this._expense,
  });

  final ExpenseFormForm form;
  final ValueNotifier<ExpenseDraft> draft;

  /// The amount as typed; 0 while there is none.
  final int entered;

  /// The exchange rate of a converted foreign amount, null for the others and for a saved amount that stays as it was.
  final AsyncValue<ExchangeRate>? rate;

  /// The amount in the currency saved; 0 while the rate is not known.
  final int amount;

  /// Person A's share for "Wspólne": the household ratio or the category's exception, in a saved expense its own one.
  final int householdRatioA;
  final PersonSlot? payerSlot;
  final ExpenseShares split;
  final String? storeName;

  /// Whether the same amount at the same store and day is there already.
  final bool duplicate;

  /// Stores used lately, except the one typed.
  final List<String> storeSuggestions;

  /// Whether a saved expense stays split as it was.
  final bool _keepsSplit;
  final Expense? _expense;

  void edit(ExpenseDraft Function(ExpenseDraft draft) change) => draft.value = change(draft.value);

  /// Whether the expense can be saved; shows what is missing when not.
  bool validate() => validateForm(form.form) && split.fits && !needsRate;

  /// Whether saving waits for the exchange rate (there is none without the internet).
  bool get needsRate => rate != null && !rate!.hasValue;

  Expense row() => expenseRow(
    before: _expense,
    draft: draft.value,
    form: form.model,
    entered: entered,
    amount: amount,
    shares: split.shares,
  );

  /// The receipt lines to save, null when the saved ones stay.
  List<ExpenseItem>? items() =>
      _keepsSplit ? null : expenseItemRows(draft.value, ratioA: householdRatioA, payer: payerSlot);
}

/// The state of the expense form: a new expense at [store] or from the e-mail message [inbox], or [expense] with its
/// receipt lines ([items]).
ExpenseEditing useExpenseForm(
  WidgetRef ref, {
  required Expense? expense,
  required List<ExpenseItem> items,
  required String? store,
  required InboxDocument? inbox,
  required HouseholdState household,
}) {
  final history = ref.watch(storeHistoryProvider).value ?? const IListConst<Expense>([]);
  final schemes = ref.watch(splitSchemesProvider).value ?? const IListConst<SplitScheme>([]);
  final exceptions = ref.watch(categoryRatiosProvider).value ?? const IMapConst<ExpenseCategory, int>({});
  // How the saved expense was split, in the currency its amount was typed in.
  final saved = useMemoized(() => expense == null ? null : enteredSplitOf(expense, defaultRatioA: household.ratioA));
  final form = ExpenseFormForm(
    useFormGroup(
      () => ExpenseFormForm.formElements(
        expense == null || saved == null ? _newTexts(store: store, inbox: inbox) : _textsOf(expense, saved),
      ),
    ),
    null,
    null,
  );
  final opened = useMemoized(
    () => expense == null || saved == null
        ? ExpenseDraft.fresh(household: household, inbox: inbox)
        : ExpenseDraft.of(expense, items: items, entered: saved),
  );
  final draft = useState(opened);
  final storeText = _useText(form.storeControl);
  final entered = parseMoney(_useText(form.amountControl)) ?? 0;
  final typedA = parseMoney(_useText(form.shareAControl));
  final typedB = parseMoney(_useText(form.shareBControl));
  final typedOthers = parseMoney(_useText(form.othersControl));

  useEffect(() {
    if (expense == null && storeText.isNotEmpty) {
      draft.value = draft.value.withStoreHint(storeText, schemes: schemes, history: history);
    }
    return null;
  }, [storeText, history.length, schemes.length]);
  // Read after the hint: a change during this build doesn't cause another one.
  final current = draft.value;

  // A field that is not shown must not block saving with a mistake left in it.
  useEffect(() {
    void enable(FormControl<String> control, {required bool shown}) =>
        shown ? control.markAsEnabled() : control.markAsDisabled();
    enable(form.shareAControl, shown: current.byAmounts);
    enable(form.shareBControl, shown: current.byAmounts);
    enable(form.othersControl, shown: current.withOthers);
    return null;
  }, [current.byAmounts, current.withOthers]);

  int ratioOf(ExpenseDraft draft) => ratioFor(draft.category, exceptions, household.ratioIn(monthKey(draft.day)));
  final parts = (a: typedA, b: typedB, others: typedOthers);
  final openedParts = useMemoized(() => parts);
  final kept = expense == null
      ? null
      : keptMoney(
          expense: expense,
          items: items,
          before: opened,
          now: current,
          sameAmount: entered == (expense.originalAmount ?? expense.amount),
          sameParts: parts == openedParts,
          ratioOf: ratioOf,
        );
  final keepsAmount = kept?.amount ?? false;
  final keepsSplit = kept?.split ?? false;

  final rate = current.converted && !keepsAmount
      ? ref.watch(exchangeRateProvider(current.currency, current.day))
      : null;
  final amount = expense != null && keepsAmount
      ? expense.amount
      : rate == null
      ? entered
      : switch (rate.value) {
          final found? => convertToPln(entered, found.rate),
          null => 0,
        };
  final householdRatioA = kept?.ratioA ?? ratioOf(current);
  final payerSlot = household.slotOf(current.payerId);
  final storeName = storeText.blankToNull;
  final monthExpenses = ref.watch(monthExpensesProvider(monthKey(current.day))).value;
  return ExpenseEditing._(
    form: form,
    draft: draft,
    entered: entered,
    rate: rate,
    amount: amount,
    householdRatioA: householdRatioA,
    payerSlot: payerSlot,
    split: expense != null && keepsSplit
        ? (
            shares: (a: expense.shareA, b: expense.shareB),
            others: expense.others,
            typed: current.byAmounts ? typedShares(amount: entered, a: typedA, b: typedB) : null,
            excess: 0,
            fits: true,
          )
        : expenseShares(
            current,
            entered: entered,
            amount: amount,
            typedA: typedA,
            typedB: typedB,
            typedOthers: typedOthers,
            householdRatioA: householdRatioA,
            payer: payerSlot,
          ),
    storeName: storeName,
    duplicate: isDuplicate(
      store: storeName,
      spentOn: storeDay(current.day),
      amount: amount,
      currency: current.converted ? CurrencyConfig.home : current.currency,
      id: expense?.id,
      expenses: monthExpenses ?? const IListConst<Expense>([]),
    ),
    storeSuggestions: knownStores(history)
        .where((name) => name.toLowerCase() != storeName?.toLowerCase())
        .take(ExpensesConfig.storeSuggestions)
        .toList(),
    keepsSplit: keepsSplit,
    expense: expense,
  );
}

String _useText(FormControl<String> control) => useStream(control.valueChanges, initialData: control.value).data ?? "";

ExpenseForm _newTexts({required String? store, required InboxDocument? inbox}) {
  final amount = inbox?.amount;
  // A receipt is titled with its store.
  final (inboxStore, title) = inbox?.kind == InboxKind.receipt ? (inbox?.title, null) : (null, inbox?.title);
  return ExpenseForm(
    amount: amount == null ? "" : formatMoneyInput(amount),
    title: title ?? "",
    store: store ?? inboxStore ?? "",
    notes: inbox?.subject ?? "",
  );
}

ExpenseForm _textsOf(Expense expense, EnteredSplit entered) {
  final shares = entered.shares;
  return ExpenseForm(
    amount: formatMoneyInput(expense.originalAmount ?? expense.amount),
    title: expense.title,
    store: expense.store ?? "",
    notes: expense.notes ?? "",
    shareA: shares == null ? "" : formatMoneyInput(shares.a),
    shareB: shares == null ? "" : formatMoneyInput(shares.b),
    others: shares == null && entered.others > 0 ? formatMoneyInput(entered.others) : "",
  );
}
