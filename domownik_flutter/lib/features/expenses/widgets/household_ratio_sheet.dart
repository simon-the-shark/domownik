import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";

import "../../../config/expenses_config.dart";
import "../../../config/household_config.dart";
import "../../../config/spacing_config.dart";
import "../../../hooks/use_save.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/format_ratio.dart";
import "../../../utils/month_key.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_icon_button.dart";
import "ratio_stepper.dart";

/// A new household ratio and the month it applies from.
class HouseholdRatioSheet extends HookWidget {
  const HouseholdRatioSheet({
    required this.ratioA,
    required this.firstMonth,
    required this.nameA,
    required this.nameB,
    required this.onSave,
    super.key,
  });

  /// The ratio of this month.
  final int ratioA;

  /// Nothing to split before it; null when unknown.
  final String? firstMonth;
  final String nameA;
  final String nameB;
  final Future<void> Function(int ratioA, String fromMonth) onSave;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses.ratios;
    final current = monthKey(today());
    final last = shiftMonth(current, ExpensesConfig.ratioMonthsAhead);
    final ratio = useState(ratioA);
    final month = useState(current);
    final save = useSave(() async {
      await onSave(ratio.value, month.value);
      if (context.mounted) Navigator.of(context).pop();
    });
    // Month keys sort as strings.
    final hasPrevious = month.value.compareTo(firstMonth ?? current) > 0;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          RatioStepper(ratioA: ratio.value, nameA: nameA, nameB: nameB, onChanged: (value) => ratio.value = value),
          const Gap(AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final preset in HouseholdConfig.ratioPresets)
                AppChip(label: formatRatio(preset), selected: preset == ratio.value, onTap: () => ratio.value = preset),
            ],
          ),
          const Gap(AppSpacing.lg),
          Text(t.fromMonthLabel, style: context.typo.secondary),
          Row(
            children: [
              AppIconButton(
                icon: AppIcons.caretLeft,
                tooltip: context.t.common.dates.previousMonth,
                onPressed: hasPrevious ? () => month.value = shiftMonth(month.value, -1) : null,
              ),
              Expanded(
                child: Text(
                  formatMonthYear(monthStart(month.value)),
                  textAlign: TextAlign.center,
                  style: context.typo.bodyStrong,
                ),
              ),
              AppIconButton(
                icon: AppIcons.caretRight,
                tooltip: context.t.common.dates.nextMonth,
                onPressed: month.value.compareTo(last) < 0 ? () => month.value = shiftMonth(month.value, 1) : null,
              ),
            ],
          ),
          const Gap(AppSpacing.sm),
          Text(t.fromMonthHint, style: context.typo.secondary),
          const Gap(AppSpacing.lg),
          AppButton(label: context.t.common.save, expand: true, onPressed: save),
        ],
      ),
    );
  }
}
