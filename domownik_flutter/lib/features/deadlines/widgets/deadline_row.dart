import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/deadline_category_info.dart";
import "../../../models/household_state.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/deadline_labels.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/module_tone.dart";
import "../../../widgets/status_badge.dart";
import "../utils/deadline_repeat_name.dart";

/// A deadline on the timeline: date block in mustard, title, category · repeat · whose, and how soon.
class DeadlineRow extends StatelessWidget {
  const DeadlineRow({
    required this.deadline,
    required this.household,
    required this.onTap,
    required this.onDone,
    this.category,
    super.key,
  });

  /// Null while the categories load: the built-in one is shown.
  final DeadlineCategoryInfo? category;

  final Deadline deadline;
  final HouseholdState? household;
  final VoidCallback onTap;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final c = context.appColors;
    final day = readDay(deadline.dueOn);
    final days = daysFromToday(day);
    final (background, foreground, _) = ModuleTone.deadlines.colors(c);
    final whose = household?.memberById(deadline.memberId)?.name ?? t.common.shared;
    final categoryName = category?.name ?? deadlineTypeName(deadline.type);
    final detail = [
      if (deadline.title != categoryName) categoryName,
      deadlineRepeatName(deadline.repeat),
      whose,
      ?deadline.notes,
    ].join(" · ");
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      semanticLabel: "${deadline.title}, ${formatDay(day)}",
      child: Row(
        children: [
          SizedBox(
            width: AppSizes.tap + AppSpacing.sm,
            child: DecoratedBox(
              decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadius.sm)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      Text("${day.day}", style: context.typo.title.copyWith(color: foreground)),
                      Text(
                        t.common.dates.monthsOf[day.month - 1].substring(0, _monthAbbreviation),
                        style: context.typo.caption.copyWith(color: foreground),
                      ),
                      if (day.year != today().year)
                        Text("${day.year}", style: context.typo.caption.copyWith(color: foreground)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Gap(AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      deadlineIcon(category?.icon ?? deadlineTypeIconKey(deadline.type)),
                      size: AppSizes.iconSmall,
                      color: c.inkMuted,
                    ),
                    const Gap(AppSpacing.xs),
                    Expanded(child: Text(deadline.title, style: context.typo.bodyStrong)),
                  ],
                ),
                Text(detail, style: context.typo.secondary, maxLines: 2, overflow: TextOverflow.ellipsis),
                if (days <= deadlineWarningDays) ...[
                  const Gap(AppSpacing.xs),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      StatusBadge(
                        label: days < 0 ? t.deadlines.overdue : t.common.inDays(n: days),
                        tone: days < 0 ? StatusTone.danger : StatusTone.warning,
                      ),
                      AppButton(
                        label: t.deadlines.done,
                        size: AppButtonSize.small,
                        variant: AppButtonVariant.soft,
                        onPressed: onDone,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _monthAbbreviation = 3;
