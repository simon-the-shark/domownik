import "dart:async";

import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:intl/intl.dart";

import "../../../config/ai_config.dart";
import "../../../config/spacing_config.dart";
import "../../../core/local_ai.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/ai_status.dart";
import "../../../providers/local_ai_provider.dart";
import "../../../providers/settings_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_segmented_control.dart";

/// The on-device assistant: download (with progress and cancel), remove, and whether to use it. Not shown where the
/// model can't run (the web, desktop, 32-bit phones).
class AiCard extends ConsumerWidget {
  const AiCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settings.ai;
    final status = ref.watch(localAiStatusProvider).value;
    if (status == null || status.state == AiState.unsupported) return const SizedBox.shrink();
    final notifier = ref.watch(localAiStatusProvider.notifier);
    final enabled = ref.watch(settingsProvider.select((settings) => settings.aiReview));
    final size = NumberFormat.decimalPatternDigits(
      locale: LocaleSettings.currentLocale.languageCode,
      decimalDigits: 1,
    ).format(ref.watch(localAiProvider).downloadSize / AiConfig.bytesPerGigabyte);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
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
            ...switch (status.state) {
              AiState.ready => [
                Text(t.ready, style: context.typo.secondary),
                const Gap(AppSpacing.md),
                AppSegmentedControl<bool>(
                  segments: [(true, t.on), (false, t.off)],
                  selected: enabled,
                  onChanged: (value) => ref.read(settingsProvider.notifier).setAiReview(enabled: value),
                ),
                const Gap(AppSpacing.md),
                AppButton(
                  label: t.remove,
                  icon: AppIcons.trash,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.text,
                  onPressed: () => unawaited(notifier.remove()),
                ),
              ],
              AiState.downloading => [
                Text(t.downloading(percent: status.progress), style: context.typo.body),
                const Gap(AppSpacing.md),
                AppButton(
                  label: t.cancel,
                  icon: AppIcons.x,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.soft,
                  onPressed: notifier.cancel,
                ),
              ],
              AiState.notInstalled || AiState.unsupported => [
                Text(t.size(size: size), style: context.typo.secondary),
                if (status.failed) ...[
                  const Gap(AppSpacing.xs),
                  Text(t.failed, style: context.typo.secondary.copyWith(color: context.appColors.danger)),
                ],
                const Gap(AppSpacing.md),
                AppButton(
                  label: t.download,
                  icon: AppIcons.downloadSimple,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.soft,
                  onPressed: () => unawaited(notifier.install()),
                ),
              ],
            },
          ],
        ),
      ),
    );
  }
}
