import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_card.dart";
import "../utils/apartment_format.dart";
import "../utils/apartment_ledger.dart";
import "amount_row.dart";

class LedgerMonthCard extends StatelessWidget {
  const LedgerMonthCard({required this.month, super.key});

  final LedgerMonth month;

  @override
  Widget build(BuildContext context) {
    final t = context.t.apartment.ledger;
    final opening = month.month.month == 1 && month.lines.every((line) => line.kind == ApartmentEntryKind.opening);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(opening ? t.opening : formatMonthYear(readDay(month.month)), style: context.typo.bodyStrong),
          const Gap(AppSpacing.xs),
          for (final line in month.lines)
            AmountRow(
              label: _label(context, line),
              detail: [if (line.entryOn case final day?) formatDay(readDay(day)), ?line.note].join(" · "),
              amount: signedMoney(line.amount),
            ),
          const Gap(AppSpacing.xs),
          Text(t.monthTotal(amount: signedMoney(month.total)), style: context.typo.caption),
        ],
      ),
    );
  }

  String _label(BuildContext context, ApartmentEntry line) {
    final kinds = context.t.apartment.ledger.kinds;
    return switch (line.kind) {
      ApartmentEntryKind.charge || ApartmentEntryKind.settlement when line.title.isNotEmpty => line.title,
      ApartmentEntryKind.opening => kinds.opening,
      ApartmentEntryKind.charge => kinds.charge,
      ApartmentEntryKind.interest => kinds.interest,
      ApartmentEntryKind.payment => kinds.payment,
      ApartmentEntryKind.other => kinds.other,
      ApartmentEntryKind.settlement => kinds.settlement,
      ApartmentEntryKind.currentCharge => line.title,
    };
  }
}
