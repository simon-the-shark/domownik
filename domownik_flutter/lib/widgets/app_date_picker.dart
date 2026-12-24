import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../i18n/strings.g.dart";
import "../theme/app_icons.dart";
import "../theme/theme_context.dart";
import "../utils/dates.dart";
import "app_icon_button.dart";
import "app_sheet.dart";
import "pressable.dart";

/// Picks a day in a sheet with our own month grid (no Material date picker). Null when dismissed.
Future<DateTime?> showAppDatePicker(BuildContext context, {required DateTime initial}) => showAppSheet<DateTime>(
  context,
  title: context.t.common.dates.pickDate,
  builder: (sheet) => AppMonthGrid(selected: initial, onSelected: (day) => Navigator.of(sheet).pop(day)),
);

/// A month of days, Monday first, with arrows to move between months. Today is outlined, [selected] is cobalt.
/// Tapping the month name switches to a year of months, where the arrows move by years. The grid always has six
/// weeks, so moving between months never changes the sheet's height.
class AppMonthGrid extends HookWidget {
  const AppMonthGrid({required this.selected, required this.onSelected, super.key});

  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final d = context.t.common.dates;
    final c = context.appColors;
    final month = useState(DateTime(selected.year, selected.month));
    final pickingMonth = useState(false);

    void shift(int months) => month.value = DateTime(month.value.year, month.value.month + months);
    final step = pickingMonth.value ? DateTime.monthsPerYear : 1;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            AppIconButton(
              icon: AppIcons.caretLeft,
              tooltip: pickingMonth.value ? d.previousYear : d.previousMonth,
              onPressed: () => shift(-step),
            ),
            Expanded(
              child: Center(
                child: Pressable(
                  onTap: () => pickingMonth.value = !pickingMonth.value,
                  shape: const StadiumBorder(),
                  semanticLabel: d.pickMonth,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: AppSizes.tap),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          pickingMonth.value ? "${month.value.year}" : formatMonthYear(month.value),
                          style: context.typo.section,
                        ),
                        const Gap(AppSpacing.xs),
                        Icon(
                          pickingMonth.value ? AppIcons.caretUp : AppIcons.caretDown,
                          size: AppSizes.iconSmall,
                          color: c.inkMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            AppIconButton(
              icon: AppIcons.caretRight,
              tooltip: pickingMonth.value ? d.nextYear : d.nextMonth,
              onPressed: () => shift(step),
            ),
          ],
        ),
        const Gap(AppSpacing.sm),
        Stack(
          children: [
            Visibility(
              visible: !pickingMonth.value,
              maintainState: true,
              maintainAnimation: true,
              maintainSize: true,
              child: _Days(month: month.value, selected: selected, onSelected: onSelected),
            ),
            if (pickingMonth.value)
              Positioned.fill(
                child: _Months(
                  year: month.value.year,
                  selected: selected,
                  onPicked: (picked) {
                    month.value = picked;
                    pickingMonth.value = false;
                  },
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Six weeks fit every month (a 31-day month starting on Sunday spans six).
const _weeksShown = 6;
const _monthColumns = 3;

/// The weekday names and six weeks of [month].
class _Days extends StatelessWidget {
  const _Days({required this.month, required this.selected, required this.onSelected});

  final DateTime month;
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final d = context.t.common.dates;
    final c = context.appColors;
    final first = startOfWeek(month);
    final now = today();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            for (final name in d.weekdaysShort)
              Expanded(
                child: Text(
                  name,
                  style: context.typo.caption.copyWith(color: c.inkMuted),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
        const Gap(AppSpacing.xs),
        for (var row = 0; row < _weeksShown; row++)
          Row(
            children: [
              for (var column = 0; column < DateTime.daysPerWeek; column++)
                Expanded(
                  child: switch (DateTime(first.year, first.month, first.day + row * DateTime.daysPerWeek + column)) {
                    final day when day.month != month.month => const SizedBox(height: AppSizes.tap),
                    final day => _Day(
                      day: day,
                      selected: isSameDay(day, selected),
                      today: isSameDay(day, now),
                      onTap: () => onSelected(day),
                    ),
                  },
                ),
            ],
          ),
      ],
    );
  }
}

/// The twelve months of [year], three in a row; picking one goes back to its days.
class _Months extends StatelessWidget {
  const _Months({required this.year, required this.selected, required this.onPicked});

  final int year;
  final DateTime selected;
  final ValueChanged<DateTime> onPicked;

  @override
  Widget build(BuildContext context) {
    final names = context.t.common.dates.months;
    final now = today();
    return Column(
      children: [
        for (var row = 0; row < DateTime.monthsPerYear ~/ _monthColumns; row++)
          Expanded(
            child: Row(
              children: [
                for (var column = 0; column < _monthColumns; column++)
                  if (DateTime(year, row * _monthColumns + column + 1) case final month)
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                          child: SizedBox(
                            height: AppSizes.tap,
                            child: Pressable(
                              onTap: () => onPicked(month),
                              shape: const StadiumBorder(),
                              semanticLabel: formatMonthYear(month),
                              child: _MonthCell(
                                label: names[month.month - 1],
                                selected: month.year == selected.year && month.month == selected.month,
                                current: month.year == now.year && month.month == now.month,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
              ],
            ),
          ),
      ],
    );
  }
}

class _MonthCell extends StatelessWidget {
  const _MonthCell({required this.label, required this.selected, required this.current});

  final String label;
  final bool selected;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      selected: selected,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: StadiumBorder(side: current && !selected ? BorderSide(color: colors.cobalt) : BorderSide.none),
          color: selected ? colors.cobalt : null,
        ),
        child: Center(
          child: ExcludeSemantics(
            child: Text(
              label,
              style: context.typo.body.copyWith(color: selected ? colors.onCobalt : colors.ink),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.selected, required this.today, required this.onTap});

  final DateTime day;
  final bool selected;
  final bool today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final shape = CircleBorder(side: today && !selected ? BorderSide(color: c.cobalt) : BorderSide.none);
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        shape: const CircleBorder(),
        semanticLabel: formatDay(day),
        child: SizedBox(
          height: AppSizes.tap,
          child: Center(
            child: SizedBox.square(
              dimension: AppSizes.tap - AppSpacing.xs,
              child: DecoratedBox(
                decoration: ShapeDecoration(shape: shape, color: selected ? c.cobalt : null),
                child: Center(
                  child: ExcludeSemantics(
                    child: Text("${day.day}", style: context.typo.body.copyWith(color: selected ? c.onCobalt : c.ink)),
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
