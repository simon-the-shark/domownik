import "dart:async";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/household_config.dart";
import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../models/person_slot.dart";
import "../../../providers/category_ratios_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/month_expenses_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/category_ratio.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_duplicates.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/expense_split.dart";
import "../../../utils/money.dart";
import "../../../utils/month_key.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_date_picker.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/expense_by_id_provider.dart";
import "../api/expenses_writer.dart";
import "../api/split_schemes_provider.dart";
import "../api/store_history_provider.dart";
import "../models/expense_form.dart";
import "../utils/scheme_summary.dart";
import "../utils/store_hints.dart";
import "../widgets/payer_split_fields.dart";
import "../widgets/scheme_name_sheet.dart";

/// New expense (no [id]; [store] pre-filled from the shopping list) or editing an existing one.
class ExpenseEditScreen extends ConsumerWidget {
  const ExpenseEditScreen({required this.id, required this.store, required this.onDone, super.key});

  final UuidValue? id;
  final String? store;

  /// Called after saving, deleting or cancelling.
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    if (id == null) return _ExpenseEditForm(expense: null, store: store, onDone: onDone);
    final t = context.t;
    final close = AppIconButton(icon: AppIcons.x, tooltip: t.common.cancel, onPressed: onDone);
    return switch (ref.watch(expenseByIdProvider(id))) {
      AsyncData(value: final expense?) => _ExpenseEditForm(
        key: ValueKey(id),
        expense: expense,
        store: null,
        onDone: onDone,
      ),
      AsyncData() => AppScreen(
        title: t.expenses.edit.editTitle,
        leading: close,
        slivers: [
          SliverToBoxAdapter(
            child: EmptyState(message: t.expenses.edit.notFound, icon: AppIcons.receipt),
          ),
        ],
      ),
      AsyncError(:final error, :final stackTrace) => AppScreen(
        title: t.expenses.edit.editTitle,
        leading: close,
        slivers: [SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace))],
      ),
      _ => AppScreen(title: t.expenses.edit.editTitle, leading: close, slivers: const []),
    };
  }
}

class _ExpenseEditForm extends HookConsumerWidget {
  const _ExpenseEditForm({required this.expense, required this.store, required this.onDone, super.key});

  final Expense? expense;
  final String? store;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final expense = this.expense;
    final household = ref.watch(householdStateProvider).value;
    final history = ref.watch(storeHistoryProvider).value ?? const IListConst<Expense>([]);
    final schemes = ref.watch(splitSchemesProvider).value ?? const IListConst<SplitScheme>([]);
    final exceptions = ref.watch(categoryRatiosProvider).value ?? const IMapConst<ExpenseCategory, int>({});
    final form = ExpenseFormForm(
      useFormGroup(
        () => ExpenseFormForm.formElements(
          ExpenseForm(
            amount: expense == null ? "" : formatMoneyInput(expense.amount),
            title: expense?.title ?? "",
            store: expense?.store ?? store ?? "",
            notes: expense?.notes ?? "",
          ),
        ),
      ),
      null,
      null,
    );
    final day = useState(expense == null ? today() : readDay(expense.spentOn));
    final payer = useState<UuidValue?>(expense == null ? household?.me?.id : expense.payerId);
    final split = useState(expense?.split ?? SplitKind.household);
    final customRatioA = useState(
      expense == null || expense.amount == 0
          ? household?.ratioA ?? HouseholdConfig.defaultRatioA
          : _roundToStep(expense.shareA * HouseholdConfig.ratioScale ~/ expense.amount),
    );
    final category = useState(expense?.category ?? ExpenseCategory.groceries);
    final suggested = useState(false);
    final appliedScheme = useState<String?>(null);
    final categoryTouched = useRef(expense != null);
    final amountText = useStream(form.amountControl.valueChanges, initialData: form.amountControl.value).data ?? "";
    final storeText = useStream(form.storeControl.valueChanges, initialData: form.storeControl.value).data ?? "";
    final monthExpenses = ref.watch(monthExpensesProvider(monthKey(day.value))).value ?? const IListConst<Expense>([]);
    final writer = ref.read(expensesWriterProvider.notifier);

    void applyHint(String value) {
      if (categoryTouched.value) return;
      if (schemeFor(value, schemes) case final scheme?) {
        split.value = scheme.split;
        if (scheme.customRatioA case final ratio?) customRatioA.value = ratio;
        if (scheme.category case final saved?) category.value = saved;
        appliedScheme.value = scheme.name;
        suggested.value = true;
        return;
      }
      appliedScheme.value = null;
      final hint = storeHint(value, history);
      if (hint == null) return;
      category.value = hint.category;
      split.value = hint.split;
      suggested.value = true;
    }

