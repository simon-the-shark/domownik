import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_card.dart";

/// Warning that a prescription or order is about to end (or has ended): time to book a visit.
class PrescriptionCard extends StatelessWidget {
  const PrescriptionCard({required this.medicine, required this.onTap, super.key});

  final Medicine medicine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final c = context.appColors;
    final ends = readDay(medicine.prescriptionExpiresOn!);
    final days = daysFromToday(ends);
    final title = days < 0
        ? t.medicine.prescription.ended(name: medicine.name)
        : t.medicine.prescription.ending(
            name: medicine.name,
            when: t.common.inDays(n: days),
          );
    final hint = days < 0 ? t.medicine.prescription.hintEnded : t.medicine.prescription.hint(day: formatDay(ends));
    return AppCard(
      color: days < 0 ? c.dangerSoft : c.warningSoft,
      onTap: onTap,
      semanticLabel: "$title. $hint",
      child: Row(
        children: [
          Icon(AppIcons.fileText, size: AppSizes.icon, color: days < 0 ? c.onDangerSoft : c.onWarningSoft),
          const Gap(AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.typo.bodyStrong.copyWith(color: days < 0 ? c.onDangerSoft : c.onWarningSoft),
                ),
                Text(hint, style: context.typo.body.copyWith(color: days < 0 ? c.onDangerSoft : c.onWarningSoft)),
              ],
            ),
          ),
          Icon(AppIcons.caretRight, size: AppSizes.iconSmall, color: days < 0 ? c.onDangerSoft : c.onWarningSoft),
        ],
      ),
    );
  }
}
