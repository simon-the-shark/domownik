import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/module_tone.dart";
import "../../../widgets/pressable.dart";
import "../../../widgets/status_badge.dart";
import "../utils/medicine_rules.dart";

/// A diabetes supply: quantity, batch date, where it is kept and how much of the last purchase is left.
class SupplyRow extends StatelessWidget {
  const SupplyRow({required this.medicine, required this.left, required this.onTap, super.key});

  final Medicine medicine;

  /// Share of the last purchase left (see `supplyLeft`); null hides the bar.
  final double? left;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final c = context.appColors;
    final (background, _, iconColor) = ModuleTone.medicine.colors(c);
    final next = medicine.nextPurchaseOn;
    final batch = expiryState(medicine.expiresOn);
    final detail = [
      ?medicine.quantity,
      if (next != null) t.medicine.supplies.nextPurchase(when: t.common.inDays(n: daysFromToday(readDay(next)))),
      if (medicine.expiresOn case final expires?) t.medicine.supplies.batch(date: formatBatch(expires)),
    ].join(" · ");
    final left = this.left;
    final location = medicine.location;
    return Pressable(
      onTap: onTap,
      shape: AppShapes.rounded(AppRadius.sm),
      semanticLabel: [medicine.name, detail, ?location].join(", "),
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
                  Row(
                    children: [
                      Expanded(child: Text(medicine.name, style: context.typo.bodyStrong)),
                      if (batch != ExpiryState.ok)
                        StatusBadge(
                          label: batch == ExpiryState.expired
                              ? t.medicine.medicines.expired
                              : t.common.inDays(n: daysFromToday(readDay(medicine.expiresOn!))),
                          tone: batch == ExpiryState.expired ? StatusTone.danger : StatusTone.warning,
                        )
                      else if (location != null)
                        Text(location, style: context.typo.secondary),
                    ],
                  ),
                  if (detail.isNotEmpty) Text(detail, style: context.typo.secondary),
                  if (left != null) ...[const Gap(AppSpacing.xs), _SupplyBar(left: left)],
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
              child: ColoredBox(color: left < _lowSupply ? c.warning : c.sage),
            ),
          ],
        ),
      ),
    );
  }
}

/// Below this share of the last purchase the bar turns to the warning colour.
const _lowSupply = 0.2;
