import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../core/barcode_scanner.dart";
import "../../../hooks/use_photo_on_open.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../models/pending_attachment.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/medicines_provider.dart";
import "../../../providers/shopping_list_writer.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/medicine_dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_segmented_control.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/app_text_field.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/medicine_purchases_provider.dart";
import "../api/medicine_repository.dart";
import "../api/medicine_usages_provider.dart";
import "../models/imported_supply.dart";
import "../utils/diabetyk24_proposals.dart";
import "../utils/medicine_rules.dart";
import "../utils/pack_code.dart";
import "../widgets/barcode_sheet.dart";
import "../widgets/diabetyk24_card.dart";
import "../widgets/medicine_row.dart";
import "../widgets/medicine_sheet.dart";
import "../widgets/next_purchase_card.dart";
import "../widgets/prescription_card.dart";
import "../widgets/purchase_history.dart";
import "../widgets/purchase_sheet.dart";
import "../widgets/review_sheet.dart";
import "../widgets/supply_row.dart";
import "medicine_screen_fixtures.dart";

/// The medicine cabinet: diabetes supplies with prescriptions and purchases, and the other medicines.
class MedicineScreen extends HookConsumerWidget {
  const MedicineScreen({required this.onBack, required this.onConnectDiabetyk24, this.scanOnOpen = false, super.key});

  final VoidCallback onBack;

  /// Opens the Diabetyk24 sign-in.
  final VoidCallback onConnectDiabetyk24;

  /// Start with a new medicine filled from the box photo (the camera button).
  final bool scanOnOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final section = useState(MedicineKind.diabetes);
    final search = useTextEditingController();
    final query = useValueListenable(search).text;
    final household = ref.watch(householdStateProvider).value;
    final medicines = ref.watch(medicinesProvider);
    final purchases = ref.watch(medicinePurchasesProvider).value ?? const IListConst<MedicinePurchase>([]);
    final usages = ref.watch(medicineUsagesProvider).value ?? const IListConst<MedicineUsage>([]);
    final repository = ref.watch(medicineRepositoryProvider.notifier);
    final all = medicines.value ?? const IListConst<Medicine>([]);
    final supplies = all.where((item) => item.kind == MedicineKind.diabetes).toList();

    void open(Medicine? medicine, {PendingAttachment? photo, PackCode? code}) => unawaited(
      showAppSheet<void>(
        context,
        title: medicine != null
            ? t.medicine.sheet.editTitle
            : section.value == MedicineKind.diabetes
            ? t.medicine.sheet.newSupply
            : t.medicine.sheet.newMedicine,
        builder: (_) => MedicineSheet(
          medicine: medicine,
          photo: photo,
          code: code,
          kind: section.value,
          household: household,
          onDeleted: (deleted, history) {
            if (!context.mounted) return;
            showUndoSnackbar(
              context,
              message: t.common.deleted(name: deleted.name),
              onUndo: () => unawaited(repository.restore(deleted, history)),
            );
          },
        ),
      ),
    );

    // At the pharmacy: the box's barcode opens a new medicine filled from the register of medicinal products.
    Future<void> scanCode() async {
      final code = await BarcodeSheet.show(context);
      if (code == null || !context.mounted) return;
      section.value = MedicineKind.medicine;
      open(null, code: code);
    }

    usePhotoOnOpen(
      ref,
      enabled: scanOnOpen,
      onPhoto: (photo) {
        section.value = MedicineKind.medicine;
        open(null, photo: photo);
      },
    );

