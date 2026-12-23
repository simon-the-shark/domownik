import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../hooks/use_save.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/medicines_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_sheet.dart";
import "../api/packing_provider.dart";
import "../api/trips_repository.dart";
import "../utils/packing.dart";
import "pick_medicines_sheet.dart";

/// "Dodaj leki": picks more medicines for my packing list. Nothing while I have no list or every medicine is on it.
class AddMedicinesButton extends HookConsumerWidget {
  const AddMedicinesButton({
    required this.trip,
    required this.tripEnd,
    required this.tripId,
    required this.memberId,
    super.key,
  });

  final Trip trip;
  final DateTime tripEnd;
  final String tripId;
  final UuidValue memberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.trips.pickMedicines;
    final lines = ref.watch(packingListProvider(tripId, memberId)).value;
    final medicines = ref.watch(medicinesProvider).value;
    final (:own, :shared) = pickableMedicines(
      lines == null || medicines == null ? const [] : medicinesToAdd(medicines, lines),
      memberId,
    );

    final add = useSave(() async {
      final repository = ref.read(tripsRepositoryProvider.notifier);
      final picked = await showAppSheet<List<Medicine>>(
        context,
        title: t.title,
        builder: (_) => PickMedicinesSheet(own: own, shared: shared, tripEnd: tripEnd, confirmLabel: t.add),
      );
      if (picked == null || picked.isEmpty) return;
      await repository.addMedicines(trip, memberId, picked);
    });

    if (own.isEmpty && shared.isEmpty) return const SizedBox.shrink();
    return AppButton(label: t.open, icon: AppIcons.pill, variant: AppButtonVariant.text, onPressed: add);
  }
}
