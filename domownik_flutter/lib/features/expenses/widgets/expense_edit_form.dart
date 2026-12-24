import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/currency_config.dart";
import "../../../config/spacing_config.dart";
import "../../../hooks/use_save.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/date_chip_field.dart";
import "../../../widgets/photo_reading_card.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../../../widgets/record_attachments.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/exchange_rate_provider.dart";
import "../api/expenses_writer.dart";
import "../hooks/use_expense_form.dart";
import "../hooks/use_receipt_scan.dart";
import "../models/expense_form.dart";
import "../utils/expense_rows.dart";
import "../utils/scheme_summary.dart";
import "category_chips.dart";
import "currency_field.dart";
import "custom_split_fields.dart";
import "expense_summary.dart";
import "payer_split_fields.dart";
import "receipt_lines_editor.dart";
import "scheme_name_sheet.dart";

/// The form of a new expense or of [expense], once everything it starts from is loaded.
class ExpenseEditForm extends HookConsumerWidget {
  const ExpenseEditForm({
    required this.household,
    required this.onDone,
    this.expense,
    this.items = const [],
    this.store,
    this.inbox,
    this.scanOnOpen = false,
    super.key,
  });

  final HouseholdState household;
  final Expense? expense;

  /// The receipt lines saved with [expense].
  final List<ExpenseItem> items;

  /// The store of a new expense, when it is known.
  final String? store;

  /// The household e-mail message this new expense is made from.
  final InboxDocument? inbox;

  /// Start by photographing the receipt.
  final bool scanOnOpen;

  /// Called after saving, deleting or cancelling.
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final expense = this.expense;
    final writer = ref.watch(expensesWriterProvider.notifier);
    final editing = useExpenseForm(
      ref,
      expense: expense,
      items: items,
      store: store,
      inbox: inbox,
      household: household,
    );
    final photo = useReceiptScan(ref, editing, onOpen: scanOnOpen);
    final form = editing.form;
    final draft = editing.draft.value;

    final save = useSave(() async {
      if (!editing.validate()) {
        // The reason is next to the amount, out of sight at the bottom of the form.
        if (editing.needsRate) showUndoSnackbar(context, message: t.expenses.currency.needsRate);
        return;
      }
      await writer.saveWithFiles(
        editing.row(),
        before: expense,
        items: editing.items(),
        pending: editing.draft.value.pending.unlockView,
        inbox: inbox,
      );
      onDone();
    });

    void delete(Expense expense) {
      final deleted = writer.delete(expense);
      showUndoSnackbar(
        context,
        message: t.common.deleted(name: expense.title),
        onUndo: () => unawaited(deleted.then((removed) => writer.restore(expense, removed))),
      );
      onDone();
    }

