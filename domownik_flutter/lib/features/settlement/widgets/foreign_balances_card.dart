import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_card.dart";

/// Balances of expenses kept in a foreign currency: outside the złoty settlement, one transfer per currency.
class ForeignBalancesCard extends StatelessWidget {
  const ForeignBalancesCard({required this.balancesA, required this.household, super.key});

  /// Positive: B owes A, per currency.
  final Map<String, int> balancesA;
  final HouseholdState? household;

  @override
  Widget build(BuildContext context) {
    final t = context.t.settlement.foreign;
    final c = context.appColors;
    final (:a, :b) = household.settlerNames;
    return AppCard(
      color: c.cobaltSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.title, style: context.typo.bodyStrong.copyWith(color: c.onCobaltSoft)),
          const Gap(AppSpacing.xs),
          for (final MapEntry(key: currency, value: balance) in balancesA.entries)
            Text(
              t.transfer(
                from: balance >= 0 ? b : a,
                to: balance >= 0 ? a : b,
                amount: formatMoney(balance.abs(), currency: currency),
              ),
              style: context.typo.amount.copyWith(color: c.cobalt),
            ),
          const Gap(AppSpacing.xs),
          Text(t.hint, style: context.typo.secondary.copyWith(color: c.onCobaltSoft)),
        ],
      ),
    );
  }
}
