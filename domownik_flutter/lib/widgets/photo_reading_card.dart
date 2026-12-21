import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../i18n/strings.g.dart";
import "../models/assistant_problem.dart";
import "../models/photo_reading.dart";
import "../theme/app_icons.dart";
import "../theme/theme_context.dart";
import "app_button.dart";
import "app_card.dart";

/// How filling the form from a photo went: a line while the assistant reads, then what it filled in (to be checked),
/// or why it did not. Nothing when no photo is being read.
class PhotoReadingCard extends StatelessWidget {
  const PhotoReadingCard({required this.reading, required this.onRetry, super.key});

  final PhotoReading reading;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.t.common.photo;
    final (text, retry) = switch (reading) {
      PhotoReadingIdle() => (null, false),
      PhotoReadingRunning() => (t.reading, false),
      PhotoReadingDone(filled: []) => (t.nothing, false),
      PhotoReadingDone(:final filled) => (t.filled(fields: filled.join(", ")), false),
      PhotoReadingFailed(:final problem) => switch (problem) {
        AssistantProblem.offline => (t.offline, true),
        AssistantProblem.notConfigured => (t.notConfigured, false),
        AssistantProblem.limit => (t.limit, false),
        AssistantProblem.failed => (t.failed, true),
      },
    };
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  Icon(AppIcons.sparkle, size: AppSizes.icon, color: context.appColors.cobalt),
                  const Gap(AppSpacing.sm),
                  Expanded(child: Text(text, style: context.typo.body)),
                ],
              ),
            ),
            if (retry) ...[
              const Gap(AppSpacing.sm),
              AppButton(label: t.retry, size: AppButtonSize.small, variant: AppButtonVariant.soft, onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}
