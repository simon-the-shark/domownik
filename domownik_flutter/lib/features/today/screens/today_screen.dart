import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/report_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../providers/active_deadlines_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/medicines_provider.dart";
import "../../../providers/month_expenses_provider.dart";
import "../../../providers/shopping_list_keys_provider.dart";
import "../../../providers/sync_status_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/deadline_labels.dart";
import "../../../utils/expense_split.dart";
import "../../../utils/medicine_dates.dart";
import "../../../utils/money.dart";
import "../../../utils/month_key.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/module_tile.dart";
import "../../../widgets/module_tone.dart";
import "../../../widgets/person_avatar.dart";
import "../../../widgets/status_badge.dart";

/// The day at a glance: the month's balance, the most urgent thing of each module, today's calendar and tasks.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({
    required this.onOpenRecipes,
    required this.onOpenDeadlines,
    required this.onOpenMedicine,
    required this.onOpenShopping,
    required this.onOpenSettlement,
    required this.onOpenReport,
    required this.onOpenSearch,
    required this.calendarSlot,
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

  /// Today's events and tasks, from the calendar feature (composed in the route).
  final Widget calendarSlot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final day = today();
    final household = ref.watch(householdStateProvider).value;
    final next = ref.watch(activeDeadlinesProvider).value?.firstOrNull;
    final nextDays = next == null ? null : daysFromToday(readDay(next.dueOn));
    final medicines = ref.watch(medicinesProvider).value ?? const IListConst<Medicine>([]);
    final purchase = nextMedicinePurchase(medicines);
    final purchaseDays = purchase == null ? null : daysFromToday(readDay(purchase.nextPurchaseOn!));
    final expired = expiredMedicineCount(medicines);
    final shopping = ref.watch(shoppingListKeysProvider).value?.length;
    final expenses = ref.watch(monthExpensesProvider(monthKey(day))).value;
    final tiles = [
      ModuleTile(
        tone: ModuleTone.deadlines,
        icon: AppIcons.shieldCheck,
        title: next?.title ?? t.today.modules.deadlines,
        status: next == null ? t.today.modules.deadlinesEmpty : formatDay(readDay(next.dueOn)),
        badge: nextDays != null && nextDays <= deadlineWarningDays
            ? StatusBadge(
                label: nextDays < 0 ? t.deadlines.overdue : t.common.inDays(n: nextDays),
                tone: nextDays < 0 ? StatusTone.danger : StatusTone.warning,
              )
            : null,
        onTap: onOpenDeadlines,
      ),
      ModuleTile(
        tone: ModuleTone.medicine,
        icon: purchase == null ? AppIcons.firstAidKit : AppIcons.drop,
        title: purchase?.name ?? t.today.modules.medicine,
        status: purchase == null
            ? t.today.modules.medicineEmpty
            : t.today.modules.medicinePurchase(when: t.common.inDays(n: purchaseDays!)),
        badge: expired > 0
            ? StatusBadge(
                label: t.today.modules.medicineExpired(n: expired),
                tone: StatusTone.danger,
              )
            : null,
        onTap: onOpenMedicine,
      ),
      ModuleTile(
        tone: ModuleTone.kitchen,
        icon: AppIcons.cookingPot,
        title: t.today.modules.recipes,
        status: t.today.modules.recipesStatus,
        onTap: onOpenRecipes,
      ),
      ModuleTile(
        tone: ModuleTone.neutral,
        icon: AppIcons.basket,
        title: t.today.modules.shopping,
        status: shopping == null || shopping == 0
            ? t.today.modules.shoppingEmpty
            : t.today.modules.shoppingCount(n: shopping),
        onTap: onOpenShopping,
      ),
    ];
    final a = household?.memberBySlot(MemberSlot.a);
    final b = household?.memberBySlot(MemberSlot.b);
    return AppScreen(
      title: t.today.title,
      subtitle: t.today.date(weekday: t.common.dates.weekdaysLong[day.weekday - 1], day: formatDay(day)),
      titleColor: context.appColors.cobalt,
      trailing: [
        const _SyncPill(),
        AppIconButton(icon: AppIcons.magnifyingGlass, tooltip: t.search.button, onPressed: onOpenSearch),
        if (a != null && b != null)
          PersonAvatarPair(initialA: a.initial, initialB: b.initial, ringColor: context.appColors.bg),
      ],
      slivers: [
        if (expenses != null && household != null) ...[
          SliverToBoxAdapter(
            child: _BalanceHero(
              balanceA: balanceA(expenses, household.slotOf),
              count: expenses.length,
              household: household,
              onOpen: onOpenSettlement,
            ),
          ),
          const SliverGap(AppSpacing.md),
        ],
        if (day.day <= ReportConfig.todayCardDays) ...[
          SliverToBoxAdapter(
            child: AppCard(
              onTap: onOpenReport,
              semanticLabel: t.today.report.title(month: formatMonthYear(DateTime(day.year, day.month - 1))),
              child: Row(
                children: [
                  Icon(AppIcons.chartBar, size: AppSizes.icon, color: context.appColors.inkMuted),
                  const Gap(AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.today.report.title(month: formatMonthYear(DateTime(day.year, day.month - 1))),
                          style: context.typo.bodyStrong,
                        ),
                        Text(t.today.report.hint, style: context.typo.secondary),
                      ],
                    ),
                  ),
                  Icon(AppIcons.caretRight, size: AppSizes.iconSmall, color: context.appColors.inkMuted),
                ],
              ),
            ),
          ),
          const SliverGap(AppSpacing.sm),
        ],
        for (var index = 0; index < tiles.length; index += _columns) ...[
          SliverToBoxAdapter(
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var column = 0; column < _columns; column++) ...[
                    if (column > 0) const Gap(AppSpacing.sm),
                    Expanded(child: index + column < tiles.length ? tiles[index + column] : const SizedBox.shrink()),
                  ],
                ],
              ),
            ),
          ),
          const SliverGap(AppSpacing.sm),
        ],
        const SliverGap(AppSpacing.sm),
        SliverToBoxAdapter(child: calendarSlot),
      ],
    );
  }
}

