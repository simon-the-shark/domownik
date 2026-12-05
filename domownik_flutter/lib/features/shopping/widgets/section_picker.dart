import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";

import "../../../config/spacing_config.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/pressable.dart";
import "../utils/section_name.dart";

/// Store sections as pills; the selected one is cobalt.
class SectionPicker extends StatelessWidget {
  const SectionPicker({required this.selected, required this.onChanged, super.key});

  final ShopSection selected;
  final ValueChanged<ShopSection> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final section in ShopSection.values)
          Pressable(
            onTap: () => onChanged(section),
            shape: AppShapes.pill,
            semanticLabel: sectionName(section),
            child: DecoratedBox(
              decoration: ShapeDecoration(shape: AppShapes.pill, color: section == selected ? c.cobalt : c.surfaceSunk),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                child: Text(
                  sectionName(section),
                  style: context.typo.secondary.copyWith(color: section == selected ? c.onCobalt : c.ink),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
