import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_save.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/medicines_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_sheet.dart";
import "../api/trips_repository.dart";
import "../utils/packing.dart";
import "pick_medicines_sheet.dart";

/// "Spakuj mnie": asks which medicines to take, then starts my packing list. Closing the question starts nothing;
/// without any medicine to pick the list starts right away.
class StartListCard extends HookConsumerWidget {
  const StartListCard({required this.trip, required this.tripEnd, required this.memberId, super.key});

  final Trip trip;
  final DateTime tripEnd;
  final UuidValue memberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.trips;
    // Loaded ahead, so the question opens at once.
    ref.watch(medicinesProvider);

    final start = useSave(() async {
      final repository = ref.read(tripsRepositoryProvider.notifier);
      final (:own, :shared) = pickableMedicines(await ref.read(medicinesProvider.future), memberId);
      if (!context.mounted) return;
      final picked = own.isEmpty && shared.isEmpty
          ? const <Medicine>[]
          : await showAppSheet<List<Medicine>>(
              context,
              title: t.pickMedicines.title,
              builder: (_) =>
                  PickMedicinesSheet(own: own, shared: shared, tripEnd: tripEnd, confirmLabel: t.pickMedicines.create),
            );
      if (picked == null) return;
      await repository.startList(trip, memberId, medicines: picked);
    });

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.start.title, style: context.typo.section),
          const Gap(AppSpacing.xs),
          Text(t.start.hint, style: context.typo.secondary),
          const Gap(AppSpacing.md),
          AppButton(label: t.start.button, icon: AppIcons.suitcaseRolling, onPressed: start),
        ],
      ),
    );
  }
}
