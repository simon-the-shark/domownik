import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_today.dart";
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
import "../../../widgets/section_label.dart";
import "../../../widgets/sliver_cards.dart";
import "../../../widgets/sliver_error_view.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/trips_provider.dart";
import "../api/trips_repository.dart";
import "../models/trip_view.dart";
import "../providers/dismissed_suggestions_provider.dart";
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
    // The rows below count the days from today.
    useToday();
    final me = ref.watch(householdStateProvider).value?.me?.id;
    final trips = ref.watch(tripsProvider);
    final suggestions = ref.watch(tripSuggestionsProvider).value ?? const IListConst<CalendarEvent>([]);
    final repository = ref.watch(tripsRepositoryProvider.notifier);
    final dismissed = ref.watch(dismissedSuggestionsProvider.notifier);

    Future<void> plan(UuidValue eventId) async {
      final trip = await repository.fromEvent(eventId);
      if (trip != null && context.mounted) onOpenTrip(trip.id.toString());
    }

    Future<void> dismiss(CalendarEvent event) async {
      final id = event.id.toString();
      await dismissed.dismiss(id);
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: t.suggestions.dismissed(title: event.title),
        onUndo: () => unawaited(dismissed.restore(id)),
      );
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
      Widget card(TripView view) => TripCard(
        key: ValueKey(view.trip.id),
        view: view,
        memberId: interactive ? me : null,
        onTap: interactive ? () => onOpenTrip(view.trip.id.toString()) : () {},
      );
      return [
        if (upcoming.isNotEmpty) ...[
          _Header(t.upcoming),
          SliverCards(children: [for (final view in upcoming) card(view)]),
        ],
        if (past.isNotEmpty) ...[
          _Header(t.past),
          SliverCards(children: [for (final view in past) card(view)]),
        ],
      ];
    }

    return AppScreen(
      title: t.title,
      onBack: onBack,
      wide: true,
      trailing: [AppIconButton(icon: AppIcons.plus, tooltip: t.add, onPressed: add)],
      slivers: [
        if (suggestions.isNotEmpty) ...[
          _Header(t.suggestions.title),
          SliverCards(
            children: [
              for (final event in suggestions)
                _Suggestion(
                  event: event,
                  onPlan: () => unawaited(plan(event.id!)),
                  onDismiss: () => unawaited(dismiss(event)),
                ),
            ],
          ),
          const SliverGap(AppSpacing.sm),
        ],
        ...switch (trips) {
          AsyncError(:final error, :final stackTrace) => [SliverErrorView(error, stackTrace: stackTrace)],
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
      child: SectionLabel(label),
    ),
  );
}

/// A calendar event that looks like a trip, with the buttons that plan it or say it is none.
class _Suggestion extends StatelessWidget {
  const _Suggestion({required this.event, required this.onPlan, required this.onDismiss});

  final CalendarEvent event;
  final VoidCallback onPlan;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final t = context.t.trips.suggestions;
    final days = eventDays(event);
    return AppCard(
      color: context.appColors.cobaltSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(event.title, style: context.typo.bodyStrong.copyWith(color: context.appColors.onCobaltSoft)),
          Text(
            [tripDatesLabel(days.start, days.end), ?event.place].join(" · "),
            style: context.typo.secondary.copyWith(color: context.appColors.onCobaltSoft),
          ),
          Text(t.hint, style: context.typo.caption.copyWith(color: context.appColors.onCobaltSoft)),
          const Gap(AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              AppButton(label: t.plan, size: AppButtonSize.small, onPressed: onPlan),
              AppButton(
                label: t.dismiss,
                size: AppButtonSize.small,
                variant: AppButtonVariant.text,
                onPressed: onDismiss,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
