import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../core/barcode_scanner.dart";
import "../../../core/diabetyk24_sign_in_view.dart";
import "../../../hooks/use_photo_on_open.dart";
import "../../../hooks/use_today.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/medicines_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_segmented_control.dart";
import "../../../widgets/app_text_field.dart";
import "../../../widgets/reading_width.dart";
import "../../../widgets/sliver_error_view.dart";
import "../api/medicine_purchases_provider.dart";
import "../utils/medicine_actions.dart";
import "../widgets/barcode_sheet.dart";
import "../widgets/diabetes_section.dart";
import "../widgets/diabetyk24_card.dart";
import "../widgets/medicines_section.dart";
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
    // The rows below count the days from today.
    useToday();
    final section = useState(MedicineKind.diabetes);
    final search = useTextEditingController();
    final query = useValueListenable(search).text;
    final household = ref.watch(householdStateProvider).value;
    final medicines = ref.watch(medicinesProvider);
    final purchases = ref.watch(medicinePurchasesProvider).value ?? const IListConst<MedicinePurchase>([]);
    final all = medicines.value ?? const IListConst<Medicine>([]);
    final supplies = all.where((item) => item.kind == MedicineKind.diabetes).toList();

    final actions = MedicineActions(context, ref);
    void open(Medicine? medicine) => unawaited(actions.open(medicine, kind: section.value));

    // At the pharmacy: the box's barcode opens a new medicine filled from the register of medicinal products.
    Future<void> scanCode() async {
      final code = await BarcodeSheet.show(context);
      if (code == null || !context.mounted) return;
      section.value = MedicineKind.medicine;
      await actions.open(null, kind: MedicineKind.medicine, code: code);
    }

    usePhotoOnOpen(
      ref,
      enabled: scanOnOpen,
      onPhoto: (photo) {
        section.value = MedicineKind.medicine;
        unawaited(actions.open(null, kind: MedicineKind.medicine, photo: photo));
      },
    );

    final owners = {for (final item in supplies) item.memberId}.toList();
    final owner = owners.length == 1 ? household?.memberById(owners.single)?.name : null;
    final otherCount = all.length - supplies.length;

    Widget content(IList<Medicine> items, {required bool interactive}) => section.value == MedicineKind.diabetes
        ? DiabetesSection(
            items: items,
            purchases: purchases,
            onOpen: interactive ? open : (_) {},
            onUse: interactive ? (medicine) => unawaited(actions.use(medicine)) : (_) {},
            onRecord: interactive && supplies.isNotEmpty ? actions.openPurchase : null,
            onHistory: interactive ? actions.openHistory : () {},
            diabetyk24: interactive && diabetyk24Supported
                ? Diabetyk24Card(
                    supplies: supplies,
                    purchases: purchases,
                    onConnect: onConnectDiabetyk24,
                    onRecord: actions.openImport,
                    onRecordAll: actions.recordAll,
                    onAddSupplies: actions.addSupplies,
                  )
                : null,
          )
        : MedicinesSection(
            items: items,
            query: query,
            household: household,
            onOpen: interactive ? open : (_) {},
            onUse: interactive ? (medicine) => unawaited(actions.use(medicine)) : (_) {},
            onRunningOut: interactive ? (medicine) => unawaited(actions.runningOut(medicine)) : (_) {},
            onReview: interactive ? actions.openReview : () {},
          );

    return AppScreen(
      title: t.medicine.title,
      subtitle: owner == null ? t.medicine.subtitleShared : t.medicine.subtitleDiabetes(name: owner),
      onBack: onBack,
      wide: true,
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
          child: ReadingWidth(
            child: AppSegmentedControl(
              segments: [
                (MedicineKind.diabetes, t.medicine.tabs.diabetes),
                (MedicineKind.medicine, t.medicine.tabs.medicines(n: otherCount)),
              ],
              selected: section.value,
              onChanged: (value) => section.value = value,
            ),
          ),
        ),
        const SliverGap(AppSpacing.md),
        if (section.value == MedicineKind.medicine) ...[
          SliverToBoxAdapter(
            child: ReadingWidth(
              child: AppTextField(
                controller: search,
                hint: t.medicine.medicines.searchHint,
                textInputAction: TextInputAction.search,
                textCapitalization: TextCapitalization.none,
              ),
            ),
          ),
          const SliverGap(AppSpacing.md),
        ],
        switch (medicines) {
          AsyncError(:final error, :final stackTrace) => SliverErrorView(error, stackTrace: stackTrace),
          AsyncData(:final value) => content(value, interactive: true),
          _ => Skeletonizer.sliver(child: content(medicineScreenFixture, interactive: false)),
        },
      ],
    );
  }
}
