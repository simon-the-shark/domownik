import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/settings_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_segmented_control.dart";

/// Whether photos may go to the assistant on the server (Gemini), and what that means.
class AssistantCard extends ConsumerWidget {
  const AssistantCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settings.assistant;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.sparkle, size: AppSizes.icon, color: context.appColors.inkMuted),
              const Gap(AppSpacing.md),
              Expanded(child: Text(t.title, style: context.typo.section)),
            ],
          ),
          const Gap(AppSpacing.sm),
          Text(t.hint, style: context.typo.secondary),
          const Gap(AppSpacing.md),
          AppSegmentedControl<bool>(
            segments: [(true, t.on), (false, t.off)],
            selected: ref.watch(settingsProvider.select((settings) => settings.assistant)),
            onChanged: (value) => ref.read(settingsProvider.notifier).setAssistant(enabled: value),
          ),
        ],
      ),
    );
  }
}
