import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../config/trips_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/settings_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/format_quantity.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_text_field.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/section_label.dart";
import "../../../widgets/sliver_error_view.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/packing_provider.dart";
import "../api/trips_repository.dart";
import "../utils/packing.dart";
import "../utils/packing_actions.dart";
import "../utils/trip_labels.dart";
import "add_medicines_button.dart";
import "packing_line_row.dart";
import "start_list_card.dart";

/// The packing list of [owner]: the start card while there is none, else progress, reserve and the lines by section.
/// Mine can be ticked off and changed.
class PackingListSection extends HookConsumerWidget {
  const PackingListSection({
    required this.trip,
    required this.tripEnd,
    required this.tripId,
    required this.owner,
    required this.ownerId,
    required this.mine,
    required this.onOpenRules,
    super.key,
  });

  final Trip trip;

  /// The last day, following the calendar event.
  final DateTime tripEnd;
  final String tripId;
  final Member owner;
  final UuidValue ownerId;
  final bool mine;

  /// "Dostosuj reguły": my packing rules.
  final VoidCallback onOpenRules;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.trips;
    // Only the lines still to pack: packed and left-out ones are hidden. Remembered on this phone.
    final onlyLeft = ref.watch(settingsProvider.select((settings) => settings.packingOnlyLeft));
    final addItem = useTextEditingController();
    final repository = ref.watch(tripsRepositoryProvider.notifier);
    final lines = ref.watch(packingListProvider(tripId, ownerId));
    final list = ref
        .watch(tripPackingProvider(tripId))
        .value
        ?.lists
        .where((list) => list.memberId == ownerId)
        .firstOrNull;
    final actions = PackingActions(context, ref, trip: trip, memberId: ownerId);

    Widget row(PackingLine line) => PackingLineRow(
      key: ValueKey(line.key),
      line: line,
      onPacked: mine ? (packed) => unawaited(repository.changeLine(trip, ownerId, line, packed: packed)) : null,
      onTap: mine ? () => actions.openLine(line) : null,
    );

    return SliverMainAxisGroup(
      slivers: [
        // Every tick works the list out again, which is an AsyncLoading that still has the previous lines: keep showing
        // them, or the list would collapse to the skeleton for a frame and lose its scroll position.
        ...switch (lines) {
          AsyncError(:final error, :final stackTrace) => [SliverErrorView(error, stackTrace: stackTrace)],
          AsyncValue(hasValue: true, value: null) when !mine => [
            SliverToBoxAdapter(
              child: Text(t.partnerEmpty(name: owner.name), style: context.typo.secondary),
            ),
          ],
          AsyncValue(hasValue: true, value: null) => [
            SliverToBoxAdapter(
              child: StartListCard(trip: trip, tripEnd: tripEnd, memberId: ownerId),
            ),
          ],
          AsyncValue(value: final all?) => [
            SliverToBoxAdapter(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  Text(switch (packingProgress(all)) {
                    (:final packed, :final total) => t.today.progress(packed: packed, total: total),
                  }, style: context.typo.section),
                  AppChip(
                    label: t.onlyLeft,
                    icon: AppIcons.listChecks,
                    selected: onlyLeft,
                    onTap: () => unawaited(ref.read(settingsProvider.notifier).setPackingOnlyLeft(enabled: !onlyLeft)),
                  ),
                ],
              ),
            ),
            if (mine) SliverToBoxAdapter(child: Text(t.listHint, style: context.typo.secondary)),
            const SliverGap(AppSpacing.sm),
            if (onlyLeft && leftToPack(all).isEmpty) ...[
              SliverToBoxAdapter(
                child: EmptyState(message: t.allPacked, icon: AppIcons.checkCircle),
              ),
              const SliverGap(AppSpacing.md),
            ],
            for (final lines in [if (onlyLeft) leftToPack(all) else all])
              for (final category in PackingCategory.values)
                if (lines.where((line) => line.category == category).toList() case final inCategory
                    when inCategory.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: SectionLabel(categoryName(category)),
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
                                // The row leaves (or is struck through) once the change is stored, so it never
                                // dismisses itself.
                                confirmDismiss: (_) async {
                                  unawaited(actions.removeLine(line));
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
        },
        if (mine) ...[
          const SliverGap(AppSpacing.md),
          SliverToBoxAdapter(
            child: AppTextField(
              controller: addItem,
              hint: t.addItem,
              textInputAction: TextInputAction.done,
              onSubmitted: (text) {
                if (text.trim().isEmpty) return;
                addItem.clear();
                unawaited(actions.addItem(text.trim()));
              },
            ),
          ),
          const SliverGap(AppSpacing.md),
          SliverToBoxAdapter(
            child: AddMedicinesButton(trip: trip, tripEnd: tripEnd, tripId: tripId, memberId: ownerId),
          ),
          SliverToBoxAdapter(
            child: AppButton(
              label: t.customize,
              icon: AppIcons.sliders,
              variant: AppButtonVariant.text,
              onPressed: onOpenRules,
            ),
          ),
          SliverToBoxAdapter(
            child: _CancelListButton(tripId: tripId, trip: trip, memberId: ownerId),
          ),
        ],
      ],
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
