import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/pressable.dart";
import "../utils/seasonal_templates.dart";

/// The seasonal templates not in the safe yet ([existing] titles), added with one tap.
class SeasonalTemplatesCard extends StatelessWidget {
  const SeasonalTemplatesCard({required this.existing, required this.onAdd, super.key});

  final Set<String> existing;
  final ValueChanged<SeasonalTemplate> onAdd;

  @override
  Widget build(BuildContext context) {
    final t = context.t.deadlines.templates;
    final templates = seasonalTemplates().where((template) => !existing.contains(template.title)).toList();
    if (templates.isEmpty) return const SizedBox.shrink();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.title, style: context.typo.section),
          Text(t.hint, style: context.typo.secondary),
          const Gap(AppSpacing.xs),
          for (final template in templates) _TemplateRow(template: template, onAdd: () => onAdd(template)),
        ],
      ),
    );
  }
}

/// A row, not a chip: the name and the date both fit a narrow phone and large text.
class _TemplateRow extends StatelessWidget {
  const _TemplateRow({required this.template, required this.onAdd});

  final SeasonalTemplate template;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onAdd,
    shape: AppShapes.pill,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.tap),
      child: Row(
        children: [
          Icon(AppIcons.plus, size: AppSizes.iconSmall, color: context.appColors.cobalt),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(template.title, style: context.typo.body),
                Text(formatDay(readDay(template.dueOn)), style: context.typo.secondary),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
