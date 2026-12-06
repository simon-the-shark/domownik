import "dart:async";

import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_date_picker.dart";

/// A label and a chip showing the day; tapping opens the date picker. With [onClear], the day is optional.
class DateField extends StatelessWidget {
  const DateField({required this.label, required this.day, required this.onChanged, this.onClear, super.key});

  final String label;
  final DateTime? day;
  final ValueChanged<DateTime> onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final d = context.t.common.dates;
    final day = this.day;
    final onClear = this.onClear;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.typo.secondary),
        const Gap(AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            AppChip(
              label: day == null ? d.noDate : formatRelativeDay(day),
              icon: AppIcons.calendarBlank,
              selected: day != null,
              onTap: () => unawaited(
                showAppDatePicker(context, initial: day ?? today()).then((picked) {
                  if (picked != null) onChanged(picked);
                }),
              ),
            ),
            if (day != null && onClear != null) AppChip(label: d.clear, selected: false, onTap: onClear),
          ],
        ),
      ],
    );
  }
}