    Future<void> record(PurchaseInput input) async {
      final recorded = await repository.recordPurchase(
        input.medicine,
        purchasedOn: input.purchasedOn,
        coverageDays: input.coverageDays,
        quantity: input.quantity,
        units: input.units,
        externalRef: input.externalRef,
      );
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: t.medicine.purchase.saved(day: formatDay(addDays(input.purchasedOn, input.coverageDays))),
        onUndo: () => unawaited(repository.undoPurchase(recorded)),
      );
    }

    Future<void> use(Medicine medicine) async {
      final recorded = await repository.recordUsage(medicine, day: today());
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: t.medicine.supplies.usedSaved(name: medicine.name),
        onUndo: () => unawaited(repository.undoUsage(recorded)),
      );
    }

    void openPurchase() {
      final initial = nextMedicinePurchase(all) ?? supplies.firstOrNull;
      if (initial == null) return;
      unawaited(
        showAppSheet<void>(
          context,
          title: t.medicine.purchase.title,
          builder: (_) =>
              PurchaseSheet(supplies: supplies, initial: initial, onSave: (input) => unawaited(record(input))),
        ),
      );
    }

    void openImport(Diabetyk24Proposal proposal) => unawaited(
      showAppSheet<void>(
        context,
        title: t.medicine.purchase.title,
        builder: (_) => PurchaseSheet(
          supplies: supplies,
          initial: proposal.medicine ?? supplies.first,
          prefill: (
            purchasedOn: proposal.order.placedOn,
            units: proposal.item.units,
            coverageDays: proposal.coverageDays,
            externalRef: proposal.ref,
          ),
          onSave: (input) => unawaited(record(input)),
        ),
      ),
    );

    Future<void> recordAll(List<({UuidValue medicineId, ImportedPurchase purchase})> lines) async {
      final recorded = await repository.recordPurchases(lines);
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: t.medicine.diabetyk24.recordedAll(n: recorded.purchases.length),
        onUndo: () => unawaited(repository.undoPurchases(recorded)),
      );
    }

    Future<void> addSupplies(List<SupplySetup> setups) async {
      final added = await repository.addSupplies(setups);
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: t.medicine.diabetyk24.added(n: added.medicines.length),
        onUndo: () => unawaited(repository.removeAddedSupplies(added)),
      );
    }

    void openHistory() => unawaited(
      showAppSheet<void>(
        context,
        title: t.medicine.history.title,
        builder: (_) => PurchaseHistory(purchases: purchases, usages: usages, medicines: all, household: household),
      ),
    );

    Future<void> runningOut(Medicine medicine) async {
      final added = await ref
          .read(shoppingListWriterProvider.notifier)
          .add(
            [(name: medicine.name, quantity: null, unit: null, section: ShopSection.pharmacy)],
            source: ShoppingSource.medicine,
            sourceLabel: t.medicine.title,
          );
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: t.medicine.medicines.addedToList(name: medicine.name),
        onUndo: () => unawaited(ref.read(shoppingListWriterProvider.notifier).remove(added)),
      );
    }

    Future<void> discard(Medicine medicine) async {
      final history = await repository.delete(medicine);
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: context.t.common.deleted(name: medicine.name),
        onUndo: () => unawaited(repository.restore(medicine, history)),
      );
    }

    void openReview() => unawaited(
      showAppSheet<void>(
        context,
        title: t.medicine.review.title,
        builder: (_) => ReviewSheet(
          onDiscard: (medicine) => unawaited(discard(medicine)),
          onRunningOut: (medicine) => unawaited(runningOut(medicine)),
        ),
      ),
    );

    final owners = {for (final item in supplies) item.memberId}.toList();
    final owner = owners.length == 1 ? household?.memberById(owners.single)?.name : null;
    final otherCount = all.length - supplies.length;

    List<Widget> content(IList<Medicine> items, {required bool interactive}) => section.value == MedicineKind.diabetes
        ? _diabetes(
            context,
            items: items,
            purchases: purchases,
            onOpen: interactive ? open : (_) {},
            onUse: interactive ? (medicine) => unawaited(use(medicine)) : (_) {},
            onRecord: interactive && supplies.isNotEmpty ? openPurchase : null,
            onHistory: interactive ? openHistory : () {},
            diabetyk24: interactive && !kIsWeb
                ? Diabetyk24Card(
                    supplies: supplies,
                    purchases: purchases,
                    onConnect: onConnectDiabetyk24,
                    onRecord: openImport,
                    onRecordAll: recordAll,
                    onAddSupplies: addSupplies,
                  )
                : null,
          )
        : _medicines(
            context,
            items: items,
            query: query,
            household: household,
            onOpen: interactive ? open : (_) {},
            onUse: interactive ? (medicine) => unawaited(use(medicine)) : (_) {},
            onRunningOut: interactive ? (medicine) => unawaited(runningOut(medicine)) : (_) {},
            onReview: interactive ? openReview : () {},
          );

    return AppScreen(
      title: t.medicine.title,
      subtitle: owner == null ? t.medicine.subtitleShared : t.medicine.subtitleDiabetes(name: owner),
      leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: t.common.back, onPressed: onBack),
      trailing: [
        if (barcodeScannerSupported)
          AppIconButton(
            icon: AppIcons.barcode,
            tooltip: t.medicine.barcode.scan,
            onPressed: () => unawaited(scanCode()),
          ),
        AppIconButton(icon: AppIcons.plus, tooltip: t.medicine.add, onPressed: () => open(null)),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: AppSegmentedControl(
            segments: [
              (MedicineKind.diabetes, t.medicine.tabs.diabetes),
              (MedicineKind.medicine, t.medicine.tabs.medicines(n: otherCount)),
            ],
            selected: section.value,
            onChanged: (value) => section.value = value,
          ),
        ),
        const SliverGap(AppSpacing.md),
        if (section.value == MedicineKind.medicine) ...[
          SliverToBoxAdapter(
            child: AppTextField(
              controller: search,
              hint: t.medicine.medicines.searchHint,
              textInputAction: TextInputAction.search,
              textCapitalization: TextCapitalization.none,
            ),
          ),
          const SliverGap(AppSpacing.md),
        ],
        ...switch (medicines) {
          AsyncError(:final error, :final stackTrace) => [
            SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace)),
          ],
          AsyncData(:final value) => content(value, interactive: true),
          _ => [
            Skeletonizer.sliver(
              child: SliverMainAxisGroup(slivers: content(medicineScreenFixture, interactive: false)),
            ),
          ],
        },
      ],
    );
  }
}

