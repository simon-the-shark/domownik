import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/month_key.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_icon_button.dart";

/// Picks a range of months to export; pops with `(from, to)`.
class MonthRangeSheet extends HookWidget {
  const MonthRangeSheet({required this.initial, this.firstMonth, super.key});

  /// The month shown on the settlement screen; the range starts as its year so far.
  final String initial;

  /// The household's first month; the range can't start before it.
  final String? firstMonth;

  @override
  Widget build(BuildContext context) {
    final t = context.t.settlement.export;
    final first = firstMonth;
    final yearStart = "${initial.substring(0, 4)}-01";
    final from = useState(first != null && first.compareTo(yearStart) > 0 ? first : yearStart);
    final to = useState(initial);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MonthRow(label: t.from, month: from.value, firstMonth: first, onChanged: (value) => from.value = value),
        _MonthRow(label: t.to, month: to.value, firstMonth: first, onChanged: (value) => to.value = value),
        const Gap(AppSpacing.lg),
        AppButton(
          label: t.create,
          icon: AppIcons.export,
          onPressed: () => Navigator.of(context).pop((from: from.value, to: to.value)),
        ),
      ],
    );
  }
}

class _MonthRow extends StatelessWidget {
  const _MonthRow({required this.label, required this.month, required this.firstMonth, required this.onChanged});

  final String label;
  final String month;
  final String? firstMonth;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.t.common.dates;
    final first = firstMonth;
    final hasPrevious = first == null || month.compareTo(first) > 0;
    return Row(
      children: [
        Expanded(child: Text(label, style: context.typo.body)),
        AppIconButton(
          icon: AppIcons.caretLeft,
          tooltip: t.previousMonth,
          onPressed: hasPrevious ? () => onChanged(shiftMonth(month, -1)) : null,
        ),
        Expanded(
          flex: 2,
          child: Text(formatMonthYear(monthStart(month)), style: context.typo.bodyStrong, textAlign: TextAlign.center),
        ),
        AppIconButton(
          icon: AppIcons.caretRight,
          tooltip: t.nextMonth,
          onPressed: () => onChanged(shiftMonth(month, 1)),
        ),
      ],
    );
  }
}
