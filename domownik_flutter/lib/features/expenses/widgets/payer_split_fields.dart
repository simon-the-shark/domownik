import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/format_ratio.dart";
import "../../../widgets/app_chip.dart";
import "ratio_stepper.dart";

/// Who paid and how the expense is split; with "Inaczej", a stepper for person A's share or [custom].
class PayerSplitFields extends StatelessWidget {
  const PayerSplitFields({
    required this.household,
    required this.payer,
    required this.split,
    required this.customRatioA,
    required this.householdRatioA,
    required this.onPayer,
    required this.onSplit,
    required this.onCustomRatioA,
    this.allowItems = false,
    this.custom,
    super.key,
  });

  final HouseholdState? household;

  /// Member who paid; null for the joint account.
  final UuidValue? payer;
  final SplitKind split;
  final int customRatioA;

  /// Person A's share for "Wspólne": the household ratio or the category's exception (see `ratioFor`).
  final int householdRatioA;
  final ValueChanged<UuidValue?> onPayer;
  final ValueChanged<SplitKind> onSplit;
  final ValueChanged<int> onCustomRatioA;

  /// Offers "Po pozycjach" (a receipt in the editor; recurring charges have no lines).
  final bool allowItems;

  /// Shown for "Inaczej" instead of the stepper (an expense can also be split by typed amounts).
  final Widget? custom;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses.edit;
    final (a: nameA, b: nameB) = household.settlerNames;
    final hasB = household?.memberBySlot(MemberSlot.b) != null;
    // Someone who left can't pay any more, but stays on what they paid.
    final payers = [
      for (final slot in MemberSlot.values)
        if (household?.settlerBySlot(slot) case final member? when member.leftAt == null || member.id == payer) member,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.payerLabel, style: context.typo.secondary),
        const Gap(AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final member in payers)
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
              (SplitKind.household, t.splitShared(ratio: formatRatio(householdRatioA))),
              (SplitKind.onlyA, t.splitOnly(name: nameA)),
              if (hasB) (SplitKind.onlyB, t.splitOnly(name: nameB)),
              (SplitKind.custom, t.splitCustom),
              if (allowItems) (SplitKind.items, t.splitItems),
            ])
              AppChip(label: label, selected: split == kind, onTap: () => onSplit(kind)),
          ],
        ),
        if (split == SplitKind.custom) ...[
          const Gap(AppSpacing.sm),
          custom ?? RatioStepper(ratioA: customRatioA, nameA: nameA, nameB: nameB, onChanged: onCustomRatioA),
        ],
      ],
    );
  }
}
