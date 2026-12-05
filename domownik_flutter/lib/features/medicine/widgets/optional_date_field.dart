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
import "../../../widgets/app_icon_button.dart";

/// A labelled date that may be left empty: a chip opens the month grid, the cross clears it.
class OptionalDateField extends StatelessWidget {
  const OptionalDateField({required this.label, required this.value, required this.onChanged, super.key});

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    final dates = context.t.common.dates;
    final value = this.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.typo.secondary),
        const Gap(AppSpacing.xs),
        Row(
          children: [
            Flexible(
              child: AppChip(
                label: value == null ? dates.noDate : formatDay(value),
                icon: AppIcons.calendarBlank,
                selected: value != null,
                onTap: () => unawaited(
                  showAppDatePicker(context, initial: value ?? today()).then((day) {
                    if (day != null) onChanged(day);
                  }),
                ),
              ),
            ),
            if (value != null) AppIconButton(icon: AppIcons.x, tooltip: dates.clear, onPressed: () => onChanged(null)),
          ],
        ),
      ],
    );
  }
}