List<Widget> _diabetes(
  BuildContext context, {
  required IList<Medicine> items,
  required IList<MedicinePurchase> purchases,
  required ValueChanged<Medicine?> onOpen,
  required ValueChanged<Medicine> onUse,
  required VoidCallback? onRecord,
  required VoidCallback onHistory,
  required Widget? diabetyk24,
}) {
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
          ? EmptyState(message: t.supplies.empty, icon: AppIcons.drop, actionLabel: t.add, onAction: () => onOpen(null))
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

List<Widget> _medicines(
  BuildContext context, {
  required IList<Medicine> items,
  required String query,
  required HouseholdState? household,
  required ValueChanged<Medicine?> onOpen,
  required ValueChanged<Medicine> onUse,
  required ValueChanged<Medicine> onRunningOut,
  required VoidCallback onReview,
}) {
  final t = context.t.medicine;
  final all = items.where((item) => item.kind == MedicineKind.medicine).toList();
  if (all.isEmpty) {
    return [
      SliverToBoxAdapter(
        child: EmptyState(
          message: t.medicines.empty,
          icon: AppIcons.pill,
          actionLabel: t.add,
          onAction: () => onOpen(null),
        ),
      ),
    ];
  }
  final found = all.where((item) => matchesMedicine(item, query)).toList();
  if (found.isEmpty) {
    return [
      SliverToBoxAdapter(
        child: EmptyState(message: t.medicines.noResults, icon: AppIcons.magnifyingGlass),
      ),
    ];
  }
  final expired = found.where((item) => expiryState(item.expiresOn) == ExpiryState.expired).toList();
  final valid = found.where((item) => expiryState(item.expiresOn) != ExpiryState.expired).toList()
    ..sort((a, b) => (a.expiresOn ?? _never).compareTo(b.expiresOn ?? _never));

  List<Widget> group(String title, List<Medicine> rows, {String? hint}) => [
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title.toUpperCase(), style: context.typo.caption.copyWith(color: context.appColors.inkMuted)),
            if (hint != null) Text(hint, style: context.typo.secondary),
          ],
        ),
      ),
    ),
    SliverList.list(
      children: [
        for (final medicine in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: MedicineRow(
              medicine: medicine,
              household: household,
              onTap: () => onOpen(medicine),
              onUse: () => onUse(medicine),
              onRunningOut: () => onRunningOut(medicine),
            ),
          ),
      ],
    ),
    const SliverGap(AppSpacing.md),
  ];

  return [
    if (expired.isNotEmpty) ...group(t.medicines.expiredTitle, expired, hint: t.medicines.expiredHint),
    if (query.isEmpty)
      SliverToBoxAdapter(
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton(
            label: t.review.button,
            icon: AppIcons.checkCircle,
            variant: AppButtonVariant.soft,
            onPressed: onReview,
          ),
        ),
      ),
    if (query.isEmpty) const SliverGap(AppSpacing.md),
    if (valid.isNotEmpty) ...group(t.medicines.validTitle, valid),
  ];
}

/// Sorts medicines without an expiry date last.
final _never = DateTime.utc(9999);
