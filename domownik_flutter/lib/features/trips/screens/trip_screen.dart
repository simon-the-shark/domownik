import "dart:async";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../config/trips_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../providers/household_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/format_quantity.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_choice_picker.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/app_text_field.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/packing_provider.dart";
import "../api/trips_provider.dart";
import "../api/trips_repository.dart";
import "../hooks/use_weather_refresh.dart";
import "../models/trip_view.dart";
import "../utils/packing.dart";
import "../utils/trip_labels.dart";
import "../widgets/line_sheet.dart";
import "../widgets/manual_weather_sheet.dart";
import "../widgets/outdoor_hours_sheet.dart";
import "../widgets/packing_line_row.dart";
import "../widgets/trip_sheet.dart";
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
    final loadingWeather = useState(false);
    // Only the lines still to pack: packed and left-out ones are hidden.
    final onlyLeft = useState(false);
    final addItem = useTextEditingController();

    final destination = useWeatherRefresh(view, repository);

    if (viewAsync case AsyncError(:final error, :final stackTrace)) {
      return AppScreen(
        title: t.trips.title,
        leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: t.common.back, onPressed: onBack),
        slivers: [SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace))],
      );
    }
    if (view == null) {
      final loading = viewAsync.isLoading;
      return AppScreen(
        title: loading ? tripsScreenFixture.first.trip.title : t.trips.title,
        leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: t.common.back, onPressed: onBack),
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
    final days = tripDayCount(view.start, view.end);

    Future<void> refreshWeather() async {
      loadingWeather.value = true;
      try {
        await repository.refreshWeather(view, force: true);
      } on WebFetchException catch (e) {
        if (context.mounted) {
          showUndoSnackbar(
            context,
            message: e.reason == WebFetchError.notFound
                ? t.trips.weather.notFound(place: destination ?? "")
                : t.trips.weather.failed,
          );
        }
      } on Exception {
        if (context.mounted) showUndoSnackbar(context, message: t.trips.weather.failed);
      } finally {
        if (context.mounted) loadingWeather.value = false;
      }
    }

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

    void setWeather() => unawaited(
      showAppSheet<void>(
        context,
        title: t.trips.weather.manualTitle,
        builder: (_) => ManualWeatherSheet(
          onSave: (weather, {required rain, required snow}) =>
              unawaited(repository.setManualWeather(trip, weather, rain: rain, snow: snow)),
        ),
      ),
    );

    void setOutdoorHours() => unawaited(
      showAppSheet<void>(
        context,
        title: t.trips.outdoor.title,
        builder: (_) => OutdoorHoursSheet(
          from: trip.outdoorFrom,
          to: trip.outdoorTo,
          onSave: (hours) => unawaited(repository.setOutdoorHours(view, hours)),
        ),
      ),
    );

    final tags = tripTags(trip);
    void toggleTag(String tag) {
      final next = tags.any((own) => own.toLowerCase() == tag.toLowerCase())
          ? tags.where((own) => own.toLowerCase() != tag.toLowerCase()).toList()
          : [...tags, tag];
      unawaited(repository.save(trip.copyWith(tags: next.isEmpty ? null : next.join("\n")), before: trip));
    }

    final choices = tagChoices(
      ref.watch(packingRulesProvider).value ?? const IListConst<PackingRule>([]),
      me?.id,
      tags,
    );

    final owner = switch (shownOwner.value) {
      null => me,
      final id => household?.memberById(id) ?? me,
    };
    final mine = owner == me;
    return AppScreen(
      title: trip.title,
      subtitle: [tripDatesLabel(view.start, view.end), ?destination].join(" · "),
      leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: t.common.back, onPressed: onBack),
      trailing: [AppIconButton(icon: AppIcons.pencilSimple, tooltip: t.trips.sheet.editTitle, onPressed: edit)],
      slivers: [
        SliverToBoxAdapter(
          child: WeatherCard(
            trip: trip,
            days: days,
            loading: loadingWeather.value,
            onRefresh: destination == null ? null : () => unawaited(refreshWeather()),
            onSetManually: setWeather,
            onOutdoorHours: setOutdoorHours,
          ),
        ),
        const SliverGap(AppSpacing.md),
        SliverToBoxAdapter(child: Text(t.trips.tags, style: context.typo.secondary)),
        const SliverGap(AppSpacing.xs),
        SliverToBoxAdapter(
          child: Wrap(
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
          ),
        ),
        const SliverGap(AppSpacing.lg),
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
        if (owner?.id case final ownerId?)
          ..._listSlivers(
            context,
            ref,
            view: view,
            ownerId: ownerId,
            owner: owner,
            mine: mine,
            household: household,
            onlyLeft: onlyLeft,
          ),
        if (mine && me != null) ...[
          const SliverGap(AppSpacing.md),
          SliverToBoxAdapter(
            child: AppTextField(
              controller: addItem,
              hint: t.trips.addItem,
              textInputAction: TextInputAction.done,
              onSubmitted: (text) {
                if (text.trim().isEmpty) return;
                addItem.clear();
                unawaited(_addItem(context, ref, trip, me.id!, text.trim()));
              },
            ),
          ),
          const SliverGap(AppSpacing.md),
          SliverToBoxAdapter(
            child: AppButton(
              label: t.trips.customize,
              icon: AppIcons.sliders,
              variant: AppButtonVariant.text,
              onPressed: onOpenRules,
            ),
          ),
          SliverToBoxAdapter(
            child: _CancelListButton(tripId: id, trip: trip, memberId: me.id!),
          ),
        ],
      ],
    );
  }

  /// The list of [ownerId]: the start card while there is none, else progress, reserve and the lines by section.
  List<Widget> _listSlivers(
    BuildContext context,
    WidgetRef ref, {
    required TripView view,
    required UuidValue ownerId,
    required Member? owner,
    required bool mine,
    required HouseholdState? household,
    required ValueNotifier<bool> onlyLeft,
  }) {
    final t = context.t.trips;
    final trip = view.trip;
    final repository = ref.read(tripsRepositoryProvider.notifier);
    final lines = ref.watch(packingListProvider(id, ownerId));
    final list = ref.watch(tripPackingProvider(id)).value?.lists.where((list) => list.memberId == ownerId).firstOrNull;
    Widget row(PackingLine line) => PackingLineRow(
      key: ValueKey(line.key),
      line: line,
      onPacked: mine ? (packed) => unawaited(repository.changeLine(trip, ownerId, line, packed: packed)) : null,
      onTap: mine ? () => _openLine(context, ref, trip, ownerId, line) : null,
    );

    // Every tick works the list out again, which is an AsyncLoading that still has the previous lines: keep showing
    // them, or the list would collapse to the skeleton for a frame and lose its scroll position.
    return switch (lines) {
      AsyncError(:final error, :final stackTrace) => [
        SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace)),
      ],
      AsyncValue(hasValue: true, value: null) when !mine => [
        SliverToBoxAdapter(
          child: Text(t.partnerEmpty(name: owner?.name ?? ""), style: context.typo.secondary),
        ),
      ],
      AsyncValue(hasValue: true, value: null) => [
        SliverToBoxAdapter(
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.start.title, style: context.typo.section),
                const Gap(AppSpacing.xs),
                Text(t.start.hint, style: context.typo.secondary),
                const Gap(AppSpacing.md),
                AppButton(
                  label: t.start.button,
                  icon: AppIcons.suitcaseRolling,
                  onPressed: () => unawaited(repository.startList(trip, ownerId)),
                ),
              ],
            ),
          ),
        ),
      ],
      AsyncValue(value: final all?) => [
        SliverToBoxAdapter(
          child: Row(
            children: [
              Expanded(
                child: Text(switch (packingProgress(all)) {
                  (:final packed, :final total) => t.today.progress(packed: packed, total: total),
                }, style: context.typo.section),
              ),
              const Gap(AppSpacing.sm),
              AppChip(
                label: t.onlyLeft,
                icon: AppIcons.listChecks,
                selected: onlyLeft.value,
                onTap: () => onlyLeft.value = !onlyLeft.value,
              ),
            ],
          ),
        ),
        if (mine) SliverToBoxAdapter(child: Text(t.listHint, style: context.typo.secondary)),
        const SliverGap(AppSpacing.sm),
        if (onlyLeft.value && leftToPack(all).isEmpty) ...[
          SliverToBoxAdapter(
            child: EmptyState(message: t.allPacked, icon: AppIcons.checkCircle),
          ),
          const SliverGap(AppSpacing.md),
        ],
        for (final lines in [if (onlyLeft.value) leftToPack(all) else all])
          for (final category in PackingCategory.values)
            if (lines.where((line) => line.category == category).toList() case final inCategory
                when inCategory.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Text(
                    categoryName(category).toUpperCase(),
                    style: context.typo.caption.copyWith(color: context.appColors.inkMuted),
                  ),
                ),
              ),
              if (mine && category == PackingCategory.diabetes && list != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final reserve in TripsConfig.supplyReserves)
                          AppChip(
                            label: t.reserve(value: formatQuantity(reserve, null)),
                            selected: list.supplyReserve == reserve,
                            onTap: () => unawaited(repository.setReserve(list, reserve)),
                          ),
                      ],
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                  child: Column(
                    children: [
                      for (final line in inCategory)
                        if (mine && !line.skipped)
                          Dismissible(
                            key: ValueKey(line.key),
                            direction: DismissDirection.endToStart,
                            background: const _RemoveBackground(),
                            // The row leaves (or is struck through) once the change is stored, so it never dismisses itself.
                            confirmDismiss: (_) async {
                              unawaited(_removeLine(context, ref, trip, ownerId, line));
                              return false;
                            },
                            child: row(line),
                          )
                        else
                          row(line),
                    ],
                  ),
                ),
              ),
              const SliverGap(AppSpacing.md),
            ],
      ],
      _ => [
        Skeletonizer.sliver(
          child: SliverToBoxAdapter(
            child: AppCard(child: Text(t.start.hint, style: context.typo.secondary)),
          ),
        ),
      ],
    };
  }

  void _openLine(BuildContext context, WidgetRef ref, Trip trip, UuidValue me, PackingLine line) {
    final t = context.t.trips;
    final repository = ref.read(tripsRepositoryProvider.notifier);
    final rule = line.rule;
    final item = line.item;

    void learn(String message, String action, PackingRule Function() learned) {
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: message,
        actionLabel: action,
        onUndo: () async {
          await repository.saveRule(learned(), before: rule?.rule);
          if (context.mounted) showUndoSnackbar(context, message: t.learn.learned);
        },
      );
    }

    unawaited(
      showAppSheet<void>(
        context,
        title: line.name,
        builder: (_) => LineSheet(
          line: line,
          onQuantity: (quantity) async {
            await repository.changeLine(trip, me, line, quantity: quantity);
            if (rule == null) return;
            learn(
              t.learn.quantity(name: line.name, n: quantity, computed: line.computed),
              t.learn.always,
              () => learnedQuantity(rule, line, quantity, me, clock.now().toUtc()),
            );
          },
          onSkipped: (skipped) async {
            await repository.changeLine(trip, me, line, skipped: skipped);
            if (!skipped || rule == null) return;
            learn(t.learn.skipped(name: line.name), t.learn.never, () => learnedSkip(rule, me, clock.now().toUtc()));
          },
          onReset: line.changed && item != null && line.reason is! ManualReason
              ? () => unawaited(repository.resetQuantity(item))
              : null,
          onDelete: item != null && line.reason is ManualReason
              ? () => _removeLine(context, ref, trip, me, line)
              : null,
        ),
      ),
    );
  }

  /// Swiped away: an item added by hand is deleted, any other line is left out. Both can be undone.
  Future<void> _removeLine(BuildContext context, WidgetRef ref, Trip trip, UuidValue me, PackingLine line) async {
    final repository = ref.read(tripsRepositoryProvider.notifier);
    final item = line.item;
    if (item != null && line.reason is ManualReason) {
      await repository.deleteItem(item);
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: context.t.common.deleted(name: line.name),
        onUndo: () => unawaited(repository.restoreItem(item)),
      );
      return;
    }
    await repository.changeLine(trip, me, line, skipped: true);
    if (!context.mounted) return;
    showUndoSnackbar(
      context,
      message: context.t.trips.learn.skipped(name: line.name),
      onUndo: () => unawaited(repository.changeLine(trip, me, line, skipped: false)),
    );
  }

  /// Adds an item by hand to my list and offers to add it to every trip from now on.
  Future<void> _addItem(BuildContext context, WidgetRef ref, Trip trip, UuidValue me, String name) async {
    final t = context.t.trips;
    final repository = ref.read(tripsRepositoryProvider.notifier);
    await repository.startList(trip, me);
    final item = await repository.addItem(trip, me, name, PackingCategory.other, 1);
    if (!context.mounted) return;
    showUndoSnackbar(
      context,
      message: t.learn.added(name: name),
      actionLabel: t.learn.everyTrip,
      onUndo: () async {
        await repository.saveRule(
          PackingRule(
            name: name,
            category: PackingCategory.other,
            amount: 1,
            memberId: me,
            updatedAt: clock.now().toUtc(),
          ),
        );
        // The rule now puts it on this list too.
        await repository.deleteItem(item);
        if (context.mounted) showUndoSnackbar(context, message: t.learn.learned);
      },
    );
  }
}

/// Behind a line swiped to the left: what letting go does.
class _RemoveBackground extends StatelessWidget {
  const _RemoveBackground();

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return ColoredBox(
      color: c.dangerSoft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Icon(AppIcons.trash, color: c.onDangerSoft, size: AppSizes.icon),
        ),
      ),
    );
  }
}

/// "Nie pakuję się": drops my packing list, with undo. Nothing while I have no list.
class _CancelListButton extends ConsumerWidget {
  const _CancelListButton({required this.tripId, required this.trip, required this.memberId});

  final String tripId;
  final Trip trip;
  final UuidValue memberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(packingListProvider(tripId, memberId)).value == null) return const SizedBox.shrink();
    final t = context.t.trips;
    final repository = ref.watch(tripsRepositoryProvider.notifier);
    return AppButton(
      label: t.cancelList,
      icon: AppIcons.x,
      variant: AppButtonVariant.text,
      onPressed: () async {
        final history = await repository.cancelList(trip, memberId);
        if (!context.mounted) return;
        showUndoSnackbar(context, message: t.listCancelled, onUndo: () => unawaited(repository.restoreList(history)));
      },
    );
  }
}
