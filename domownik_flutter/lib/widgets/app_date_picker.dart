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
class AppMonthGrid extends HookWidget {
  const AppMonthGrid({required this.selected, required this.onSelected, super.key});

  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final d = context.t.common.dates;
    final c = context.appColors;
    final month = useState(DateTime(selected.year, selected.month));
    final first = startOfWeek(month.value);
    final days = DateTime(month.value.year, month.value.month + 1, 0).day;
    final cells = month.value.difference(first).inDays + days;
    final rows = (cells / DateTime.daysPerWeek).ceil();
    final now = today();

    void shift(int months) => month.value = DateTime(month.value.year, month.value.month + months);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            AppIconButton(icon: AppIcons.caretLeft, tooltip: d.previousMonth, onPressed: () => shift(-1)),
            Expanded(
              child: Text(formatMonthYear(month.value), style: context.typo.section, textAlign: TextAlign.center),
            ),
            AppIconButton(icon: AppIcons.caretRight, tooltip: d.nextMonth, onPressed: () => shift(1)),
          ],
        ),
        const Gap(AppSpacing.sm),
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
        for (var row = 0; row < rows; row++)
          Row(
            children: [
              for (var column = 0; column < DateTime.daysPerWeek; column++)
                Expanded(
                  child: switch (DateTime(first.year, first.month, first.day + row * DateTime.daysPerWeek + column)) {
                    final day when day.month != month.value.month => const SizedBox(height: AppSizes.tap),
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
                  child: Text("${day.day}", style: context.typo.body.copyWith(color: selected ? c.onCobalt : c.ink)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
