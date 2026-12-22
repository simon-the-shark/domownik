import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/status_badge.dart";
import "../utils/medicine_rules.dart";

/// A medicine: name and strength, substance, quantity, pieces left, where and for whom, how long it stays
/// valid.
class MedicineRow extends StatelessWidget {
  const MedicineRow({
    required this.medicine,
    required this.household,
    required this.onTap,
    required this.onRunningOut,
    required this.onUse,
    super.key,
  });

  final Medicine medicine;
  final HouseholdState? household;
  final VoidCallback onTap;
  final VoidCallback onRunningOut;

  /// A new piece (a cartridge, a pen) was opened; shown only while counted pieces are left.
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final c = context.appColors;
    final state = expiryState(medicine.expiresOn);
    final expires = medicine.expiresOn;
    final stock = medicine.stock;
    final detail = [
      ?medicine.substance,
      ?medicine.quantity,
      if (stock != null) t.medicine.supplies.stock(n: stock),
      ?medicine.location,
      ?household?.memberById(medicine.memberId)?.name,
      if (expires != null && state == ExpiryState.ok) t.medicine.medicines.expiresOn(date: formatBatch(expires)),
      ?medicine.notes,
    ].join(" · ");
    final title = [medicine.name, ?medicine.strength].join(" ");
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      semanticLabel: [title, detail].join(", "),
      child: Row(
        children: [
          Icon(AppIcons.pill, size: AppSizes.icon, color: c.inkMuted),
          const Gap(AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.typo.bodyStrong),
                if (detail.isNotEmpty)
                  Text(detail, style: context.typo.secondary, maxLines: 2, overflow: TextOverflow.ellipsis),
                const Gap(AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (state != ExpiryState.ok)
                      StatusBadge(
                        label: state == ExpiryState.expired
                            ? t.medicine.medicines.expired
                            : t.common.inDays(n: daysFromToday(readDay(expires!))),
                        tone: state == ExpiryState.expired ? StatusTone.danger : StatusTone.warning,
                      ),
                    if (stock != null && stock > 0)
                      AppButton(
                        label: t.medicine.supplies.used,
                        icon: AppIcons.repeat,
                        size: AppButtonSize.small,
                        variant: AppButtonVariant.soft,
                        onPressed: onUse,
                      ),
                    AppButton(
                      label: t.medicine.medicines.runningOut,
                      icon: AppIcons.basket,
                      size: AppButtonSize.small,
                      variant: AppButtonVariant.soft,
                      onPressed: onRunningOut,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
