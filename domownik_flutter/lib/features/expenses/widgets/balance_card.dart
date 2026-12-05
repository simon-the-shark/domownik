import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_card.dart";

/// The month's balance so far: who transfers how much to whom; the joint account is listed apart.
class BalanceCard extends StatelessWidget {
  const BalanceCard({
    required this.balanceA,
    required this.joint,
    required this.household,
    required this.onTap,
    super.key,
  });

  /// Positive: B owes A (see `balanceA`).
  final int balanceA;

  /// Spent from the joint account this month.
  final int joint;
  final HouseholdState? household;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses.balance;
    final c = context.appColors;
    final a = household?.memberBySlot(MemberSlot.a)?.name ?? "A";
    final b = household?.memberBySlot(MemberSlot.b)?.name ?? "B";
    final (from, to) = balanceA >= 0 ? (b, a) : (a, b);
    final line = balanceA == 0 ? t.settled : t.transfer(from: from, to: to);
    return AppCard(
      color: c.cobaltSoft,
      onTap: onTap,
      semanticLabel: "${t.title}: ${formatMoney(balanceA.abs())}, $line",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.title, style: context.typo.bodyStrong.copyWith(color: c.onCobaltSoft)),
          const Gap(AppSpacing.xs),
          Text(formatMoney(balanceA.abs()), style: context.typo.amount.copyWith(color: c.cobalt)),
          Text(line, style: context.typo.body.copyWith(color: c.onCobaltSoft)),
          if (joint > 0)
            Text(
              t.joint(amount: formatMoney(joint)),
              style: context.typo.secondary.copyWith(color: c.onCobaltSoft),
            ),
        ],
      ),
    );
  }
}
