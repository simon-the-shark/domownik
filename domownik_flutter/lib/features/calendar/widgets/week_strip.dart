import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/calendar_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/pressable.dart";

/// Monday–Sunday of the selected day's week, with arrows to the previous/next week and a dot under busy days.
class WeekStrip extends StatelessWidget {
  const WeekStrip({required this.selected, required this.busyDays, required this.onSelect, super.key});

  final DateTime selected;

  /// Days with at least one event or task.
  final Set<DateTime> busyDays;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final c = context.appColors;
    final monday = startOfWeek(selected);
    final now = today();
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: CalendarConfig.maxGridTextScale,
      child: Row(
        children: [
          AppIconButton(
            icon: AppIcons.caretLeft,
            tooltip: t.calendar.previousWeek,
            onPressed: () => onSelect(DateTime(selected.year, selected.month, selected.day - DateTime.daysPerWeek)),
          ),
          for (var index = 0; index < DateTime.daysPerWeek; index++)
            Expanded(
              child: switch (DateTime(monday.year, monday.month, monday.day + index)) {
                final day => Semantics(
                  selected: isSameDay(day, selected),
                  child: Pressable(
                    onTap: () => onSelect(day),
                    shape: AppShapes.rounded(AppRadius.md),
                    semanticLabel: [formatDay(day), if (busyDays.contains(day)) t.calendar.hasEntries].join(", "),
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: AppShapes.rounded(
                          AppRadius.md,
                          side: isSameDay(day, now) && !isSameDay(day, selected)
                              ? BorderSide(color: c.cobalt)
                              : BorderSide.none,
                        ),
                        color: isSameDay(day, selected) ? c.cobalt : null,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        child: Column(
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                t.common.dates.weekdaysShort[index],
                                style: context.typo.caption.copyWith(
                                  color: isSameDay(day, selected) ? c.onCobalt : c.inkMuted,
                                ),
                              ),
                            ),
                            const Gap(AppSpacing.xxs),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                "${day.day}",
                                style: context.typo.bodyStrong.copyWith(
                                  color: isSameDay(day, selected) ? c.onCobalt : c.ink,
                                ),
                              ),
                            ),
                            const Gap(AppSpacing.xxs),
                            SizedBox.square(
                              dimension: AppSizes.personDot / 2,
                              child: busyDays.contains(day)
                                  ? DecoratedBox(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isSameDay(day, selected) ? c.onCobalt : c.cobalt,
                                      ),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              },
            ),
          AppIconButton(
            icon: AppIcons.caretRight,
            tooltip: t.calendar.nextWeek,
            onPressed: () => onSelect(DateTime(selected.year, selected.month, selected.day + DateTime.daysPerWeek)),
          ),
        ],
      ),
    );
  }
}
