import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../config/trips_config.dart";
import "../../../hooks/use_today.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/household_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_card.dart";
import "../api/packing_provider.dart";
import "../api/trips_provider.dart";
import "../utils/packing.dart";

/// On Dziś in the days before a trip: where and when, and how far my packing got. Nothing otherwise.
class UpcomingTripCard extends HookConsumerWidget {
  const UpcomingTripCard({required this.onOpenTrip, super.key});

  final ValueChanged<String> onOpenTrip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.trips.today;
    final now = useToday();
    final view = ref
        .watch(tripsProvider)
        .value
        ?.where((view) => !view.end.isBefore(now) && daysFromToday(view.start) <= TripsConfig.upcomingDays)
        .firstOrNull;
    if (view == null) return const SizedBox.shrink();
    final id = view.trip.id.toString();
    final me = ref.watch(householdStateProvider).value?.me?.id;
    final lines = me == null ? null : ref.watch(packingListProvider(id, me)).value;
    final progress = lines == null ? null : packingProgress(lines);
    final c = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        onTap: () => onOpenTrip(id),
        semanticLabel: view.trip.title,
        color: c.cobaltSoft,
        child: Row(
          children: [
            Icon(AppIcons.suitcaseRolling, size: AppSizes.icon, color: c.onCobaltSoft),
            const Gap(AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.soon(title: view.trip.title, when: formatRelativeDay(view.start)),
                    style: context.typo.bodyStrong.copyWith(color: c.onCobaltSoft),
                  ),
                  Text(
                    progress == null ? t.pack : t.progress(packed: progress.packed, total: progress.total),
                    style: context.typo.secondary.copyWith(color: c.onCobaltSoft),
                  ),
                ],
              ),
            ),
            Icon(AppIcons.caretRight, size: AppSizes.iconSmall, color: c.onCobaltSoft),
          ],
        ),
      ),
    );
  }
}
