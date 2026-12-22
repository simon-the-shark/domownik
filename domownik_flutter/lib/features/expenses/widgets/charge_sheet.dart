import "dart:async";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/household_config.dart";
import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_save.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../providers/category_ratios_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/category_ratio.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/money.dart";
import "../../../utils/validate_form.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_checkbox.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_sheet_body.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../api/expenses_writer.dart";
import "../models/charge_form.dart";
import "../models/expense_form.dart";
import "payer_split_fields.dart";

/// Add or edit a recurring charge: name, amount (or an approximate one when it varies), day, payer and split.
class ChargeSheet extends HookConsumerWidget {
  const ChargeSheet({required this.charge, required this.household, required this.onDeleted, super.key});

  final RecurringCharge? charge;
  final HouseholdState? household;
  final ValueChanged<RecurringCharge> onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.expenses.charges.sheet;
    final charge = this.charge;
    final form = ChargeFormForm(
      useFormGroup(
        () => ChargeFormForm.formElements(
          ChargeForm(
            title: charge?.title ?? "",
            amount: charge == null ? "" : formatMoneyInput(charge.amount),
            day: "${charge?.dayOfMonth ?? 1}",
          ),
        ),
      ),
      null,
      null,
    );
    final payer = useState<UuidValue?>(charge == null ? household?.defaultPayerId : charge.payerId);
    final split = useState(charge?.split ?? SplitKind.household);
    final customRatioA = useState(charge?.customRatioA ?? household?.ratioA ?? HouseholdConfig.defaultRatioA);
    final category = useState(charge?.category ?? ExpenseCategory.bills);
    final variable = useState(charge?.variable ?? false);
    final active = useState(charge?.active ?? true);
    final exceptions = ref.watch(categoryRatiosProvider).value ?? const IMapConst<ExpenseCategory, int>({});
    final writer = ref.watch(expensesWriterProvider.notifier);
    final messages = context.t.common.validation;

    final save = useSave(() async {
      if (!validateForm(form.form)) return;
      final model = form.model;
      final row =
          (charge ??
                  RecurringCharge(
                    title: "",
                    amount: 0,
                    dayOfMonth: 1,
                    category: category.value,
                    split: split.value,
                    variable: false,
                    active: true,
                    createdAt: clock.now().toUtc(),
                  ))
              .copyWith(
                title: model.title.trim(),
                amount: parseMoney(model.amount) ?? 0,
                dayOfMonth: int.parse(model.day.trim()),
                category: category.value,
                payerId: payer.value,
                split: split.value,
                customRatioA: split.value == SplitKind.custom ? customRatioA.value : null,
                variable: variable.value,
                active: active.value,
              );
      await writer.saveCharge(row, before: charge);
      if (context.mounted) Navigator.of(context).pop();
    });

    return AppSheetBody(
      footer: AppButton(label: context.t.common.save, expand: true, onPressed: save),
      child: ReactiveForm(
        formGroup: form.form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ReactiveAppTextField<String>(formControl: form.titleControl, label: t.titleLabel, hint: t.titleHint),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(
              formControl: form.amountControl,
              label: variable.value ? t.amountVariableLabel : t.amountLabel,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validationMessages: {AmountValidator.key: (_) => messages.amount},
            ),
            const Gap(AppSpacing.sm),
            _CheckRow(value: variable.value, label: t.variable, onChanged: (value) => variable.value = value),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(
              formControl: form.dayControl,
              label: t.dayLabel,
              keyboardType: TextInputType.number,
              validationMessages: {DayOfMonthValidator.key: (_) => messages.dayOfMonth},
            ),
            const Gap(AppSpacing.md),
            PayerSplitFields(
              household: household,
              payer: payer.value,
              split: split.value,
              customRatioA: customRatioA.value,
              householdRatioA: ratioFor(category.value, exceptions, household?.ratioA ?? HouseholdConfig.defaultRatioA),
              onPayer: (value) => payer.value = value,
              onSplit: (value) => split.value = value,
              onCustomRatioA: (value) => customRatioA.value = value,
            ),
            const Gap(AppSpacing.md),
            Text(context.t.expenses.edit.categoryLabel, style: context.typo.secondary),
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
                    onTap: () => category.value = value,
                  ),
              ],
            ),
            if (charge != null) ...[
              const Gap(AppSpacing.md),
              _CheckRow(value: active.value, label: t.active, onChanged: (value) => active.value = value),
            ],
            if (charge != null) ...[
              const Gap(AppSpacing.sm),
              AppButton(
                label: context.t.common.delete,
                icon: AppIcons.trash,
                variant: AppButtonVariant.text,
                expand: true,
                onPressed: () {
                  Navigator.of(context).pop();
                  unawaited(writer.deleteCharge(charge).then((_) => onDeleted(charge)));
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.value, required this.label, required this.onChanged});

  final bool value;
  final String label;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      AppCheckbox(value: value, onChanged: onChanged, semanticLabel: label),
      const Gap(AppSpacing.sm),
      Expanded(
        child: ExcludeSemantics(child: Text(label, style: context.typo.body)),
      ),
    ],
  );
}
