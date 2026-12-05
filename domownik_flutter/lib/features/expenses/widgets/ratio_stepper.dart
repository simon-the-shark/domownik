import "package:flutter/widgets.dart";

import "../../../config/household_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_icon_button.dart";

/// Person A's share in 5 % steps: "Szymon: 60% · Ola: 40%" between minus and plus.
class RatioStepper extends StatelessWidget {
  const RatioStepper({
    required this.ratioA,
    required this.nameA,
    required this.nameB,
    required this.onChanged,
    super.key,
  });

  /// Basis points.
  final int ratioA;
  final String nameA;
  final String nameB;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses.edit;
    final percentA = (ratioA * 100 / HouseholdConfig.ratioScale).round();
    void step(int delta) => onChanged((ratioA + delta).clamp(0, HouseholdConfig.ratioScale));
    return Row(
      children: [
        AppIconButton(
          icon: AppIcons.minus,
          tooltip: t.less(name: nameA),
          onPressed: () => step(-HouseholdConfig.ratioStep),
        ),
        Expanded(
          child: Text(
            "${t.customShare(name: nameA, percent: percentA)} · ${t.customShare(name: nameB, percent: 100 - percentA)}",
            style: context.typo.bodyStrong,
            textAlign: TextAlign.center,
          ),
        ),
        AppIconButton(
          icon: AppIcons.plus,
          tooltip: t.more(name: nameA),
          onPressed: () => step(HouseholdConfig.ratioStep),
        ),
      ],
    );
  }
}
