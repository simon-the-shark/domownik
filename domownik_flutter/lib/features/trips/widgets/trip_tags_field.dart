import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../widgets/app_chip.dart";
import "../api/packing_provider.dart";
import "../api/trips_repository.dart";
import "../utils/packing.dart";

/// What the trip is about: tags the packing rules look at, and whether there is a laundry.
class TripTagsField extends ConsumerWidget {
  const TripTagsField({required this.trip, required this.memberId, super.key});

  final Trip trip;

  /// Whose rules the offered tags come from.
  final UuidValue? memberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final repository = ref.watch(tripsRepositoryProvider.notifier);
    final tags = tripTags(trip);
    void toggleTag(String tag) {
      final next = tags.any((own) => own.toLowerCase() == tag.toLowerCase())
          ? tags.where((own) => own.toLowerCase() != tag.toLowerCase()).toList()
          : [...tags, tag];
      unawaited(repository.save(trip.copyWith(tags: next.isEmpty ? null : next.join("\n")), before: trip));
    }

    final choices = tagChoices(
      ref.watch(packingRulesProvider).value ?? const IListConst<PackingRule>([]),
      memberId,
      tags,
    );

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final tag in choices)
          AppChip(
            label: tag,
            selected: tags.any((own) => own.toLowerCase() == tag.toLowerCase()),
            onTap: () => toggleTag(tag),
          ),
        AppChip(
          label: t.trips.laundry,
          icon: AppIcons.repeat,
          selected: trip.laundry,
          onTap: () => unawaited(repository.save(trip.copyWith(laundry: !trip.laundry), before: trip)),
        ),
      ],
    );
  }
}
