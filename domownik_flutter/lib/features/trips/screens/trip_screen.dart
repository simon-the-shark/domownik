import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/household_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_choice_picker.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/sliver_error_view.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/trips_provider.dart";
import "../api/trips_repository.dart";
import "../hooks/use_weather_refresh.dart";
import "../utils/trip_labels.dart";
import "../widgets/packing_list_section.dart";
import "../widgets/trip_sheet.dart";
import "../widgets/trip_tags_field.dart";
import "../widgets/trip_weather_section.dart";
import "../widgets/weather_card.dart";
import "trips_screen_fixtures.dart";

/// One trip: its weather and tags, and a packing list for each person who wants one. My list can be ticked off and
/// changed; a change can become my rule for next time with one tap.
class TripScreen extends HookConsumerWidget {
  const TripScreen({required this.id, required this.onBack, required this.onOpenRules, super.key});

  final String id;
  final VoidCallback onBack;

  /// "Dostosuj reguły": my packing rules.
  final VoidCallback onOpenRules;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final household = ref.watch(householdStateProvider).value;
    final me = household?.me;
    final viewAsync = ref.watch(tripProvider(id));
    final view = viewAsync.value;
    final repository = ref.watch(tripsRepositoryProvider.notifier);
    // Whose packing list is shown: null for mine, else another person's member id.
    final shownOwner = useState<UuidValue?>(null);

    final destination = useWeatherRefresh(view, repository);

    if (viewAsync case AsyncError(:final error, :final stackTrace)) {
      return AppScreen(
        title: t.trips.title,
        onBack: onBack,
        slivers: [SliverErrorView(error, stackTrace: stackTrace)],
      );
    }
    if (view == null) {
      final loading = viewAsync.isLoading;
      return AppScreen(
        title: loading ? tripsScreenFixture.first.trip.title : t.trips.title,
        onBack: onBack,
        slivers: [
          SliverToBoxAdapter(
            child: loading
                ? Skeletonizer(
                    child: WeatherCard(
                      trip: tripsScreenFixture.first.trip,
                      days: 1,
                      loading: true,
                      onRefresh: null,
                      onSetManually: () {},
                      onOutdoorHours: () {},
                    ),
                  )
                : EmptyState(message: t.trips.notFound, icon: AppIcons.suitcaseRolling),
          ),
        ],
      );
    }

    final trip = view.trip;

    void edit() => unawaited(
      showAppSheet<void>(
        context,
        title: t.trips.sheet.editTitle,
        builder: (_) => TripSheet(
          view: view,
          onSaved: (_) {},
          onDelete: () async {
            final history = await repository.delete(trip);
            if (!context.mounted) return;
            showUndoSnackbar(
              context,
              message: t.common.deleted(name: trip.title),
              onUndo: () => unawaited(repository.restore(trip, history)),
            );
            onBack();
          },
        ),
      ),
    );

    final owner = switch (shownOwner.value) {
      null => me,
      final id => household?.memberById(id) ?? me,
    };
    final mine = owner == me;
    return AppScreen(
      title: trip.title,
      subtitle: [tripDatesLabel(view.start, view.end), ?destination].join(" · "),
      onBack: onBack,
      trailing: [AppIconButton(icon: AppIcons.pencilSimple, tooltip: t.trips.sheet.editTitle, onPressed: edit)],
      sideFirst: true,
      side: [
        SliverToBoxAdapter(
          child: TripWeatherSection(view: view, destination: destination),
        ),
        const SliverGap(AppSpacing.md),
        SliverToBoxAdapter(child: Text(t.trips.tags, style: context.typo.secondary)),
        const SliverGap(AppSpacing.xs),
        SliverToBoxAdapter(
          child: TripTagsField(trip: trip, memberId: me?.id),
        ),
        const SliverGap(AppSpacing.lg),
      ],
      slivers: [
        if (household?.others case final others? when others.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: AppChoicePicker<UuidValue?>(
              segments: [
                (null, t.trips.lists.mine),
                for (final other in others) (other.id, t.trips.lists.partner(name: other.name)),
              ],
              selected: mine ? null : owner?.id,
              onChanged: (value) => shownOwner.value = value,
            ),
          ),
          const SliverGap(AppSpacing.md),
        ],
        if ((owner, owner?.id) case (final owner?, final ownerId?))
          PackingListSection(
            trip: trip,
            tripEnd: view.end,
            tripId: id,
            owner: owner,
            ownerId: ownerId,
            mine: mine,
            onOpenRules: onOpenRules,
          ),
      ],
    );
  }
}
