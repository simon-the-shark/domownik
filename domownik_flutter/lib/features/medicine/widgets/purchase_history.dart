import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";

/// Purchases and opened pieces of diabetes supplies, newest first, to show at the doctor's.
class PurchaseHistory extends StatelessWidget {
  const PurchaseHistory({
    required this.purchases,
    required this.usages,
    required this.medicines,
    required this.household,
    super.key,
  });

  final IList<MedicinePurchase> purchases;
  final IList<MedicineUsage> usages;
  final IList<Medicine> medicines;
  final HouseholdState? household;

  @override
  Widget build(BuildContext context) {
    final t = context.t.medicine.history;
    if (purchases.isEmpty && usages.isEmpty) return Text(t.empty, style: context.typo.secondary);
    final names = {for (final medicine in medicines) medicine.id: medicine.name};
    String? who(UuidValue? id) => household?.memberById(id)?.name;
    final entries = [
      for (final purchase in purchases)
        (
          day: purchase.purchasedOn,
          medicineId: purchase.medicineId,
          detail: [?purchase.quantity, t.coverage(n: purchase.coverageDays), ?who(purchase.purchasedBy)].join(" · "),
        ),
      for (final usage in usages)
        (day: usage.usedOn, medicineId: usage.medicineId, detail: [t.used, ?who(usage.usedBy)].join(" · ")),
    ]..sort((a, b) => b.day.compareTo(a.day));
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: AppSizes.tap * 2,
                    child: Text(formatDay(readDay(entry.day)), style: context.typo.secondary),
                  ),
                  const Gap(AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(names[entry.medicineId] ?? "", style: context.typo.bodyStrong),
                        Text(entry.detail, style: context.typo.secondary),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
