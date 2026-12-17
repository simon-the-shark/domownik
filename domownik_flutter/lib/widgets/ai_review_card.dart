import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../i18n/strings.g.dart";
import "../models/ai_field.dart";
import "../theme/app_icons.dart";
import "../theme/theme_context.dart";
import "../utils/ai_review.dart";
import "app_card.dart";
import "app_chip.dart";

/// What the on-device assistant said about a form filled from a photo: a line while it looks, then the fields it
/// confirmed, and for every field it filled in, corrected or read differently both versions to pick from. Nothing
/// when it is not running and had nothing to say.
class AiReviewCard extends StatelessWidget {
  const AiReviewCard({
    required this.running,
    required this.fields,
    required this.usingAi,
    required this.onPick,
    super.key,
  });

  final bool running;
  final List<AiField> fields;

  /// For each field key: the form holds the assistant's version.
  final Map<String, bool> usingAi;
  final void Function(AiField field, {required bool useAi}) onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.t.common.ai;
    final c = context.appColors;
    if (!running && fields.isEmpty) return const SizedBox.shrink();
    final confirmed = [
      for (final field in fields)
        if (field.verdict == ReviewVerdict.confirmed) field.label,
    ];
    final choices = [
      for (final field in fields)
        if (field.verdict != ReviewVerdict.confirmed) field,
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(AppIcons.sparkle, size: AppSizes.icon, color: c.cobalt, semanticLabel: t.title),
                const Gap(AppSpacing.sm),
                Expanded(
                  child: Text(
                    running
                        ? t.checking
                        : choices.isEmpty
                        ? t.allConfirmed
                        : t.title,
                    style: context.typo.bodyStrong,
                  ),
                ),
              ],
            ),
            if (!running && choices.isNotEmpty && confirmed.isNotEmpty) ...[
              const Gap(AppSpacing.xs),
              Text(t.confirmed(fields: confirmed.join(", ")), style: context.typo.secondary),
            ],
            for (final field in choices) ...[
              const Gap(AppSpacing.md),
              Text(switch (field.verdict) {
                ReviewVerdict.filled => t.filled(field: field.label),
                ReviewVerdict.corrected => t.corrected(field: field.label),
                _ => t.conflict(field: field.label),
              }, style: context.typo.secondary),
              const Gap(AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  AppChip(
                    label: t.fromText(value: field.rules ?? t.empty),
                    selected: usingAi[field.key] != true,
                    onTap: () => onPick(field, useAi: false),
                  ),
                  AppChip(
                    label: t.fromAi(value: field.ai ?? t.empty),
                    icon: AppIcons.sparkle,
                    selected: usingAi[field.key] ?? false,
                    onTap: () => onPick(field, useAi: true),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