class _BalanceHero extends StatelessWidget {
  const _BalanceHero({required this.balanceA, required this.count, required this.household, required this.onOpen});

  final int balanceA;
  final int count;
  final HouseholdState household;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.t.today.balance;
    final c = context.appColors;
    final meIsA = household.me?.slot != MemberSlot.b;
    final mine = meIsA ? balanceA : -balanceA;
    final partner = household.partner?.name ?? "";
    final label = switch (mine) {
      0 => t.settled,
      > 0 => t.owesYou(name: partner),
      _ => t.youOwe(name: partner),
    };
    return AppCard(
      color: c.cobaltSoft,
      onTap: onOpen,
      semanticLabel: "$label ${formatMoney(mine.abs())}",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.typo.bodyStrong.copyWith(color: c.onCobaltSoft)),
          Text(formatMoney(mine.abs()), style: context.typo.amount.copyWith(color: c.cobalt)),
          const Gap(AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  t.monthSoFar(month: context.t.common.dates.months[today().month - 1], n: count),
                  style: context.typo.secondary.copyWith(color: c.onCobaltSoft),
                ),
              ),
              AppButton(
                label: t.open,
                icon: AppIcons.caretRight,
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                onPressed: onOpen,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SyncPill extends ConsumerWidget {
  const _SyncPill();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.today.sync;
    final c = context.appColors;
    final (icon, label) = switch (ref.watch(syncStatusProvider)) {
      SyncStatus.synced => (AppIcons.cloudCheck, t.synced),
      SyncStatus.pending => (AppIcons.arrowsClockwise, t.pending),
      SyncStatus.offline => (AppIcons.cloudSlash, t.offline),
    };
    return Semantics(
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(color: c.surfaceSunk, borderRadius: BorderRadius.circular(AppRadius.full)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
          child: ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: AppSizes.iconSmall, color: c.inkMuted),
                const Gap(AppSpacing.xs),
                Text(label, style: context.typo.caption.copyWith(color: c.inkMuted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _columns = 2;
