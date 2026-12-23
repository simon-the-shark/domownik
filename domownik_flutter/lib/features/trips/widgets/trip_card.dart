import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/status_badge.dart";
import "../api/packing_provider.dart";
import "../models/trip_view.dart";
import "../utils/packing.dart";
import "../utils/trip_destination.dart";
import "../utils/trip_labels.dart";

/// A trip in the list: name, days, place, weather and how far my packing got.
class TripCard extends ConsumerWidget {
  const TripCard({required this.view, required this.memberId, required this.onTap, super.key});

  final TripView view;
  final UuidValue? memberId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.trips;
    final c = context.appColors;
    final trip = view.trip;
    final memberId = this.memberId;
    final lines = memberId == null ? null : ref.watch(packingListProvider(trip.id.toString(), memberId)).value;
    final progress = lines == null ? null : packingProgress(lines);
    final details = [?tripDestination(view), ?weatherLabel(trip)].join(" · ");
    return AppCard(
      onTap: onTap,
      semanticLabel: trip.title,
      child: Row(
        children: [
          Icon(AppIcons.suitcaseRolling, size: AppSizes.icon, color: c.cobalt),
          const Gap(AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(trip.title, style: context.typo.bodyStrong),
                Text(tripDatesLabel(view.start, view.end), style: context.typo.secondary),
                if (details.isNotEmpty) Text(details, style: context.typo.secondary),
                // After the trip a list that was never started is no longer something to do.
                if (progress != null || !view.end.isBefore(today())) ...[
                  const Gap(AppSpacing.xs),
                  StatusBadge(
                    label: progress == null ? t.notStarted : t.progress(packed: progress.packed, total: progress.total),
                    tone: switch (progress) {
                      null => StatusTone.neutral,
                      (:final packed, :final total) when packed == total => StatusTone.success,
                      _ => StatusTone.cobalt,
                    },
                  ),
                ],
              ],
            ),
          ),
          Icon(AppIcons.caretRight, size: AppSizes.iconSmall, color: c.inkMuted),
        ],
      ),
    );
  }
}
