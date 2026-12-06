import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/module_tone.dart";

/// The hero of the diabetes section: how long until the next purchase and from when the pharmacy allows it.
class NextPurchaseCard extends StatelessWidget {
  const NextPurchaseCard({required this.next, required this.onRecord, required this.onHistory, super.key});

  /// The supply bought next, or null when no purchase has been recorded yet.
  final Medicine? next;

  /// Null while there is nothing to record a purchase of.
  final VoidCallback? onRecord;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final (background, foreground, _) = ModuleTone.medicine.colors(context.appColors);
    final next = this.next;
    final day = next?.nextPurchaseOn == null ? null : readDay(next!.nextPurchaseOn!);
    final earliest = next?.earliestPurchaseOn == null ? null : readDay(next!.earliestPurchaseOn!);
    final String headline;
    final String detail;
    if (next == null || day == null) {
      headline = t.medicine.next.noneTitle;
      detail = t.medicine.next.noneHint;
    } else {
      headline = t.common.inDays(n: daysFromToday(day));
      detail = earliest != null && earliest.isBefore(day)
          ? t.medicine.next.detailEarliest(name: next.name, day: formatDay(day), earliest: formatDay(earliest))
          : t.medicine.next.detail(name: next.name, day: formatDay(day));
    }
    return AppCard(
      color: background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.medicine.next.title, style: context.typo.bodyStrong.copyWith(color: foreground)),
          const Gap(AppSpacing.xs),
          Text(headline, style: context.typo.screenTitle.copyWith(color: foreground)),
          const Gap(AppSpacing.xs),
          Text(detail, style: context.typo.body.copyWith(color: foreground)),
          const Gap(AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppButton(label: t.medicine.next.record, size: AppButtonSize.small, onPressed: onRecord),
              AppButton(
                label: t.medicine.next.history,
                size: AppButtonSize.small,
                variant: AppButtonVariant.outlined,
                onPressed: onHistory,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
