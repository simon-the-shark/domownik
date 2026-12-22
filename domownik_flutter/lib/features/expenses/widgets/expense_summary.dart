import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../models/person_slot.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/expense_split.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_card.dart";

/// What lands on each person and who pays back whom for this one expense.
class ExpenseSummary extends StatelessWidget {
  const ExpenseSummary({
    required this.household,
    required this.payer,
    required this.shares,
    required this.others,
    required this.currency,
    super.key,
  });

  final HouseholdState? household;
  final UuidValue? payer;
  final Shares shares;

  /// The part for someone else.
  final int others;

  /// The currency of [shares] and [others].
  final String currency;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses.edit;
    String money(int amount) => formatMoney(amount, currency: currency);
    final c = context.appColors;
    final a = household?.settlerBySlot(MemberSlot.a);
    final b = household?.settlerBySlot(MemberSlot.b);
    final style = context.typo.body.copyWith(color: c.onCobaltSoft);
    final payerSlot = household?.slotOf(payer);
    final String result;
    if (payer == null) {
      result = t.jointNote;
    } else {
      final (from, to, owed) = payerSlot == PersonSlot.a ? (b, a, shares.b) : (a, b, shares.a);
      result = owed == 0 || from == null || to == null
          ? t.noDebt
          : t.debt(from: from.name, to: to.name, amount: money(owed));
    }
    return AppCard(
      color: c.cobaltSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (a != null)
            Text(
              t.share(name: a.name, amount: money(shares.a)),
              style: style,
            ),
          if (b != null)
            Text(
              t.share(name: b.name, amount: money(shares.b)),
              style: style,
            ),
          if (others > 0) Text(t.othersShare(amount: money(others)), style: style),
          const Gap(AppSpacing.sm),
          Text(result, style: context.typo.bodyStrong.copyWith(color: c.onCobaltSoft)),
        ],
      ),
    );
  }
}
