import "dart:async";

import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_save.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/deadline_category_info.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/deadline_labels.dart";
import "../../../utils/validate_form.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_sheet_body.dart";
import "../../../widgets/pressable.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/deadline_categories_repository.dart";
import "../models/deadline_category_form.dart";

/// Adds a deadline category ([category] null, placed at [position]) or renames, re-icons or removes one.
class DeadlineCategorySheet extends HookConsumerWidget {
  const DeadlineCategorySheet({required this.category, required this.position, super.key});

  final DeadlineCategoryInfo? category;
  final int position;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.deadlines.categories;
    final category = this.category;
    final form = DeadlineCategoryFormForm(
      useFormGroup(() => DeadlineCategoryFormForm.formElements(DeadlineCategoryForm(name: category?.name ?? ""))),
      null,
      null,
    );
    final icon = useState(category?.icon ?? deadlineCategoryIcons.keys.last);
    final repository = ref.watch(deadlineCategoriesRepositoryProvider.notifier);

    final save = useSave(() async {
      if (!validateForm(form.form)) return;
      final name = form.model.name;
      if (category == null) {
        await repository.add(name: name, icon: icon.value, position: position);
      } else {
        await repository.edit(category, name: name, icon: icon.value);
      }
      if (context.mounted) Navigator.of(context).pop();
    });

    final remove = useSave(() async {
      if (category == null) return;
      await repository.remove(category);
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: context.t.common.deleted(name: category.name),
        onUndo: () => unawaited(repository.restore(category)),
      );
      Navigator.of(context).pop();
    });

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
              autofocus: category == null,
            ),
            const Gap(AppSpacing.md),
            Text(t.iconLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final MapEntry(:key, :value) in deadlineCategoryIcons.entries)
                  _IconTile(icon: value, selected: icon.value == key, onTap: () => icon.value = key),
              ],
            ),
            if (category != null && category.removable) ...[
              const Gap(AppSpacing.sm),
              AppButton(
                label: context.t.common.delete,
                icon: AppIcons.trash,
                variant: AppButtonVariant.text,
                expand: true,
                onPressed: remove,
              ),
              Text(t.deleteHint, style: context.typo.caption.copyWith(color: context.appColors.inkMuted)),
            ],
          ],
        ),
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({required this.icon, required this.selected, required this.onTap});

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        shape: const CircleBorder(),
        child: SizedBox.square(
          dimension: AppSizes.tap,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: CircleBorder(side: selected ? BorderSide.none : BorderSide(color: c.line)),
              color: selected ? c.cobalt : null,
            ),
            child: Icon(icon, size: AppSizes.iconSmall, color: selected ? c.onCobalt : c.ink),
          ),
        ),
      ),
    );
  }
}
