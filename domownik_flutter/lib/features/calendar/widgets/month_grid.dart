import "package:flutter/widgets.dart";

import "../../../config/calendar_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/pressable.dart";
import "../models/agenda_entry.dart";
import "../utils/entry_style.dart";
import "../utils/month.dart";

/// The selected day's month as a grid of weeks, each day with the first few of its entries in their colours (like a
/// wall calendar). Arrows or a horizontal fling flip the month; tapping a day selects it.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    required this.selected,
    required this.entriesOf,
    required this.household,
    required this.onSelect,
    super.key,
  });

  final DateTime selected;

  /// What happens on a day, in agenda order.
  final List<AgendaEntry> Function(DateTime day) entriesOf;
  final HouseholdState? household;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final c = context.appColors;
    final days = monthGridDays(selected);
    void flip(int months) => onSelect(addMonths(selected, months));
    return GestureDetector(
      onHorizontalDragEnd: (details) => switch (details.primaryVelocity ?? 0) {
        final velocity when velocity > CalendarConfig.monthSwipeVelocity => flip(-1),
        final velocity when velocity < -CalendarConfig.monthSwipeVelocity => flip(1),
        _ => null,
      },
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: CalendarConfig.maxGridTextScale,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppIconButton(
                  icon: AppIcons.caretLeft,
                  tooltip: t.common.dates.previousMonth,
                  onPressed: () => flip(-1),
                ),
                Expanded(
                  child: Text(formatMonthYear(selected), style: context.typo.section, textAlign: TextAlign.center),
                ),
                AppIconButton(icon: AppIcons.caretRight, tooltip: t.common.dates.nextMonth, onPressed: () => flip(1)),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: [
                  for (final weekday in t.common.dates.weekdaysShort)
                    Expanded(
                      child: Text(
                        weekday,
                        style: context.typo.caption.copyWith(color: c.inkMuted),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ),
                ],
              ),
            ),
            for (var week = 0; week < days.length; week += DateTime.daysPerWeek)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: c.line)),
                ),
                child: Row(
                  children: [
                    for (final day in days.sublist(week, week + DateTime.daysPerWeek))
                      Expanded(
                        child: _DayCell(
                          day: day,
                          entries: entriesOf(day),
                          household: household,
                          selected: isSameDay(day, selected),
                          inMonth: day.month == selected.month,
                          onTap: () => onSelect(day),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.entries,
    required this.household,
    required this.selected,
    required this.inMonth,
    required this.onTap,
  });

  final DateTime day;
  final List<AgendaEntry> entries;
  final HouseholdState? household;
  final bool selected;
  final bool inMonth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final isToday = isSameDay(day, today());
    // When there are more entries than lines, the last line says how many are left.
    final shown = entries.length > CalendarConfig.monthCellEntries
        ? entries.take(CalendarConfig.monthCellEntries - 1).toList()
        : entries;
    final hidden = entries.length - shown.length;
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        shape: AppShapes.rounded(AppRadius.xs),
        semanticLabel: [
          formatDay(day),
          if (entries.isNotEmpty) context.t.calendar.month.entries(n: entries.length),
        ].join(", "),
        child: DecoratedBox(
          decoration: ShapeDecoration(shape: AppShapes.rounded(AppRadius.xs), color: selected ? c.cobaltSoft : null),
          child: SizedBox(
            height: CalendarConfig.monthCellHeight,
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                maxHeight: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: DecoratedBox(
                          decoration: BoxDecoration(shape: BoxShape.circle, color: isToday ? c.cobalt : null),
                          child: SizedBox.square(
                            dimension: AppSizes.avatar,
                            child: Center(
                              child: Text(
                                "${day.day}",
                                style: context.typo.caption.copyWith(
                                  color: isToday
                                      ? c.onCobalt
                                      : inMonth
                                      ? c.ink
                                      : c.inkMuted,
                                  fontWeight: isToday || selected ? FontWeight.w700 : null,
                                ),
                                maxLines: 1,
                                softWrap: false,
                              ),
                            ),
                          ),
                        ),
                      ),
                      for (final entry in shown) _EntryChip(entry: entry, household: household),
                      if (hidden > 0)
                        Text(
                          context.t.calendar.month.more(n: hidden),
                          style: context.typo.caption.copyWith(color: c.inkMuted),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One entry in a day of the month: its name on its colour, cut to the cell.
class _EntryChip extends StatelessWidget {
  const _EntryChip({required this.entry, required this.household});

  final AgendaEntry entry;
  final HouseholdState? household;

  @override
  Widget build(BuildContext context) {
    final (:background, :foreground) = entryColors(entry, household, context.appColors);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxs),
      child: DecoratedBox(
        decoration: ShapeDecoration(shape: AppShapes.rounded(AppRadius.xs), color: background),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
          child: Text(
            entryTitle(entry),
            style: context.typo.caption.copyWith(color: foreground),
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
          ),
        ),
      ),
    );
  }
}
