import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../providers/household_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/person_avatar.dart";
import "../widgets/sync_pill.dart";
import "../widgets/today_overview.dart";

/// The day at a glance: the month's balance, the most urgent thing of each module, today's calendar and tasks. Board mode
/// shows the same full screen on a tablet.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({
    required this.onOpenRecipes,
    required this.onOpenDeadlines,
    required this.onOpenMedicine,
    required this.onOpenShopping,
    required this.onOpenSettlement,
    required this.onOpenReport,
    required this.onOpenSearch,
    required this.onCamera,
    required this.calendarSlot,
    required this.tripSlot,
    required this.apartmentSlot,
    required this.notesSlot,
    super.key,
  });

  final VoidCallback onOpenRecipes;
  final VoidCallback onOpenDeadlines;
  final VoidCallback onOpenMedicine;
  final VoidCallback onOpenShopping;
  final VoidCallback onOpenSettlement;

  /// Last month's report; its card shows during the first days of a month.
  final VoidCallback onOpenReport;
  final VoidCallback onOpenSearch;

  /// The camera button in the header: one photo, then the form for what it shows.
  final VoidCallback onCamera;

  /// Today's events and tasks, from the calendar feature (composed in the route).
  final Widget calendarSlot;

  /// The coming trip and my packing, from the trips feature (composed in the route); empty when none is near.
  final Widget tripSlot;

  /// The apartment's balance with the housing community, from the apartment feature; empty until ToMojDom is
  /// connected.
  final Widget apartmentSlot;

  /// The notes chosen for Dziś, from the notes feature (composed in the route); empty when there are none.
  final Widget notesSlot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final day = today();
    final household = ref.watch(householdStateProvider).value;
    final a = household?.memberBySlot(MemberSlot.a);
    final b = household?.memberBySlot(MemberSlot.b);
    final overview = TodayOverview(
      onOpenRecipes: onOpenRecipes,
      onOpenDeadlines: onOpenDeadlines,
      onOpenMedicine: onOpenMedicine,
      onOpenShopping: onOpenShopping,
      onOpenSettlement: onOpenSettlement,
      onOpenReport: onOpenReport,
    );
    return AppScreen(
      title: t.today.title,
      subtitle: t.today.date(weekday: t.common.dates.weekdaysLong[day.weekday - 1], day: formatDay(day)),
      subtitleTrailing: const SyncPill(),
      titleColor: context.appColors.cobalt,
      trailing: [
        AppIconButton(icon: AppIcons.magnifyingGlass, tooltip: t.search.button, onPressed: onOpenSearch),
        if (a != null && b != null)
          PersonAvatarPair(initialA: a.initial, initialB: b.initial, ringColor: context.appColors.bg),
        AppIconButton(icon: AppIcons.camera, tooltip: t.common.camera, onPressed: onCamera, filled: true),
      ],
      slivers: [
        SliverToBoxAdapter(child: overview),
        const SliverGap(AppSpacing.sm),
        SliverToBoxAdapter(child: tripSlot),
        SliverToBoxAdapter(child: apartmentSlot),
        SliverToBoxAdapter(child: notesSlot),
      ],
      side: [SliverToBoxAdapter(child: calendarSlot)],
    );
  }
}