    return AppScreen(
      title: expense == null ? t.expenses.edit.newTitle : t.expenses.edit.editTitle,
      leading: AppIconButton(icon: AppIcons.x, tooltip: t.common.cancel, onPressed: onDone),
      trailing: [
        if (expense == null && photo.scan != null)
          AppIconButton(icon: AppIcons.camera, tooltip: t.expenses.scan.button, onPressed: photo.scan),
      ],
      bottomPadding: AppSpacing.xl,
      footer: AppButton(label: t.expenses.edit.save, expand: true, onPressed: save),
      slivers: [
        SliverToBoxAdapter(
          child: ReactiveForm(
            formGroup: form.form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PhotoReadingCard(reading: photo.reader.state, onRetry: photo.reader.retry),
                _WhatAndWhen(editing: editing),
                const Gap(AppSpacing.md),
                _SplitAndCategory(editing: editing, household: household),
                // A scheme repeats a rule, not one receipt's amounts.
                if (!draft.byAmounts) _SaveSchemeButton(editing: editing, household: household),
                const Gap(AppSpacing.sm),
                ExpenseSummary(
                  household: household,
                  payer: draft.payerId,
                  shares: editing.split.shares,
                  others: editing.split.others,
                  currency: draft.converted ? CurrencyConfig.home : draft.currency,
                ),
                const Gap(AppSpacing.md),
                RecordAttachments(
                  kind: AttachmentOwner.expense,
                  // The message's files show until save, which hands them over to the expense.
                  ownerId: expense?.id ?? inbox?.id,
                  pending: draft.pending.unlockView,
                  onAddPending: (file) => editing.edit((draft) => draft.copyWith(pending: draft.pending.add(file))),
                  onRemovePending: (file) =>
                      editing.edit((draft) => draft.copyWith(pending: draft.pending.remove(file))),
                ),
                const Gap(AppSpacing.md),
                ReactiveAppTextField<String>(
                  formControl: form.notesControl,
                  label: t.expenses.edit.notesLabel,
                  maxLines: 3,
                  minLines: 1,
                ),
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

/// Amount and currency, store, title and day.
class _WhatAndWhen extends ConsumerWidget {
  const _WhatAndWhen({required this.editing});

  final ExpenseEditing editing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.expenses.edit;
    final form = editing.form;
    final draft = editing.draft.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReactiveAppTextField<String>(
          formControl: form.amountControl,
          label: draft.foreign ? t.amountIn(currency: draft.currency) : t.amountLabel,
          hint: t.amountHint,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          validationMessages: {AmountValidator.key: (_) => context.t.common.validation.amount},
        ),
        const Gap(AppSpacing.sm),
        CurrencyField(
          currency: draft.currency,
          rate: editing.rate,
          pln: editing.amount,
          convert: draft.convert,
          onChanged: (value) => editing.edit((draft) => draft.copyWith(currency: value)),
          onConvert: (value) => editing.edit((draft) => draft.copyWith(convert: value)),
          onRetryRate: () => ref.invalidate(exchangeRateProvider(draft.currency, draft.day)),
        ),
        const Gap(AppSpacing.md),
        ReactiveAppTextField<String>(
          formControl: form.storeControl,
          label: t.storeLabel,
          hint: t.storeHint,
          textInputAction: TextInputAction.next,
        ),
        if (editing.storeSuggestions.isNotEmpty) ...[
          const Gap(AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final name in editing.storeSuggestions)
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
          label: t.titleLabel,
          hint: t.titleHint,
          textInputAction: TextInputAction.next,
        ),
        const Gap(AppSpacing.md),
        DateChipField(
          label: t.dateLabel,
          day: draft.day,
          onChanged: (value) => editing.edit((draft) => draft.copyWith(day: value)),
        ),
        if (editing.duplicate) ...[
          const Gap(AppSpacing.sm),
          Text(
            t.duplicate(
              store: editing.storeName ?? "",
              day: formatDay(draft.day),
              amount: formatMoney(editing.amount, currency: draft.converted ? CurrencyConfig.home : draft.currency),
            ),
            style: context.typo.secondary.copyWith(color: context.appColors.warning),
          ),
        ],
      ],
    );
  }
}

/// Who paid, how it is split (also by receipt lines, with a part for someone else) and the category.
class _SplitAndCategory extends StatelessWidget {
  const _SplitAndCategory({required this.editing, required this.household});

  final ExpenseEditing editing;
  final HouseholdState household;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses;
    final form = editing.form;
    final draft = editing.draft.value;
    final split = editing.split;
    final names = household.settlerNames;
    void setRatio(int ratioA) => editing.edit((draft) => draft.copyWith(customRatioA: ratioA));
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PayerSplitFields(
            household: household,
            payer: draft.payerId,
            split: draft.split,
            customRatioA: draft.customRatioA,
            householdRatioA: editing.householdRatioA,
            allowItems: true,
            onPayer: (value) => editing.edit((draft) => draft.copyWith(payerId: value)),
            onSplit: (value) => editing.edit((draft) => draft.copyWith(split: value, splitTouched: true)),
            onCustomRatioA: setRatio,
            custom: CustomSplitFields(
              byAmounts: draft.byAmounts,
              onByAmounts: (value) => editing.edit((draft) => draft.copyWith(amountsMode: value)),
              ratioA: draft.customRatioA,
              onRatioA: setRatio,
              nameA: names.a,
              nameB: names.b,
              shareA: form.shareAControl,
              shareB: form.shareBControl,
              amount: editing.entered,
              excess: split.excess,
              shares: split.typed,
              currency: draft.currency,
            ),
          ),
          if (draft.withOthers) ...[
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(
              formControl: form.othersControl,
              label: t.edit.othersLabel,
              hint: t.edit.othersHint,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validationMessages: {AmountValidator.key: (_) => context.t.common.validation.amount},
            ),
            if (split.excess > 0) ...[
              const Gap(AppSpacing.xs),
              Text(
                t.edit.othersTooMuch(amount: formatMoney(split.excess, currency: draft.currency)),
                style: context.typo.secondary.copyWith(color: context.appColors.danger),
              ),
            ],
          ],
          if (draft.byLines) ...[
            const Gap(AppSpacing.md),
            ReceiptLinesEditor(
              lines: draft.lines,
              rules: draft.lineRules,
              amount: editing.amount,
              ratioA: editing.householdRatioA,
              nameA: names.a,
              nameB: household.memberBySlot(MemberSlot.b)?.name,
              onChanged: (change) => editing.edit((draft) => draft.copyWith(lines: change(draft.lines))),
            ),
          ],
          const Gap(AppSpacing.md),
          Row(
            children: [
              Expanded(child: Text(t.edit.categoryLabel, style: context.typo.secondary)),
              if (draft.suggested && !draft.categoryTouched)
                Text(switch (draft.scheme) {
                  final name? => t.ratios.schemeApplied(name: name),
                  null => t.edit.suggested,
                }, style: context.typo.caption),
            ],
          ),
          const Gap(AppSpacing.xs),
          CategoryChips(
            selected: draft.category,
            onSelected: (value) => editing.edit((draft) => draft.copyWith(category: value, categoryTouched: true)),
          ),
        ],
      ),
    );
  }
}

/// "Zapamiętaj": keeps this way of splitting for the store.
class _SaveSchemeButton extends ConsumerWidget {
  const _SaveSchemeButton({required this.editing, required this.household});

  final ExpenseEditing editing;
  final HouseholdState household;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.expenses.ratios;

    Future<void> save() async {
      final store = editing.storeName;
      final scheme = schemeRow(editing.draft.value, name: "", store: store);
      final summary = schemeSummary(
        store: store,
        split: scheme.split,
        customRatioA: scheme.customRatioA,
        category: scheme.category,
        household: household,
      );
      final name = await showAppSheet<String>(
        context,
        title: t.saveScheme,
        builder: (_) => SchemeNameSheet(initial: store ?? "", summary: summary),
      );
      if (name == null) return;
      await ref.read(expensesWriterProvider.notifier).saveScheme(scheme.copyWith(name: name));
      if (context.mounted) showUndoSnackbar(context, message: t.schemeSaved(name: name));
    }

    return AppButton(
      label: t.saveScheme,
      icon: AppIcons.star,
      variant: AppButtonVariant.text,
      size: AppButtonSize.small,
      onPressed: () => unawaited(save()),
    );
  }
}
