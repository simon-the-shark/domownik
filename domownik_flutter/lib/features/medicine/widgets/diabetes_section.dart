import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/medicine_dates.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/empty_state.dart";
import "../utils/medicine_rules.dart";
import "next_purchase_card.dart";
import "prescription_card.dart";
import "supply_row.dart";

/// Diabetes supplies: the next purchase, the ending prescription, what is left, and the Diabetyk24 orders.
class DiabetesSection extends StatelessWidget {
  const DiabetesSection({
    required this.items,
    required this.purchases,
    required this.onOpen,
    required this.onUse,
    required this.onRecord,
    required this.onHistory,
    required this.diabetyk24,
    super.key,
  });

  final IList<Medicine> items;
  final IList<MedicinePurchase> purchases;
  final ValueChanged<Medicine?> onOpen;
  final ValueChanged<Medicine> onUse;
  final VoidCallback? onRecord;
  final VoidCallback onHistory;
  final Widget? diabetyk24;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(slivers: _slivers(context));

  List<Widget> _slivers(BuildContext context) {
    final t = context.t.medicine;
    final supplies = items.where((item) => item.kind == MedicineKind.diabetes).toList();
    final prescription = endingPrescription(items);
    final lastPurchase = <UuidValue, MedicinePurchase>{};
    for (final purchase in purchases) {
      lastPurchase.putIfAbsent(purchase.medicineId, () => purchase);
    }
    // With nothing in the cabinet yet, the orders fill it in: the Diabetyk24 card comes first.
    final card = diabetyk24 == null ? null : SliverToBoxAdapter(child: diabetyk24);
    return [
      if (supplies.isEmpty && card != null) ...[card, const SliverGap(AppSpacing.md)],
      SliverToBoxAdapter(
        child: NextPurchaseCard(next: nextMedicinePurchase(items), onRecord: onRecord, onHistory: onHistory),
      ),
      const SliverGap(AppSpacing.md),
      if (prescription != null) ...[
        SliverToBoxAdapter(
          child: PrescriptionCard(medicine: prescription, onTap: () => onOpen(prescription)),
        ),
        const SliverGap(AppSpacing.md),
      ],
      SliverToBoxAdapter(
        child: supplies.isEmpty
            ? EmptyState(
                message: t.supplies.empty,
                icon: AppIcons.drop,
                actionLabel: t.add,
                onAction: () => onOpen(null),
              )
            : AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(t.supplies.title, style: context.typo.section),
                    const Gap(AppSpacing.sm),
                    for (final supply in supplies)
                      SupplyRow(
                        medicine: supply,
                        left: supplyLeft(supply, lastPurchase[supply.id]),
                        onTap: () => onOpen(supply),
                        onUse: () => onUse(supply),
                      ),
                  ],
                ),
              ),
      ),
      if (supplies.isNotEmpty && card != null) ...[const SliverGap(AppSpacing.md), card],
    ];
  }
}
