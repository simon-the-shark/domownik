import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_sheet_body.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../models/expense_form.dart";
import "../models/line_form.dart";

/// What the line sheet pops with: the line's name, price and discount (grosze), or `removed`.
typedef LineSheetResult = ({String name, int price, int discount, bool removed});

/// Add or edit one receipt line.
class LineSheet extends HookWidget {
  const LineSheet({required this.initial, super.key});

  /// The line being edited (price = amount + discount), or null for a new one.
  final ({String name, int amount, int discount})? initial;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses.lines;
    final initial = this.initial;
    final form = LineFormForm(
      useFormGroup(
        () => LineFormForm.formElements(
          LineForm(
            name: initial?.name ?? "",
            price: initial == null ? "" : formatMoneyInput(initial.amount + initial.discount),
            discount: initial == null || initial.discount == 0 ? "" : formatMoneyInput(initial.discount),
          ),
        ),
      ),
      null,
      null,
    );
    final messages = {AmountValidator.key: (_) => context.t.common.validation.amount};

    void save() {
      if (!form.form.valid) {
        form.form.markAllAsTouched();
        return;
      }
      final model = form.model;
      final price = parseMoney(model.price) ?? 0;
      final discount = (parseMoney(model.discount) ?? 0).clamp(0, price);
      Navigator.of(context)
          .pop<LineSheetResult>((name: model.name.trim(), price: price, discount: discount, removed: false));
    }

    return AppSheetBody(
      footer: AppButton(label: context.t.common.save, expand: true, onPressed: save),
      child: ReactiveForm(
        formGroup: form.form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ReactiveAppTextField<String>(
              formControl: form.nameControl,
              label: t.nameLabel,
              hint: t.nameHint,
              autofocus: initial == null,
              textInputAction: TextInputAction.next,
            ),
            const Gap(AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ReactiveAppTextField<String>(
                    formControl: form.priceControl,
                    label: t.priceLabel,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                    validationMessages: messages,
                  ),
                ),
                const Gap(AppSpacing.sm),
                Expanded(
                  child: ReactiveAppTextField<String>(
                    formControl: form.discountControl,
                    label: t.discountLabel,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validationMessages: messages,
                  ),
                ),
              ],
            ),
            if (initial != null) ...[
              const Gap(AppSpacing.sm),
              AppButton(
                label: context.t.common.delete,
                icon: AppIcons.trash,
                variant: AppButtonVariant.text,
                expand: true,
                onPressed: () =>
                    Navigator.of(context).pop<LineSheetResult>((name: "", price: 0, discount: 0, removed: true)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
