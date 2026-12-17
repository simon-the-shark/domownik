import "dart:async";

import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/reminder_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/deadline_category_info.dart";
import "../../../providers/deadline_categories_provider.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_chip.dart";
import "../api/deadline_categories_repository.dart";

/// When to remind, set once per deadline category for the whole household (spec: "ustawiane osobno dla każdego
/// typu").
class ReminderSettingsSheet extends ConsumerWidget {
  const ReminderSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.deadlines.reminders;
    final categories = ref.watch(deadlineCategoriesProvider).value ?? const IListConst<DeadlineCategoryInfo>([]);
    final repository = ref.watch(deadlineCategoriesRepositoryProvider.notifier);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.hint, style: context.typo.secondary),
          const Gap(AppSpacing.md),
          for (final category in categories.where((category) => !category.hidden)) ...[
            Text(category.name, style: context.typo.bodyStrong),
            const Gap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final option in ReminderConfig.deadlineDayOptions)
                  AppChip(
                    label: option == 0 ? t.onTheDay : t.daysBefore(n: option),
                    selected: category.daysBefore.contains(option),
                    onTap: () {
                      final current = category.daysBefore.toSet();
                      if (!current.remove(option)) current.add(option);
                      unawaited(repository.setReminderDays(category, current));
                    },
                  ),
              ],
            ),
            const Gap(AppSpacing.md),
          ],
        ],
      ),
    );
  }
}
