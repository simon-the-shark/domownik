import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_card.dart";
import "amount_row.dart";

class CurrentChargeCard extends StatelessWidget {
  const CurrentChargeCard({required this.charge, super.key});

  final ({DateTime? since, List<ApartmentEntry> parts, int total}) charge;

  @override
  Widget build(BuildContext context) {
    final t = context.t.apartment.current;
    final since = charge.since;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.title, style: context.typo.section),
          if (since != null) Text(t.since(month: formatMonthYearOf(readDay(since))), style: context.typo.secondary),
          const Gap(AppSpacing.sm),
          for (final part in charge.parts) AmountRow(label: part.title, amount: formatMoney(-part.amount)),
          const Gap(AppSpacing.xs),
          AmountRow(label: t.total, amount: formatMoney(charge.total), strong: true),
        ],
      ),
    );
  }
}
