import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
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
import "../../../utils/dates.dart";
import "../../../utils/parse_id.dart";
import "../../../utils/trip_detection.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/error_view.dart";
import "../api/trips_provider.dart";
import "../api/trips_repository.dart";
import "../models/trip_view.dart";
import "../utils/trip_labels.dart";
import "../widgets/trip_card.dart";
import "../widgets/trip_sheet.dart";
import "trips_screen_fixtures.dart";

/// The trips: the ones coming up with my packing progress, calendar events that look like trips, and past ones.
class TripsScreen extends HookConsumerWidget {
  const TripsScreen({required this.onBack, required this.onOpenTrip, this.eventId, super.key});

  final VoidCallback onBack;
  final ValueChanged<String> onOpenTrip;

  /// Plan the trip for this calendar event right away (the button in the event) and open it.
  final String? eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.trips;
    final me = ref.watch(householdStateProvider).value?.me?.id;
    final trips = ref.watch(tripsProvider);
    final suggestions = ref.watch(tripSuggestionsProvider).value ?? const IListConst<CalendarEvent>([]);
    final repository = ref.watch(tripsRepositoryProvider.notifier);

    Future<void> plan(UuidValue eventId) async {
      final trip = await repository.fromEvent(eventId);
      if (trip != null && context.mounted) onOpenTrip(trip.id.toString());
    }

    useEffect(() {
      final id = eventId;
      if (id == null) return null;
      WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(plan(parseId(id))));
      return null;
    }, [eventId]);

    void add() => unawaited(
      showAppSheet<void>(
        context,
        title: t.sheet.newTitle,
        builder: (_) => TripSheet(view: null, onSaved: (trip) => onOpenTrip(trip.id.toString())),
      ),
    );

    List<Widget> list(List<TripView> views, {required bool interactive}) {
      final from = today();
      final upcoming = views.where((view) => !view.end.isBefore(from)).toList();
      final past = views.where((view) => view.end.isBefore(from)).toList().reversed.toList();
      Widget card(TripView view) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: TripCard(
          view: view,
          memberId: interactive ? me : null,
          onTap: interactive ? () => onOpenTrip(view.trip.id.toString()) : () {},
        ),
      );
      return [
        if (upcoming.isNotEmpty) ...[
          _Header(t.upcoming),
          SliverList.list(children: [for (final view in upcoming) card(view)]),
        ],
        if (past.isNotEmpty) ...[
          _Header(t.past),
          SliverList.list(children: [for (final view in past) card(view)]),
        ],
      ];
    }

    return AppScreen(
      title: t.title,
      leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: context.t.common.back, onPressed: onBack),
      trailing: [AppIconButton(icon: AppIcons.plus, tooltip: t.add, onPressed: add)],
      slivers: [
        if (suggestions.isNotEmpty) ...[
          _Header(t.suggestions.title),
          SliverList.list(
            children: [
              for (final event in suggestions)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _Suggestion(event: event, onPlan: () => unawaited(plan(event.id!))),
                ),
            ],
          ),
          const SliverGap(AppSpacing.sm),
        ],
        ...switch (trips) {
          AsyncError(:final error, :final stackTrace) => [
            SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace)),
          ],
          AsyncData(:final value) when value.isEmpty && suggestions.isEmpty => [
            SliverToBoxAdapter(
              child: EmptyState(message: t.empty, icon: AppIcons.suitcaseRolling, actionLabel: t.add, onAction: add),
            ),
          ],
          AsyncData(:final value) => list(value.toList(), interactive: true),
          _ => [Skeletonizer.sliver(child: SliverMainAxisGroup(slivers: list(tripsScreenFixture, interactive: false)))],
        },
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(label.toUpperCase(), style: context.typo.caption.copyWith(color: context.appColors.inkMuted)),
    ),
  );
}

/// A calendar event that looks like a trip, with the button that plans it.
class _Suggestion extends StatelessWidget {
  const _Suggestion({required this.event, required this.onPlan});

  final CalendarEvent event;
  final VoidCallback onPlan;

  @override
  Widget build(BuildContext context) {
    final t = context.t.trips.suggestions;
    final days = eventDays(event);
    return AppCard(
      color: context.appColors.cobaltSoft,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: context.typo.bodyStrong.copyWith(color: context.appColors.onCobaltSoft)),
                Text(
                  [tripDatesLabel(days.start, days.end), ?event.place].join(" · "),
                  style: context.typo.secondary.copyWith(color: context.appColors.onCobaltSoft),
                ),
                Text(t.hint, style: context.typo.caption.copyWith(color: context.appColors.onCobaltSoft)),
              ],
            ),
          ),
          const Gap(AppSpacing.sm),
          AppButton(label: t.plan, size: AppButtonSize.small, onPressed: onPlan),
        ],
      ),
    );
  }
}
