import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/board_config.dart";
import "../../../config/spacing_config.dart";
import "../../../core/screen_awake.dart";
import "../../../hooks/use_keep_screen_on.dart";
import "../../../hooks/use_now.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../providers/household_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/window_size.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/person_avatar.dart";
import "../widgets/sync_pill.dart";
import "../widgets/today_overview.dart";

/// Board mode: the Today screen full screen for a tablet in the hallway, with a clock, the screen kept on and the
/// system bars hidden. Everything updates live as the other phone writes.
class BoardScreen extends HookConsumerWidget {
  const BoardScreen({
    required this.onExit,
    required this.onOpenRecipes,
    required this.onOpenDeadlines,
    required this.onOpenMedicine,
    required this.onOpenShopping,
    required this.onOpenSettlement,
    required this.onOpenReport,
    required this.calendarSlot,
    super.key,
  });

  final VoidCallback onExit;
  final VoidCallback onOpenRecipes;
  final VoidCallback onOpenDeadlines;
  final VoidCallback onOpenMedicine;
  final VoidCallback onOpenShopping;
  final VoidCallback onOpenSettlement;
  final VoidCallback onOpenReport;

  /// Today's events and tasks, from the calendar feature (composed in the route).
  final Widget calendarSlot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    useKeepScreenOn();
    useEffect(() {
      ScreenAwake.fullScreen(enabled: true).ignore();
      return () => ScreenAwake.fullScreen(enabled: false).ignore();
    }, const []);
    final now = useNow(BoardConfig.clockTick);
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
    final day = dateOnly(now);
    final compact = context.windowSize == WindowSize.compact;
    return ColoredBox(
      color: context.appColors.bg,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(compact ? AppSpacing.lg : AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            formatTime(now),
                            style: context.typo.screenTitle.copyWith(color: context.appColors.cobalt),
                          ),
                        ),
                        Text(
                          t.today.date(weekday: t.common.dates.weekdaysLong[day.weekday - 1], day: formatDay(day)),
                          style: context.typo.title,
                        ),
                        if (compact) ...[const Gap(AppSpacing.xs), const SyncPill()],
                      ],
                    ),
                  ),
                  if (!compact) const SyncPill(),
                  if (a != null && b != null) ...[
                    const Gap(AppSpacing.sm),
                    PersonAvatarPair(initialA: a.initial, initialB: b.initial, ringColor: context.appColors.bg),
                  ],
                  const Gap(AppSpacing.sm),
                  AppIconButton(icon: AppIcons.x, tooltip: t.today.board.exit, onPressed: onExit),
                ],
              ),
              const Gap(AppSpacing.xl),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => constraints.maxWidth >= BoardConfig.sideBySideWidth
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: BoardConfig.overviewFlex,
                              child: SingleChildScrollView(child: overview),
                            ),
                            const Gap(AppSpacing.xl),
                            Expanded(
                              flex: BoardConfig.calendarFlex,
                              child: SingleChildScrollView(child: calendarSlot),
                            ),
                          ],
                        )
                      : SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [overview, const Gap(AppSpacing.md), calendarSlot],
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