    useEffect(() {
      if (expense == null && storeText.isNotEmpty) applyHint(storeText);
      return null;
    }, [storeText, history.length, schemes.length]);

    final amount = parseMoney(amountText) ?? 0;
    final householdRatioA = ratioFor(category.value, exceptions, household?.ratioA ?? HouseholdConfig.defaultRatioA);
    final ratio = split.value == SplitKind.custom ? customRatioA.value : householdRatioA;
    final payerSlot = household?.slotOf(payer.value);
    final shares = splitAmount(amount: amount, split: split.value, ratioA: ratio, payer: payerSlot);
    final storeName = storeText.trim().isEmpty ? null : storeText.trim();
    final duplicate = isDuplicate(
      store: storeName,
      spentOn: storeDay(day.value),
      amount: amount,
      id: expense?.id,
      expenses: monthExpenses,
    );

    void save() {
      if (!form.form.valid) {
        form.form.markAllAsTouched();
        return;
      }
      final model = form.model;
      final title = model.title.trim();
      final notes = model.notes.trim();
      final row =
          (expense ??
                  Expense(
                    title: "",
                    amount: 0,
                    currency: _pln,
                    category: category.value,
                    spentOn: storeDay(day.value),
                    split: split.value,
                    shareA: 0,
                    shareB: 0,
                    createdAt: clock.now().toUtc(),
                  ))
              .copyWith(
                title: title.isNotEmpty ? title : storeName ?? expenseCategoryName(category.value),
                store: storeName,
                amount: amount,
                category: category.value,
                spentOn: storeDay(day.value),
                payerId: payer.value,
                split: split.value,
                shareA: shares.a,
                shareB: shares.b,
                notes: notes.isEmpty ? null : notes,
              );
      unawaited(writer.save(row));
      onDone();
    }

    Future<void> saveScheme() async {
      final custom = split.value == SplitKind.custom ? customRatioA.value : null;
      final summary = schemeSummary(
        store: storeName,
        split: split.value,
        customRatioA: custom,
        category: category.value,
        household: household,
      );
      final name = await showAppSheet<String>(
        context,
        title: t.expenses.ratios.saveScheme,
        builder: (_) => SchemeNameSheet(initial: storeName ?? "", summary: summary),
      );
      if (name == null) return;
      final scheme = SplitScheme(
        name: name,
        store: storeName,
        split: split.value,
        customRatioA: custom,
        category: category.value,
        createdAt: clock.now().toUtc(),
      );
      await writer.saveScheme(scheme);
      if (!context.mounted) return;
      showUndoSnackbar(context, message: t.expenses.ratios.schemeSaved(name: name));
    }

    void delete(Expense expense) {
      unawaited(writer.delete(expense));
      showUndoSnackbar(
        context,
        message: t.common.deleted(name: expense.title),
        onUndo: () => unawaited(writer.restore(expense)),
      );
      onDone();
    }

