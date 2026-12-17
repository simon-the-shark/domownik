import "dart:async";

import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/deadline_category_info.dart";
import "../../../providers/deadline_categories_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/deadline_labels.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/pressable.dart";
import "../api/deadline_categories_repository.dart";
import "deadline_category_sheet.dart";

/// The household's deadline categories: tap one to rename it, change its icon or remove it, arrows to reorder, and
/// removed built-in ones to bring back.
class DeadlineCategoriesSheet extends ConsumerWidget {
  const DeadlineCategoriesSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.deadlines.categories;
    final all = ref.watch(deadlineCategoriesProvider).value ?? const IListConst<DeadlineCategoryInfo>([]);
    final visible = all.where((category) => !category.hidden).toList();
    final hidden = all.where((category) => category.hidden).toList();
    final repository = ref.watch(deadlineCategoriesRepositoryProvider.notifier);

    void open(DeadlineCategoryInfo? category) => unawaited(
      showAppSheet<void>(
        context,
        title: category == null ? t.newTitle : t.editTitle,
        builder: (_) => DeadlineCategorySheet(category: category, position: visible.length),
      ),
    );

    void move(int from, int to) {
      final ordered = [...visible];
      ordered.insert(to, ordered.removeAt(from));
      unawaited(repository.reorder(ordered));
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.hint, style: context.typo.secondary),
          const Gap(AppSpacing.sm),
          for (final (index, category) in visible.indexed)
            _CategoryRow(
              key: ValueKey((category.kind, category.id)),
              category: category,
              onTap: () => open(category),
              onUp: index == 0 ? null : () => move(index, index - 1),
              onDown: index == visible.length - 1 ? null : () => move(index, index + 1),
            ),
          const Gap(AppSpacing.sm),
          AppButton(
            label: t.add,
            icon: AppIcons.plus,
            variant: AppButtonVariant.soft,
            expand: true,
            onPressed: () => open(null),
          ),
          if (hidden.isNotEmpty) ...[
            const Gap(AppSpacing.md),
            Text(t.hidden, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final category in hidden)
                  AppChip(
                    label: category.name,
                    icon: AppIcons.arrowCounterClockwise,
                    selected: false,
                    onTap: () => unawaited(repository.restore(category)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.onTap,
    required this.onUp,
    required this.onDown,
    super.key,
  });

  final DeadlineCategoryInfo category;
  final VoidCallback onTap;
  final VoidCallback? onUp;
  final VoidCallback? onDown;

  @override
  Widget build(BuildContext context) {
    final t = context.t.deadlines.categories;
    final c = context.appColors;
    return Row(
      children: [
        Expanded(
          child: Pressable(
            onTap: onTap,
            shape: const StadiumBorder(),
            semanticLabel: t.editOf(name: category.name),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
              child: Row(
                children: [
                  Icon(deadlineIcon(category.icon), size: AppSizes.iconSmall, color: c.inkMuted),
                  const Gap(AppSpacing.sm),
                  Expanded(child: Text(category.name, style: context.typo.body)),
                  Icon(AppIcons.pencilSimple, size: AppSizes.iconSmall, color: c.inkMuted),
                ],
              ),
            ),
          ),
        ),
        AppIconButton(icon: AppIcons.caretUp, tooltip: t.moveUp, onPressed: onUp),
        AppIconButton(icon: AppIcons.caretDown, tooltip: t.moveDown, onPressed: onDown),
      ],
    );
  }
}
