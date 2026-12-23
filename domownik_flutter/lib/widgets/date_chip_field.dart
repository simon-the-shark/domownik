import "dart:async";

import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../i18n/strings.g.dart";
import "../theme/app_icons.dart";
import "../theme/theme_context.dart";
import "../utils/dates.dart";
import "app_chip.dart";
import "app_date_picker.dart";
import "app_icon_button.dart";

/// A label and a chip with the day; tapping it opens the date picker. With [onClear] the day may be left empty, without
/// [onChanged] it is only shown.
class DateChipField extends StatelessWidget {
  const DateChipField({
    required this.label,
    required this.day,
    required this.onChanged,
    this.onClear,
    this.relative = false,
    super.key,
  });

  final String label;
  final DateTime? day;
  final ValueChanged<DateTime>? onChanged;
  final VoidCallback? onClear;

  /// "Dzisiaj", "jutro" for the days near today.
  final bool relative;

  @override
  Widget build(BuildContext context) {
    final t = context.t.common.dates;
    final (day, onChanged, onClear) = (this.day, this.onChanged, this.onClear);

    Future<void> pick() async {
      final picked = await showAppDatePicker(context, initial: day ?? today());
      if (picked != null) onChanged?.call(picked);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.typo.secondary),
        const Gap(AppSpacing.xs),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: AppChip(
                label: switch (day) {
                  null => t.noDate,
                  final day => relative ? formatRelativeDay(day) : formatDay(day),
                },
                icon: AppIcons.calendarBlank,
                selected: day != null && onChanged != null,
                onTap: onChanged == null ? () {} : () => unawaited(pick()),
              ),
            ),
            if (day != null && onClear != null) AppIconButton(icon: AppIcons.x, tooltip: t.clear, onPressed: onClear),
          ],
        ),
      ],
    );
  }
}
