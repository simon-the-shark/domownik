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
import "../../../widgets/member_avatar.dart";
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
                    // The badge goes below a name that needs the width (large text, a narrow phone).
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              group.merged && quantity.isNotEmpty ? "${group.name} · $quantity" : group.name,
                              style: nameStyle,
                            ),
                            if (detail.isNotEmpty && !group.merged) Text(detail, style: context.typo.secondary),
                          ],
                        ),
                        ?_badge(context),
                      ],
                    ),
                  ),
                  ?_trailing(context, expanded: expanded.value),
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

  /// Where a product comes from; one typed in by hand has none.
  Widget? _badge(BuildContext context) {
    if (group.merged) {
      final fromRecipes = group.items.where((item) => item.source != ShoppingSource.manual).length;
      if (fromRecipes == 0) return null;
      return StatusBadge(
        label: context.t.shopping.recipes(n: fromRecipes),
        tone: StatusTone.kitchen,
      );
    }
    final source = group.items.first.source;
    return switch (source) {
      ShoppingSource.manual => null,
      ShoppingSource.medicine => StatusBadge(label: _sourceName(source), tone: StatusTone.success),
      ShoppingSource.recipe ||
      ShoppingSource.cookidoo => StatusBadge(label: _sourceName(source), tone: StatusTone.kitchen),
    };
  }

  /// The arrow of a merged product, or who added one by hand.
  Widget? _trailing(BuildContext context, {required bool expanded}) {
    final first = group.items.first;
    final Widget child;
    if (group.merged) {
      child = Icon(
        expanded ? AppIcons.caretUp : AppIcons.caretDown,
        size: AppSizes.iconSmall,
        color: context.appColors.inkMuted,
      );
    } else if ((first.source, household?.memberById(first.addedBy)) case (ShoppingSource.manual, final member?)) {
      child = MemberAvatar(member: member, size: AppSizes.avatarSmall);
    } else {
      return null;
    }
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.sm),
      child: child,
    );
  }
}

String _sourceName(ShoppingSource source) => switch (source) {
  ShoppingSource.manual => t.shopping.sources.manual,
  ShoppingSource.recipe => t.shopping.sources.recipe,
  ShoppingSource.cookidoo => t.shopping.sources.cookidoo,
  ShoppingSource.medicine => t.shopping.sources.medicine,
};
