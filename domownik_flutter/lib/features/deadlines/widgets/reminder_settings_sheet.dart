import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/reminder_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/deadline_reminders_provider.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/deadline_labels.dart";
import "../../../widgets/app_chip.dart";
import "../api/deadlines_repository.dart";

/// When to remind, set once per deadline type for the whole household (spec: "ustawiane osobno dla każdego typu").
class ReminderSettingsSheet extends ConsumerWidget {
  const ReminderSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.deadlines.reminders;
    final days = ref.watch(deadlineReminderDaysProvider).value ?? const IMapConst<DeadlineType, IList<int>>({});
    final repository = ref.watch(deadlinesRepositoryProvider.notifier);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.hint, style: context.typo.secondary),
          const Gap(AppSpacing.md),
          for (final type in DeadlineType.values) ...[
            Text(deadlineTypeName(type), style: context.typo.bodyStrong),
            const Gap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final option in ReminderConfig.deadlineDayOptions)
                  AppChip(
                    label: option == 0 ? t.onTheDay : t.daysBefore(n: option),
                    selected: (days[type] ?? ReminderConfig.deadlineDaysBefore.lock).contains(option),
                    onTap: () {
                      final current = (days[type] ?? ReminderConfig.deadlineDaysBefore.lock).toSet();
                      if (!current.remove(option)) current.add(option);
                      unawaited(repository.setReminderDays(type, current.toList()));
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
