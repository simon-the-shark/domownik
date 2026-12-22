import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/report_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../models/person_slot.dart";
import "../../../providers/active_deadlines_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/medicines_provider.dart";
import "../../../providers/month_expenses_provider.dart";
import "../../../providers/shopping_list_keys_provider.dart";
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
import "../../../widgets/module_tile.dart";
import "../../../widgets/module_tone.dart";
import "../../../widgets/status_badge.dart";

/// The month's balance, last month's report in its first days and the most urgent thing of each module. Shared by
/// the Today tab and board mode.
class TodayOverview extends ConsumerWidget {
  const TodayOverview({
    required this.onOpenRecipes,
    required this.onOpenDeadlines,
    required this.onOpenMedicine,
    required this.onOpenShopping,
    required this.onOpenSettlement,
    required this.onOpenReport,
    this.columns = 2,
    super.key,
  });

  final VoidCallback onOpenRecipes;
  final VoidCallback onOpenDeadlines;
  final VoidCallback onOpenMedicine;
  final VoidCallback onOpenShopping;
  final VoidCallback onOpenSettlement;

  /// Last month's report; its card shows during the first days of a month.
  final VoidCallback onOpenReport;

  /// Module tiles per row.
  final int columns;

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // No balance to show while A or B is missing (nobody joined yet, or they left).
        if (expenses != null && household != null && household.hasSettlingPair) ...[
          _BalanceHero(
            balanceA: balanceA(expenses, household.slotOf),
            count: expenses.length,
            household: household,
            onOpen: onOpenSettlement,
          ),
          const Gap(AppSpacing.md),
        ],
        if (day.day <= ReportConfig.todayCardDays) ...[
          AppCard(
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
          const Gap(AppSpacing.sm),
        ],
        for (var index = 0; index < tiles.length; index += columns) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var column = 0; column < columns; column++) ...[
                  if (column > 0) const Gap(AppSpacing.sm),
                  Expanded(child: index + column < tiles.length ? tiles[index + column] : const SizedBox.shrink()),
                ],
              ],
            ),
          ),
          const Gap(AppSpacing.sm),
        ],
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
    final a = household.memberBySlot(MemberSlot.a)?.name ?? "A";
    final b = household.memberBySlot(MemberSlot.b)?.name ?? "B";
    final partner = household.partner?.name ?? "";
    // Someone outside the settlement sees the balance between A and B.
    final (mine, label) = switch (household.slotOf(household.me?.id)) {
      null when balanceA == 0 => (0, t.othersSettled(a: a, b: b)),
      null => (balanceA, balanceA > 0 ? t.othersOwe(from: b, to: a) : t.othersOwe(from: a, to: b)),
      final slot => switch (slot == PersonSlot.b ? -balanceA : balanceA) {
        0 => (0, t.settled),
        final value when value > 0 => (value, t.owesYou(name: partner)),
        final value => (value, t.youOwe(name: partner)),
      },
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