    final stores = knownStores(history)
        .where((name) => name.toLowerCase() != storeText.trim().toLowerCase())
        .take(_storeSuggestions);
    final amountMessages = {AmountValidator.key: (_) => t.common.validation.amount};
    return AppScreen(
      title: expense == null ? t.expenses.edit.newTitle : t.expenses.edit.editTitle,
      leading: AppIconButton(icon: AppIcons.x, tooltip: t.common.cancel, onPressed: onDone),
      bottomPadding: AppSpacing.xl,
      slivers: [
        SliverToBoxAdapter(
          child: ReactiveForm(
            formGroup: form.form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ReactiveAppTextField<String>(
                  formControl: form.amountControl,
                  label: t.expenses.edit.amountLabel,
                  hint: t.expenses.edit.amountHint,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  validationMessages: amountMessages,
                ),
                const Gap(AppSpacing.md),
                ReactiveAppTextField<String>(
                  formControl: form.storeControl,
                  label: t.expenses.edit.storeLabel,
                  hint: t.expenses.edit.storeHint,
                  textInputAction: TextInputAction.next,
                ),
                if (stores.isNotEmpty) ...[
                  const Gap(AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final name in stores)
                        AppChip(
                          label: name,
                          icon: AppIcons.storefront,
                          selected: false,
                          onTap: () => form.storeControl.value = name,
                        ),
                    ],
                  ),
                ],
                const Gap(AppSpacing.md),
                ReactiveAppTextField<String>(
                  formControl: form.titleControl,
                  label: t.expenses.edit.titleLabel,
                  hint: t.expenses.edit.titleHint,
                  textInputAction: TextInputAction.next,
                ),
                const Gap(AppSpacing.md),
                Text(t.expenses.edit.dateLabel, style: context.typo.secondary),
                const Gap(AppSpacing.xs),
                Wrap(
                  children: [
                    AppChip(
                      label: formatDay(day.value),
                      icon: AppIcons.calendarBlank,
                      selected: true,
                      onTap: () => unawaited(
                        showAppDatePicker(context, initial: day.value).then((picked) {
                          if (picked != null) day.value = picked;
                        }),
                      ),
                    ),
                  ],
                ),
                if (duplicate) ...[
                  const Gap(AppSpacing.sm),
                  Text(
                    t.expenses.edit.duplicate(
                      store: storeName ?? "",
                      day: formatDay(day.value),
                      amount: formatMoney(amount),
                    ),
                    style: context.typo.secondary.copyWith(color: context.appColors.warning),
                  ),
                ],
                const Gap(AppSpacing.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PayerSplitFields(
                        household: household,
                        payer: payer.value,
                        split: split.value,
                        customRatioA: customRatioA.value,
                        householdRatioA: householdRatioA,
                        onPayer: (value) => payer.value = value,
                        onSplit: (value) => split.value = value,
                        onCustomRatioA: (value) => customRatioA.value = value,
                      ),
                      const Gap(AppSpacing.md),
                      Row(
                        children: [
                          Expanded(child: Text(t.expenses.edit.categoryLabel, style: context.typo.secondary)),
                          if (suggested.value && !categoryTouched.value)
                            Text(switch (appliedScheme.value) {
                              final name? => t.expenses.ratios.schemeApplied(name: name),
                              null => t.expenses.edit.suggested,
                            }, style: context.typo.caption),
                        ],
                      ),
                      const Gap(AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final value in ExpenseCategory.values)
                            AppChip(
                              label: expenseCategoryName(value),
                              icon: expenseCategoryIcon(value),
                              selected: category.value == value,
                              onTap: () {
                                categoryTouched.value = true;
                                category.value = value;
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                AppButton(
                  label: t.expenses.ratios.saveScheme,
                  icon: AppIcons.star,
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.small,
                  onPressed: () => unawaited(saveScheme()),
                ),
                const Gap(AppSpacing.sm),
                _Summary(household: household, payer: payer.value, shares: shares),
                const Gap(AppSpacing.md),
                ReactiveAppTextField<String>(
                  formControl: form.notesControl,
                  label: t.expenses.edit.notesLabel,
                  maxLines: 3,
                  minLines: 1,
                ),
                const Gap(AppSpacing.lg),
                AppButton(label: t.expenses.edit.save, expand: true, onPressed: save),
                if (expense != null) ...[
                  const Gap(AppSpacing.sm),
                  AppButton(
                    label: t.common.delete,
                    icon: AppIcons.trash,
                    variant: AppButtonVariant.text,
                    expand: true,
                    onPressed: () => delete(expense),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// What lands on each person and who pays back whom for this one expense.
class _Summary extends StatelessWidget {
  const _Summary({required this.household, required this.payer, required this.shares});

  final HouseholdState? household;
  final UuidValue? payer;
  final Shares shares;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses.edit;
    final c = context.appColors;
    final a = household?.memberBySlot(MemberSlot.a);
    final b = household?.memberBySlot(MemberSlot.b);
    final style = context.typo.body.copyWith(color: c.onCobaltSoft);
    final payerSlot = household?.slotOf(payer);
    final String result;
    if (payer == null) {
      result = t.jointNote;
    } else {
      final (from, to, owed) = payerSlot == PersonSlot.a ? (b, a, shares.b) : (a, b, shares.a);
      result = owed == 0 || from == null || to == null
          ? t.noDebt
          : t.debt(from: from.name, to: to.name, amount: formatMoney(owed));
    }
    return AppCard(
      color: c.cobaltSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (a != null)
            Text(
              t.share(name: a.name, amount: formatMoney(shares.a)),
              style: style,
            ),
          if (b != null)
            Text(
              t.share(name: b.name, amount: formatMoney(shares.b)),
              style: style,
            ),
          const Gap(AppSpacing.sm),
          Text(result, style: context.typo.bodyStrong.copyWith(color: c.onCobaltSoft)),
        ],
      ),
    );
  }
}

int _roundToStep(int ratio) =>
    ((ratio / HouseholdConfig.ratioStep).round() * HouseholdConfig.ratioStep).clamp(0, HouseholdConfig.ratioScale);

const _pln = "PLN";
const _storeSuggestions = 6;
