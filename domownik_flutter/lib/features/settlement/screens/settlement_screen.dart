import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/household_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/month_balance_provider.dart";
import "../../../providers/month_expenses_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_currency.dart";
import "../../../utils/expense_duplicates.dart";
import "../../../utils/format_ratio.dart";
import "../../../utils/money.dart";
import "../../../utils/month_key.dart";
import "../../../utils/personal_expense.dart";
import "../../../utils/settlement_correction.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/sliver_error_view.dart";
import "../api/closed_month_keys_provider.dart";
import "../api/settlement_approvals_provider.dart";
import "../utils/settlement_math.dart";
import "../widgets/expense_list_sheet.dart";
import "../widgets/foreign_balances_card.dart";
import "../widgets/settlement_actions.dart";
import "../widgets/settlement_categories.dart";
import "../widgets/settlement_hero.dart";
import "../widgets/settlement_steps.dart";

/// The month's settlement: one balance, the steps behind it, shared expenses by category, closing the month.
class SettlementScreen extends ConsumerWidget {
  const SettlementScreen({
    required this.month,
    required this.onBack,
    required this.onMonth,
    required this.onOpenReport,
    super.key,
  });

  /// "2026-11".
  final String month;
  final VoidCallback onBack;
  final ValueChanged<String> onMonth;
  final VoidCallback onOpenReport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final household = ref.watch(householdStateProvider).value;
    final expenses = ref.watch(monthExpensesProvider(month));
    // Nothing to approve before the closed settlement and the correction are known: it would be another amount.
    final monthBalance = ref.watch(monthBalanceProvider(month));
    final settlement = monthBalance.value?.settlement;
    final closed = ref.watch(closedMonthKeysProvider).value ?? const ISetConst<String>({});
    final approvals = ref.watch(settlementApprovalsProvider(month)).value ?? const IListConst<SettlementApproval>([]);
    final monthName = formatMonthYear(monthStart(month));
    final ratioA = settlement?.ratioA ?? household?.ratioIn(month) ?? HouseholdConfig.defaultRatioA;
    // Month keys sort as strings. No settling of months before the household existed.
    final firstMonth = household?.firstMonth;
    final hasPrevious = firstMonth == null || month.compareTo(firstMonth) > 0;

    void showExpenses(String title, List<Expense> items) {
      if (items.isEmpty) return;
      unawaited(
        showAppSheet<void>(
          context,
          title: title,
          builder: (_) => ExpenseListSheet(expenses: items),
        ),
      );
    }

    ({List<Widget> main, List<Widget> side}) content(List<Expense> all, {required bool interactive}) {
      // The settlement is in złoty; expenses kept in a foreign currency are settled apart, in that currency.
      final zloty = zlotyExpenses(all).toList();
      final breakdown = MonthBreakdown.of(zloty, (id) => household?.slotOf(id));
      final foreignA = foreignBalancesA(all, (id) => household?.slotOf(id));
      final carried = monthBalance.value?.correctionA ?? 0;
      final balance = settlement?.balanceA ?? breakdown.balanceA + carried;
      final late = settlement == null ? 0 : lateChange(settlement, zloty, (id) => household?.slotOf(id));
      final reviewed = [
        for (final expense in all)
          if (!isPartnerPersonal(expense, household)) expense,
      ];
      final reviews = duplicateCount(reviewed);
      final main = [
        SliverToBoxAdapter(
          child: SettlementHero(balanceA: balance, household: household, settlement: settlement),
        ),
        const SliverGap(AppSpacing.md),
        if (foreignA.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: ForeignBalancesCard(balancesA: foreignA, household: household),
          ),
          const SliverGap(AppSpacing.md),
        ],
        if (late != 0) ...[
          SliverToBoxAdapter(
            child: AppCard(
              color: context.appColors.warningSoft,
              child: Text(
                t.settlement.changedAfterClosing(
                  amount: formatMoney(late.abs()),
                  month: formatMonthYear(monthStart(nextOpenMonth(month, closed.unlock))),
                ),
                style: context.typo.body.copyWith(color: context.appColors.onWarningSoft),
              ),
            ),
          ),
          const SliverGap(AppSpacing.md),
        ],
        if (reviews > 0) ...[
          SliverToBoxAdapter(
            child: AppCard(
              color: context.appColors.warningSoft,
              onTap: () => showExpenses(t.settlement.reviewTitle, possibleDuplicates(reviewed)),
              child: Row(
                children: [
                  Icon(AppIcons.warning, size: AppSizes.icon, color: context.appColors.onWarningSoft),
                  const Gap(AppSpacing.md),
                  Expanded(
                    child: Text(
                      t.settlement.review(n: reviews),
                      style: context.typo.bodyStrong.copyWith(color: context.appColors.onWarningSoft),
                    ),
                  ),
                  const Gap(AppSpacing.sm),
                  Icon(AppIcons.caretRight, size: AppSizes.iconSmall, color: context.appColors.onWarningSoft),
                ],
              ),
            ),
          ),
          const SliverGap(AppSpacing.md),
        ],
        SliverToBoxAdapter(
          child: SettlementSteps(
            breakdown: breakdown,
            correctionA: carried,
            household: household,
            ratioA: ratioA,
            onShow: interactive ? showExpenses : (_, _) {},
          ),
        ),
        const SliverGap(AppSpacing.md),
      ];
      final side = [
        if (breakdown.categories.isNotEmpty || breakdown.joint.amount > 0) ...[
          SliverToBoxAdapter(
            child: SettlementCategories(breakdown: breakdown, onShow: interactive ? showExpenses : (_, _) {}),
          ),
          const SliverGap(AppSpacing.md),
        ],
        SliverToBoxAdapter(
          child: SettlementActions(
            month: month,
            settlement: settlement,
            hasExpenses: zloty.isNotEmpty,
            correctionA: carried,
            balanceA: balance,
            ratioA: ratioA,
            household: household,
            approvals: approvals,
            enabled: interactive,
            onOpenReport: onOpenReport,
          ),
        ),
      ];
      return (main: main, side: side);
    }

    final (:main, :side) = switch ((expenses, monthBalance)) {
      (AsyncError(:final error, :final stackTrace), _) || (_, AsyncError(:final error, :final stackTrace)) => (
        main: <Widget>[SliverErrorView(error, stackTrace: stackTrace)],
        side: const <Widget>[],
      ),
      (AsyncValue(:final value?), AsyncValue(hasValue: true)) => content(value.reversed.toList(), interactive: true),
      _ => switch (content(const [], interactive: false)) {
        (:final main, :final side) => (
          main: <Widget>[Skeletonizer.sliver(child: SliverMainAxisGroup(slivers: main))],
          side: <Widget>[Skeletonizer.sliver(child: SliverMainAxisGroup(slivers: side))],
        ),
      },
    };

    return AppScreen(
      title: t.settlement.title,
      subtitle: t.settlement.subtitle(month: monthName, ratio: formatRatio(ratioA)),
      onBack: onBack,
      trailing: [
        AppIconButton(
          icon: AppIcons.arrowLeft,
          tooltip: t.common.dates.previousMonth,
          onPressed: hasPrevious ? () => onMonth(shiftMonth(month, -1)) : null,
        ),
        AppIconButton(
          icon: AppIcons.arrowRight,
          tooltip: t.common.dates.nextMonth,
          onPressed: () => onMonth(shiftMonth(month, 1)),
        ),
      ],
      slivers: main,
      side: side,
    );
  }
}
