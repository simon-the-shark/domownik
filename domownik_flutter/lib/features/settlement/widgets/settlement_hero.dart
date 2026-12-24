import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/money.dart";
import "../../../widgets/amount_text.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/status_badge.dart";

class SettlementHero extends StatelessWidget {
  const SettlementHero({required this.balanceA, required this.household, required this.settlement, super.key});

  final int balanceA;
  final HouseholdState? household;
  final Settlement? settlement;

  @override
  Widget build(BuildContext context) {
    final t = context.t.settlement;
    final c = context.appColors;
    final (:a, :b) = household.settlerNames;
    final (from, to) = balanceA >= 0 ? (b, a) : (a, b);
    final settlement = this.settlement;
    final transferredAt = settlement?.transferredAt;
    return AppCard(
      color: c.cobaltSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            balanceA == 0 ? t.settled : t.transfer(from: from, to: to),
            style: context.typo.bodyStrong.copyWith(color: c.onCobaltSoft),
          ),
          const Gap(AppSpacing.xs),
          AmountText(formatMoney(balanceA.abs()), style: context.typo.amount.copyWith(color: c.cobalt)),
          if (settlement != null) ...[
            const Gap(AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                StatusBadge(
                  label: t.closed(day: formatDay(readDay(settlement.closedAt.toLocal()))),
                  tone: StatusTone.success,
                ),
                if (balanceA != 0)
                  StatusBadge(
                    label: transferredAt == null
                        ? t.notTransferred
                        : t.transferred(day: formatDay(readDay(transferredAt.toLocal()))),
                    tone: transferredAt == null ? StatusTone.neutral : StatusTone.success,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
