import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/report_config.dart";
import "../../../config/spacing_config.dart";
import "../../../hooks/use_today.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../providers/active_deadlines_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/medicines_provider.dart";
import "../../../providers/month_balance_provider.dart";
import "../../../providers/month_expenses_provider.dart";
import "../../../providers/shopping_list_keys_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/balance_label.dart";
import "../../../utils/dates.dart";
import "../../../utils/deadline_labels.dart";
import "../../../utils/expense_currency.dart";
import "../../../utils/medicine_dates.dart";
import "../../../utils/money.dart";
import "../../../utils/month_key.dart";
import "../../../widgets/amount_text.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/module_tile.dart";
import "../../../widgets/module_tone.dart";
import "../../../widgets/status_badge.dart";
import "../../../widgets/until_read.dart";

/// The month's balance, last month's report in its first days and the most urgent thing of each module. Shared by
/// the Today tab and board mode.
class TodayOverview extends HookConsumerWidget {
  const TodayOverview({
    required this.onOpenRecipes,
    required this.onOpenDeadlines,
    required this.onOpenMedicine,
    required this.onOpenShopping,
    required this.onOpenSettlement,
    required this.onOpenReport,
    super.key,
  });

  final VoidCallback onOpenRecipes;
  final VoidCallback onOpenDeadlines;
  final VoidCallback onOpenMedicine;
  final VoidCallback onOpenShopping;
  final VoidCallback onOpenSettlement;

  /// Last month's report; its card shows during the first days of a month.
  final VoidCallback onOpenReport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final day = useToday();
    final household = ref.watch(householdStateProvider).value;
    final deadlines = ref.watch(activeDeadlinesProvider);
    final next = deadlines.value?.firstOrNull;
    final nextDays = next == null ? null : daysFromToday(readDay(next.dueOn));
    final cabinet = ref.watch(medicinesProvider);
    final medicines = cabinet.value ?? const IListConst<Medicine>([]);
    final purchase = nextMedicinePurchase(medicines);
    final purchaseDays = purchase == null ? null : daysFromToday(readDay(purchase.nextPurchaseOn!));
    final expired = expiredMedicineCount(medicines);
    final list = ref.watch(shoppingListKeysProvider);
    final shopping = list.value?.length;
    final expenses = ref.watch(monthExpensesProvider(monthKey(day))).value;
    final balance = ref.watch(monthBalanceProvider(monthKey(day))).value;
    // Expenses kept in a foreign currency are settled in it, apart from this balance.
    final zloty = expenses == null ? null : zlotyExpenses(expenses).toList();
    final tiles = [
      UntilRead(
        read: deadlines.hasValue || !deadlines.isLoading,
        child: ModuleTile(
          tone: ModuleTone.deadlines,
          icon: AppIcons.shieldCheck,
          title: next?.title ?? t.today.modules.deadlines,
          status: next == null ? t.today.modules.deadlinesEmpty : formatDay(readDay(next.dueOn)),
          badge: nextDays != null && nextDays <= deadlineWarningDays
              ? StatusBadge(label: formatDueIn(nextDays), tone: nextDays < 0 ? StatusTone.danger : StatusTone.warning)
              : null,
          onTap: onOpenDeadlines,
        ),
      ),
      UntilRead(
        read: cabinet.hasValue || !cabinet.isLoading,
        child: ModuleTile(
          tone: ModuleTone.medicine,
          icon: purchase == null ? AppIcons.firstAidKit : AppIcons.drop,
          title: purchase?.name ?? t.today.modules.medicine,
          status: purchase == null
              ? t.today.modules.medicineEmpty
              : t.today.modules.medicinePurchase(when: formatDueIn(purchaseDays!)),
          badge: expired > 0
              ? StatusBadge(
                  label: t.today.modules.medicineExpired(n: expired),
                  tone: StatusTone.danger,
                )
              : null,
          onTap: onOpenMedicine,
        ),
      ),
      ModuleTile(
        tone: ModuleTone.kitchen,
        icon: AppIcons.cookingPot,
        title: t.today.modules.recipes,
        status: t.today.modules.recipesStatus,
        onTap: onOpenRecipes,
      ),
      UntilRead(
        read: list.hasValue || !list.isLoading,
        child: ModuleTile(
          tone: ModuleTone.neutral,
          icon: AppIcons.basket,
          title: t.today.modules.shopping,
          status: shopping == null || shopping == 0
              ? t.today.modules.shoppingEmpty
              : t.today.modules.shoppingCount(n: shopping),
          onTap: onOpenShopping,
        ),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // No balance to show while A or B is missing (nobody joined yet, or they left).
        if (zloty != null && balance != null && household != null && household.hasSettlingPair) ...[
          _BalanceHero(balanceA: balance.balanceA, count: zloty.length, household: household, onOpen: onOpenSettlement),
          const Gap(AppSpacing.md),
        ],
        if (day.day <= ReportConfig.todayCardDays) ...[
          AppCard(
            onTap: onOpenReport,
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
        _Tiles(tiles),
      ],
    );
  }
}

/// Two tiles side by side, or one below the other when a big system font needs the whole width.
class _Tiles extends StatelessWidget {
  const _Tiles(this.tiles);

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final tileMin = MediaQuery.textScalerOf(context).scale(AppSizes.moduleTileMin);
      final columns = constraints.maxWidth >= tileMin * 2 + AppSpacing.sm ? 2 : 1;
      return Column(
        children: [
          for (var start = 0; start < tiles.length; start += columns) ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, tile) in tiles.skip(start).take(columns).indexed) ...[
                    if (index > 0) const Gap(AppSpacing.sm),
                    Expanded(child: tile),
                  ],
                ],
              ),
            ),
            const Gap(AppSpacing.sm),
          ],
        ],
      );
    },
  );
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
    final (amount: mine, :label) = balanceLabel(balanceA, household);
    return AppCard(
      color: c.cobaltSoft,
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.typo.bodyStrong.copyWith(color: c.onCobaltSoft)),
          AmountText(formatMoney(mine.abs()), style: context.typo.amount.copyWith(color: c.cobalt)),
          const Gap(AppSpacing.xs),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  t.monthSoFar(month: context.t.common.dates.months[today().month - 1], n: count),
                  style: context.typo.secondary.copyWith(color: c.onCobaltSoft),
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
          ),
        ],
      ),
    );
  }
}
