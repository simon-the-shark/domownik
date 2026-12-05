import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";

/// Purchases of diabetes supplies, newest first, to show at the doctor's.
class PurchaseHistory extends StatelessWidget {
  const PurchaseHistory({required this.purchases, required this.medicines, required this.household, super.key});

  final IList<MedicinePurchase> purchases;
  final IList<Medicine> medicines;
  final HouseholdState? household;

  @override
  Widget build(BuildContext context) {
    final t = context.t.medicine.history;
    if (purchases.isEmpty) return Text(t.empty, style: context.typo.secondary);
    final names = {for (final medicine in medicines) medicine.id: medicine.name};
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final purchase in purchases)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: AppSizes.tap * 2,
                    child: Text(formatDay(readDay(purchase.purchasedOn)), style: context.typo.secondary),
                  ),
                  const Gap(AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(names[purchase.medicineId] ?? "", style: context.typo.bodyStrong),
                        Text(
                          [
                            ?purchase.quantity,
                            t.coverage(n: purchase.coverageDays),
                            ?household?.memberById(purchase.purchasedBy)?.name,
                          ].join(" · "),
                          style: context.typo.secondary,
                        ),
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
