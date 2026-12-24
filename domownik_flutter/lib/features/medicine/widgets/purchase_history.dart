import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/medicines_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/error_view.dart";
import "../api/medicine_purchases_provider.dart";
import "../api/medicine_usages_provider.dart";

/// Purchases and opened pieces of diabetes supplies, newest first, to show at the doctor's. One recorded by
/// mistake can be deleted.
class PurchaseHistory extends ConsumerWidget {
  const PurchaseHistory({required this.onDeletePurchase, required this.onDeleteUsage, super.key});

  /// Takes back an entry recorded by mistake.
  final ValueChanged<MedicinePurchase> onDeletePurchase;
  final ValueChanged<MedicineUsage> onDeleteUsage;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch ((ref.watch(medicinePurchasesProvider), ref.watch(medicineUsagesProvider))) {
        (AsyncError(:final error, :final stackTrace), _) ||
        (_, AsyncError(:final error, :final stackTrace)) => ErrorView(error, stackTrace: stackTrace),
        (AsyncData(value: final purchases), AsyncData(value: final usages)) => _Entries(
          purchases: purchases,
          usages: usages,
          medicines: ref.watch(medicinesProvider).value ?? const IListConst<Medicine>([]),
          household: ref.watch(householdStateProvider).value,
          onDeletePurchase: onDeletePurchase,
          onDeleteUsage: onDeleteUsage,
        ),
        // Both come from this phone's database within a moment.
        _ => const SizedBox.shrink(),
      };
}

class _Entries extends StatelessWidget {
  const _Entries({
    required this.purchases,
    required this.usages,
    required this.medicines,
    required this.household,
    required this.onDeletePurchase,
    required this.onDeleteUsage,
  });

  final IList<MedicinePurchase> purchases;
  final IList<MedicineUsage> usages;
  final IList<Medicine> medicines;
  final HouseholdState? household;
  final ValueChanged<MedicinePurchase> onDeletePurchase;
  final ValueChanged<MedicineUsage> onDeleteUsage;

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
          detail: [
            ?purchase.quantity,
            if (purchase.units case final units?) t.units(n: units),
            t.coverage(n: purchase.coverageDays),
            ?who(purchase.purchasedBy),
          ].join(" · "),
          onDelete: () => onDeletePurchase(purchase),
        ),
      for (final usage in usages)
        (
          day: usage.usedOn,
          medicineId: usage.medicineId,
          detail: [t.used, ?who(usage.usedBy)].join(" · "),
          onDelete: () => onDeleteUsage(usage),
        ),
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
                  AppIconButton(
                    icon: AppIcons.trash,
                    tooltip: t.remove(name: names[entry.medicineId] ?? "", day: formatDay(readDay(entry.day))),
                    onPressed: entry.onDelete,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
