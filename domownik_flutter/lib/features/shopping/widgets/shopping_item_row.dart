import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/format_quantity.dart";
import "../../../widgets/app_checkbox.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/person_avatar.dart";
import "../../../widgets/pressable.dart";
import "../../../widgets/status_badge.dart";
import "../models/shopping_group.dart";

/// One product: checkbox, name, quantity · source, and a source badge or the avatar of who added it.
/// A merged product (same thing from several recipes) expands to show where each part comes from.
class ShoppingItemRow extends HookWidget {
  const ShoppingItemRow({
    required this.group,
    required this.household,
    required this.onChecked,
    required this.onEdit,
    super.key,
  });

  final ShoppingGroup group;
  final HouseholdState? household;
  final ValueChanged<bool> onChecked;
  final ValueChanged<ShoppingItem> onEdit;

  @override
  Widget build(BuildContext context) {
    final expanded = useState(false);
    final t = context.t.shopping;
    final c = context.appColors;
    final checked = group.checked;
    final quantity = formatQuantity(group.quantity, group.unit);
    final first = group.items.first;
    final detail = [
      if (quantity.isNotEmpty) quantity,
      if (!group.merged && first.sourceLabel != null) first.sourceLabel!,
      if (checked ? household?.memberById(first.checkedBy) : null case final member?) t.checkedBy(name: member.name),
    ].join(" · ");
    final nameStyle = checked
        ? context.typo.body.copyWith(color: c.inkMuted, decoration: TextDecoration.lineThrough)
        : context.typo.bodyStrong;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Pressable(
          onTap: group.merged ? () => expanded.value = !expanded.value : () => onEdit(first),
          onLongPress: () => onEdit(first),
          shape: AppShapes.rounded(AppRadius.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.row),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(
                children: [
                  AppCheckbox(value: checked, onChanged: onChecked, semanticLabel: group.name),
                  const Gap(AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.merged && quantity.isNotEmpty ? "${group.name} · $quantity" : group.name,
                          style: nameStyle,
                        ),
                        if (detail.isNotEmpty && !group.merged) Text(detail, style: context.typo.secondary),
                      ],
                    ),
                  ),
                  const Gap(AppSpacing.sm),
                  _Trailing(group: group, household: household, expanded: expanded.value),
                ],
              ),
            ),
          ),
        ),
        if (group.merged && expanded.value)
          for (final item in group.items)
            Pressable(
              onTap: () => onEdit(item),
              shape: AppShapes.rounded(AppRadius.sm),
              child: Padding(
                padding: const EdgeInsets.only(left: AppSizes.avatar + AppSpacing.md, bottom: AppSpacing.sm),
                child: Text(
                  [
                    formatQuantity(item.quantity, item.unit),
                    item.sourceLabel ?? _sourceName(item.source),
                  ].where((part) => part.isNotEmpty).join(" · "),
                  style: context.typo.secondary,
                ),
              ),
            ),
      ],
    );
  }
}

String _sourceName(ShoppingSource source) => switch (source) {
  ShoppingSource.manual => t.shopping.sources.manual,
  ShoppingSource.recipe => t.shopping.sources.recipe,
  ShoppingSource.cookidoo => t.shopping.sources.cookidoo,
  ShoppingSource.medicine => t.shopping.sources.medicine,
};

class _Trailing extends StatelessWidget {
  const _Trailing({required this.group, required this.household, required this.expanded});

  final ShoppingGroup group;
  final HouseholdState? household;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final first = group.items.first;
    if (group.merged) {
      final fromRecipes = group.items.where((item) => item.source != ShoppingSource.manual).length;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (fromRecipes > 0)
            StatusBadge(
              label: context.t.shopping.recipes(n: fromRecipes),
              tone: StatusTone.kitchen,
            ),
          const Gap(AppSpacing.xs),
          Icon(
            expanded ? AppIcons.caretUp : AppIcons.caretDown,
            size: AppSizes.iconSmall,
            color: context.appColors.inkMuted,
          ),
        ],
      );
    }
    return switch (first.source) {
      ShoppingSource.manual => switch (household?.memberById(first.addedBy)) {
        final member? => PersonAvatar(
          tone: household?.toneOf(member) ?? member.tone,
          initial: member.initial,
          size: AppSizes.avatarSmall,
        ),
        null => const SizedBox.shrink(),
      },
      ShoppingSource.medicine => StatusBadge(label: _sourceName(first.source), tone: StatusTone.success),
      ShoppingSource.recipe ||
      ShoppingSource.cookidoo => StatusBadge(label: _sourceName(first.source), tone: StatusTone.kitchen),
    };
  }
}
