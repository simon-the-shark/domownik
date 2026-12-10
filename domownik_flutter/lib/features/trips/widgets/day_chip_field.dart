import "dart:async";

import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_date_picker.dart";

/// A label and a chip with the day; tapping it opens the date picker. Without [onChanged] the day is only shown.
class DayChipField extends StatelessWidget {
  const DayChipField({required this.label, required this.day, required this.onChanged, super.key});

  final String label;
  final DateTime day;
  final ValueChanged<DateTime>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.typo.secondary),
        const Gap(AppSpacing.xs),
        AppChip(
          label: formatDay(day),
          icon: AppIcons.calendarBlank,
          selected: onChanged != null,
          onTap: onChanged == null
              ? () {}
              : () => unawaited(
                  showAppDatePicker(context, initial: day).then((picked) {
                    if (picked != null) onChanged(picked);
                  }),
                ),
        ),
      ],
    );
  }
}
