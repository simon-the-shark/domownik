import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/format_ratio.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "ratio_stepper.dart";

/// How one category is split: like the household, or its own ratio. [onSave] gets null for "like the household".
class CategoryRatioSheet extends HookWidget {
  const CategoryRatioSheet({
    required this.exception,
    required this.householdRatioA,
    required this.nameA,
    required this.nameB,
    required this.onSave,
    super.key,
  });

  /// The category's current exception, if any.
  final int? exception;
  final int householdRatioA;
  final String nameA;
  final String nameB;
  final ValueChanged<int?> onSave;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses.ratios;
    final own = useState(exception != null);
    final ratio = useState(exception ?? householdRatioA);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            AppChip(
              label: t.likeHousehold(ratio: formatRatio(householdRatioA)),
              icon: AppIcons.house,
              selected: !own.value,
              onTap: () => own.value = false,
            ),
            AppChip(label: t.ownRatio, icon: AppIcons.scales, selected: own.value, onTap: () => own.value = true),
          ],
        ),
        if (own.value) ...[
          const Gap(AppSpacing.sm),
          RatioStepper(ratioA: ratio.value, nameA: nameA, nameB: nameB, onChanged: (value) => ratio.value = value),
        ],
        const Gap(AppSpacing.sm),
        Text(t.newOnly, style: context.typo.secondary),
        const Gap(AppSpacing.lg),
        AppButton(
          label: context.t.common.save,
          expand: true,
          onPressed: () {
            onSave(own.value ? ratio.value : null);
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}
