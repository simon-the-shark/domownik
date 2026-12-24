import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_save.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/blank_to_null.dart";
import "../../../utils/format_quantity.dart";
import "../../../utils/parse_quantity_line.dart";
import "../../../utils/validate_form.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_sheet_body.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../api/shopping_repository.dart";
import "../models/shopping_item_form.dart";
import "section_picker.dart";

/// Edit or delete one row of the list. [onDeleted] shows the undo snackbar on the screen below.
class ShoppingItemSheet extends HookConsumerWidget {
  const ShoppingItemSheet({required this.item, required this.onDeleted, super.key});

  final ShoppingItem item;
  final ValueChanged<List<ShoppingItem>> onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final form = ShoppingItemFormForm(
      useFormGroup(
        () => ShoppingItemFormForm.formElements(
          ShoppingItemForm(name: item.name, quantity: editableQuantity(item.quantity), unit: item.unit ?? ""),
        ),
        [item.id],
      ),
      null,
      null,
    );
    final section = useState(item.section);
    final repository = ref.watch(shoppingRepositoryProvider.notifier);

    final save = useSave(() async {
      if (!validateForm(form.form)) return;
      final model = form.model;
      await repository.save(
        item.copyWith(
          name: model.name.trim(),
          quantity: parseQuantity(model.quantity),
          unit: model.unit.blankToNull,
          section: section.value,
        ),
        before: item,
      );
      if (context.mounted) Navigator.of(context).pop();
    });

    return ReactiveForm(
      formGroup: form.form,
      child: AppSheetBody(
        footer: AppButton(label: t.common.save, onPressed: save, expand: true),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ReactiveAppTextField<String>(formControl: form.nameControl, label: t.shopping.item.nameLabel),
            const Gap(AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ReactiveAppTextField<String>(
                    formControl: form.quantityControl,
                    label: t.shopping.item.quantityLabel,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const Gap(AppSpacing.md),
                Expanded(
                  child: ReactiveAppTextField<String>(
                    formControl: form.unitControl,
                    label: t.shopping.item.unitLabel,
                    textCapitalization: TextCapitalization.none,
                  ),
                ),
              ],
            ),
            const Gap(AppSpacing.md),
            Text(t.shopping.item.sectionLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            SectionPicker(selected: section.value, onChanged: (value) => section.value = value),
            if (item.sourceLabel case final label?) ...[
              const Gap(AppSpacing.md),
              Text(label, style: context.typo.secondary),
            ],
            const Gap(AppSpacing.sm),
            AppButton(
              label: t.common.delete,
              icon: AppIcons.trash,
              variant: AppButtonVariant.text,
              expand: true,
              onPressed: () {
                Navigator.of(context).pop();
                unawaited(repository.delete([item]).then(onDeleted));
              },
            ),
          ],
        ),
      ),
    );
  }
}
