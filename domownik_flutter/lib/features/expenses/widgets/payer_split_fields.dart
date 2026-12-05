import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/household_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/format_ratio.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_icon_button.dart";

/// Who paid and how the expense is split; with "Inaczej", a stepper for person A's share.
class PayerSplitFields extends StatelessWidget {
  const PayerSplitFields({
    required this.household,
    required this.payer,
    required this.split,
    required this.customRatioA,
    required this.onPayer,
    required this.onSplit,
    required this.onCustomRatioA,
    super.key,
  });

  final HouseholdState? household;

  /// Member who paid; null for the joint account.
  final UuidValue? payer;
  final SplitKind split;
  final int customRatioA;
  final ValueChanged<UuidValue?> onPayer;
  final ValueChanged<SplitKind> onSplit;
  final ValueChanged<int> onCustomRatioA;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses.edit;
    final a = household?.memberBySlot(MemberSlot.a);
    final b = household?.memberBySlot(MemberSlot.b);
    final nameA = a?.name ?? "A";
    final nameB = b?.name ?? "B";
    final percentA = (customRatioA * 100 / HouseholdConfig.ratioScale).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.payerLabel, style: context.typo.secondary),
        const Gap(AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final member in [?a, ?b])
              AppChip(label: member.name, selected: payer == member.id, onTap: () => onPayer(member.id)),
            AppChip(label: t.joint, icon: AppIcons.bank, selected: payer == null, onTap: () => onPayer(null)),
          ],
        ),
        const Gap(AppSpacing.md),
        Text(t.splitLabel, style: context.typo.secondary),
        const Gap(AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final (kind, label) in [
              (
                SplitKind.household,
                t.splitShared(ratio: formatRatio(household?.ratioA ?? HouseholdConfig.defaultRatioA)),
              ),
              (SplitKind.onlyA, t.splitOnly(name: nameA)),
              if (b != null) (SplitKind.onlyB, t.splitOnly(name: nameB)),
              (SplitKind.custom, t.splitCustom),
            ])
              AppChip(label: label, selected: split == kind, onTap: () => onSplit(kind)),
          ],
        ),
        if (split == SplitKind.custom) ...[
          const Gap(AppSpacing.sm),
          Row(
            children: [
              AppIconButton(
                icon: AppIcons.minus,
                tooltip: t.less(name: nameA),
                onPressed: () =>
                    onCustomRatioA((customRatioA - HouseholdConfig.ratioStep).clamp(0, HouseholdConfig.ratioScale)),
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
                onPressed: () =>
                    onCustomRatioA((customRatioA + HouseholdConfig.ratioStep).clamp(0, HouseholdConfig.ratioScale)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
