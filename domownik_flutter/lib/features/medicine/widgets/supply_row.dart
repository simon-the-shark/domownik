import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/medicine_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/module_tone.dart";
import "../../../widgets/pressable.dart";
import "../../../widgets/status_badge.dart";
import "../utils/medicine_rules.dart";

/// A diabetes supply: quantity, stock, batch date, where it is kept, how much of the last purchase is left
/// and whether the stock lasts until the next purchase.
class SupplyRow extends StatelessWidget {
  const SupplyRow({required this.medicine, required this.left, required this.onTap, required this.onUse, super.key});

  final Medicine medicine;

  /// Share of the last purchase left (see `supplyLeft`); null hides the bar.
  final double? left;
  final VoidCallback onTap;

  /// A new unit was opened; shown only for supplies with a stock or a wear time.
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final c = context.appColors;
    final (background, _, iconColor) = ModuleTone.medicine.colors(c);
    final next = medicine.nextPurchaseOn;
    final batch = expiryState(medicine.expiresOn);
    final forecast = supplyForecast(medicine);
    final short = forecast.shortDays > 0;
    final counted = medicine.stock != null || medicine.wearDays != null;
    final detail = [
      ?medicine.quantity,
      if (medicine.stock case final stock?) t.medicine.supplies.stock(n: stock),
      if (next != null) t.medicine.supplies.nextPurchase(when: formatDueIn(daysFromToday(readDay(next)))),
      if (medicine.expiresOn case final expires?) t.medicine.supplies.batch(date: formatBatch(expires)),
    ].join(" · ");
    final changeOn = forecast.changeOn;
    final changeIn = changeOn == null ? null : daysFromToday(changeOn);
    final usage = [
      if (changeIn != null && changeIn < 0)
        t.medicine.supplies.changeOverdue
      else if (changeIn != null)
        t.medicine.supplies.change(when: t.common.inDays(n: changeIn)),
      if (short) t.medicine.supplies.short(n: forecast.shortDays),
    ].join(" · ");
    final left = this.left;
    final location = medicine.location;
    return Pressable(
      onTap: onTap,
      shape: AppShapes.rounded(AppRadius.sm),
      semanticLabel: [medicine.name, detail, if (usage.isNotEmpty) usage, ?location].join(", "),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadius.sm)),
              child: SizedBox.square(
                dimension: AppSizes.tap,
                child: Icon(AppIcons.drop, size: AppSizes.icon, color: iconColor),
              ),
            ),
            const Gap(AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The badge goes below a name that leaves no room for it.
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: AppSpacing.sm,
                      children: [
                        Text(medicine.name, style: context.typo.bodyStrong),
                        if (batch != ExpiryState.ok)
                          StatusBadge(
                            label: batch == ExpiryState.expired
                                ? t.medicine.medicines.expired
                                : t.medicine.supplies.batchLeft(n: daysFromToday(readDay(medicine.expiresOn!))),
                            tone: batch == ExpiryState.expired ? StatusTone.danger : StatusTone.warning,
                          )
                        else if (short)
                          StatusBadge(label: t.medicine.supplies.tooFew, tone: StatusTone.warning)
                        else if (location != null)
                          Text(location, style: context.typo.secondary),
                      ],
                    ),
                  ),
                  if (detail.isNotEmpty) Text(detail, style: context.typo.secondary),
                  if (usage.isNotEmpty)
                    Text(usage, style: context.typo.secondary.copyWith(color: short ? c.warning : null)),
                  if (left != null) ...[const Gap(AppSpacing.xs), _SupplyBar(left: left)],
                  if (counted) ...[
                    const Gap(AppSpacing.xs),
                    AppButton(
                      label: t.medicine.supplies.used,
                      icon: AppIcons.repeat,
                      variant: AppButtonVariant.soft,
                      size: AppButtonSize.small,
                      onPressed: onUse,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupplyBar extends StatelessWidget {
  const _SupplyBar({required this.left});

  final double left;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: SizedBox(
        height: AppSpacing.xs,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: c.surfaceSunk),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: left,
              child: ColoredBox(color: left < MedicineConfig.lowSupply ? c.warning : c.sage),
            ),
          ],
        ),
      ),
    );
  }
}
