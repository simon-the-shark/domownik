import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/currency_config.dart";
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
    required this.foreignA,
    required this.joint,
    required this.household,
    required this.onTap,
    super.key,
  });

  /// Positive: B owes A (see `balanceA`).
  final int balanceA;

  /// The same per foreign currency of expenses kept in it (not converted to złoty); settled ones are left out.
  final IMap<String, int> foreignA;

  /// Spent from the joint account this month, per currency (see `jointTotals`).
  final IMap<String, int> joint;
  final HouseholdState? household;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses.balance;
    final c = context.appColors;
    final a = household?.settlerBySlot(MemberSlot.a)?.name ?? "A";
    final b = household?.settlerBySlot(MemberSlot.b)?.name ?? "B";
    // Złoty first, then each foreign currency; the first one is the big number.
    final balances = [
      if (balanceA != 0 || foreignA.isEmpty) (amount: balanceA, currency: CurrencyConfig.home),
      for (final MapEntry(key: currency, value: amount) in foreignA.entries) (amount: amount, currency: currency),
    ];
    String money(({int amount, String currency}) balance) =>
        formatMoney(balance.amount.abs(), currency: balance.currency);
    (String, String) direction(int balance) => balance >= 0 ? (b, a) : (a, b);
    final main = balances.first;
    final (from, to) = direction(main.amount);
    final line = main.amount == 0 ? t.settled : t.transfer(from: from, to: to);
    final more = [
      for (final balance in balances.skip(1))
        if (direction(balance.amount) case (final from, final to))
          t.transferIn(amount: money(balance), from: from, to: to),
    ];
    return AppCard(
      color: c.cobaltSoft,
      onTap: onTap,
      semanticLabel: [t.title, money(main), line, ...more].join(", "),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.title, style: context.typo.bodyStrong.copyWith(color: c.onCobaltSoft)),
          const Gap(AppSpacing.xs),
          Text(money(main), style: context.typo.amount.copyWith(color: c.cobalt)),
          Text(line, style: context.typo.body.copyWith(color: c.onCobaltSoft)),
          for (final text in more) Text(text, style: context.typo.bodyStrong.copyWith(color: c.onCobaltSoft)),
          if (joint.isNotEmpty)
            Text(
              t.joint(
                amount: [
                  for (final MapEntry(key: currency, value: amount) in joint.entries)
                    formatMoney(amount, currency: currency),
                ].join(" + "),
              ),
              style: context.typo.secondary.copyWith(color: c.onCobaltSoft),
            ),
        ],
      ),
    );
  }
}
