import "dart:async";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/currency_config.dart";
import "../../../config/household_config.dart";
import "../../../config/spacing_config.dart";
import "../../../hooks/use_today.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../providers/category_ratios_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/month_balance_provider.dart";
import "../../../providers/month_expenses_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/category_ratio.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_currency.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/expense_split.dart";
import "../../../utils/money.dart";
import "../../../utils/month_key.dart";
import "../../../utils/personal_expense.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/section_label.dart";
import "../../../widgets/sliver_error_view.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/expenses_writer.dart";
import "../api/recurring_charges_provider.dart";
import "../utils/due_charges.dart";
import "../widgets/balance_card.dart";
import "../widgets/charge_amount_sheet.dart";
import "../widgets/money_row.dart";
import "expenses_screen_fixtures.dart";

/// Expenses of a month, newest first, with the balance so far and the recurring charges waiting to be added.
class ExpensesScreen extends HookConsumerWidget {
  const ExpensesScreen({
    required this.onAdd,
    required this.onOpen,
    required this.onOpenCharges,
    required this.onOpenRatios,
    required this.onOpenSettlement,
    required this.onCamera,
    super.key,
  });

  final VoidCallback onAdd;
  final ValueChanged<UuidValue> onOpen;
  final VoidCallback onOpenCharges;
  final VoidCallback onOpenRatios;

  /// Gets the month shown ("2026-12").
  final ValueChanged<String> onOpenSettlement;

  /// The camera button in the header: one photo, then the form for what it shows.
  final VoidCallback onCamera;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final now = useToday();
    final month = useState(monthKey(now));
    final previous = usePrevious(now);
    useEffect(() {
      // The first of the month: the shown month moves along when it was the current one.
      if (previous != null && month.value == monthKey(previous)) month.value = monthKey(now);
      return null;
    }, [now]);
    final household = ref.watch(householdStateProvider).value;
    final expenses = ref.watch(monthExpensesProvider(month.value));
    final balance = ref.watch(monthBalanceProvider(month.value)).value;
    final charges = ref.watch(recurringChargesProvider).value ?? const IListConst<RecurringCharge>([]);
    final exceptions = ref.watch(categoryRatiosProvider).value ?? const IMapConst<ExpenseCategory, int>({});
    final writer = ref.watch(expensesWriterProvider.notifier);
    final isCurrent = month.value == monthKey(now);
    final due = isCurrent ? dueCharges(charges, now) : const <DueCharge>[];

    Future<void> skip(DueCharge due) async {
      final skipped = await writer.skipCharge(due.charge, due.month);
      if (skipped == null || !context.mounted) return;
      showUndoSnackbar(
        context,
        message: t.expenses.due.skipped(title: due.charge.title),
        onUndo: () => unawaited(writer.undoSkip(skipped)),
      );
    }

    Future<void> book(DueCharge due) async {
      final (:charge, month: chargeMonth) = due;
      // Not the one watched above: before it loads, everything would be split as if nobody had paid.
      final household = await ref.read(householdStateProvider.future);
      if (!context.mounted) return;
      var amount = charge.amount;
      if (charge.variable) {
        final real = await showAppSheet<int>(
          context,
          title: t.expenses.due.amountTitle(title: charge.title),
          builder: (_) => ChargeAmountSheet(initial: charge.amount),
        );
        if (real == null) return;
        amount = real;
      }
      final payer = household.slotOf(charge.payerId);
      final ratio = charge.split == SplitKind.custom
          ? charge.customRatioA ?? HouseholdConfig.defaultRatioA
          : ratioFor(charge.category, exceptions, household.ratioIn(chargeMonth));
      final shares = splitAmount(amount: amount, split: charge.split, ratioA: ratio, payer: payer);
      final booked = await writer.bookCharge(
        charge,
        Expense(
          title: charge.title,
          amount: amount,
          currency: CurrencyConfig.home,
          category: charge.category,
          spentOn: storeDay(chargeDay(charge, chargeMonth)),
          payerId: charge.payerId,
          split: charge.split,
          shareA: shares.a,
          shareB: shares.b,
          createdAt: clock.now().toUtc(),
        ),
      );
      if (booked == null || !context.mounted) return;
      showUndoSnackbar(
        context,
        message: t.expenses.due.booked(title: charge.title),
        onUndo: () => unawaited(writer.undoCharge(booked)),
      );
    }

    final values = expenses.value;
    final zloty = values == null ? null : zlotyExpenses(values).toList();
    final personal = partnerPersonalTotal(zloty ?? const [], household);
    final total = zloty == null
        ? null
        : [
            formatMoney(zloty.fold(0, (sum, expense) => sum + expense.ours)),
            for (final MapEntry(key: currency, value: sum) in foreignTotals(values!).entries)
              formatMoney(sum, currency: currency),
          ].join(" + ");
    final monthName = formatMonthYear(monthStart(month.value));
    return AppScreen(
      title: t.expenses.title,
      subtitle: total == null ? monthName : t.expenses.monthTotal(month: monthName, amount: total),
      trailing: [
        AppIconButton(icon: AppIcons.scales, tooltip: t.expenses.ratios.open, onPressed: onOpenRatios),
        AppIconButton(icon: AppIcons.repeat, tooltip: t.expenses.charges.open, onPressed: onOpenCharges),
        AppIconButton(icon: AppIcons.plus, tooltip: t.expenses.add, onPressed: onAdd),
        AppIconButton(icon: AppIcons.camera, tooltip: t.common.camera, onPressed: onCamera, filled: true),
      ],
      sideFirst: true,
      side: [
        SliverToBoxAdapter(
          child: Row(
            children: [
              AppIconButton(
                icon: AppIcons.caretLeft,
                tooltip: t.common.dates.previousMonth,
                onPressed: () => month.value = shiftMonth(month.value, -1),
              ),
              Expanded(
                child: Text(monthName, style: context.typo.section, textAlign: TextAlign.center),
              ),
              if (!isCurrent)
                AppIconButton(
                  icon: AppIcons.caretRight,
                  tooltip: t.common.dates.nextMonth,
                  onPressed: () => month.value = shiftMonth(month.value, 1),
                )
              else
                const SizedBox.square(dimension: AppSizes.tap),
            ],
          ),
        ),
        const SliverGap(AppSpacing.sm),
        if (values != null && balance != null) ...[
          SliverToBoxAdapter(
            child: BalanceCard(
              balanceA: balance.balanceA,
              foreignA: foreignBalancesA(values, (id) => household?.slotOf(id)).lock,
              joint: jointTotals(values).lock,
              household: household,
              onTap: () => onOpenSettlement(month.value),
            ),
          ),
          const SliverGap(AppSpacing.md),
        ],
        if (due.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _DueCharges(
              charges: due,
              currentMonth: monthKey(now),
              onBook: (due) => unawaited(book(due)),
              onSkip: (due) => unawaited(skip(due)),
            ),
          ),
          const SliverGap(AppSpacing.md),
        ],
        if (personal.sum > 0) ...[
          SliverToBoxAdapter(
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
              child: MoneyRow(
                icon: AppIcons.user,
                title: t.expenses.personal.title(name: personal.name ?? ""),
                detail: t.expenses.personal.detail,
                amount: formatMoney(personal.sum),
              ),
            ),
          ),
          const SliverGap(AppSpacing.md),
        ],
      ],
      slivers: [
        ...switch (expenses) {
          AsyncError(:final error, :final stackTrace) => [SliverErrorView(error, stackTrace: stackTrace)],
          AsyncData(:final value) when value.isEmpty => [
            SliverToBoxAdapter(
              child: EmptyState(
                message: t.expenses.empty,
                icon: AppIcons.receipt,
                actionLabel: t.expenses.add,
                onAction: onAdd,
              ),
            ),
          ],
          AsyncData(:final value) => [
            ..._days(
              context,
              value.where((expense) => !isPartnerPersonal(expense, household)).toIList(),
              household,
              onOpen,
            ),
          ],
          _ => [
            Skeletonizer.sliver(
              child: SliverMainAxisGroup(slivers: _days(context, expensesScreenFixture, household, (_) {})),
            ),
          ],
        },
      ],
    );
  }
}

List<Widget> _days(
  BuildContext context,
  IList<Expense> expenses,
  HouseholdState? household,
  ValueChanged<UuidValue> onOpen,
) {
  final byDay = <DateTime, List<Expense>>{};
  for (final expense in expenses) {
    byDay.putIfAbsent(readDay(expense.spentOn), () => []).add(expense);
  }
  return [
    for (final MapEntry(key: day, value: items) in byDay.entries) ...[
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: SectionLabel(formatRelativeDay(day)),
        ),
      ),
      SliverToBoxAdapter(
        child: AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
          child: Column(
            children: [
              for (final expense in items)
                MoneyRow(
                  icon: expenseCategoryIcon(expense.category),
                  title: expense.title,
                  detail: expenseDetail(expense, household),
                  amount: formatMoney(expense.amount, currency: expense.amountCurrency),
                  onTap: () => onOpen(expense.id!),
                ),
            ],
          ),
        ),
      ),
      const SliverGap(AppSpacing.md),
    ],
  ];
}

class _DueCharges extends StatelessWidget {
  const _DueCharges({required this.charges, required this.currentMonth, required this.onBook, required this.onSkip});

  final List<DueCharge> charges;

  /// "2026-12"; a charge of another month says which one.
  final String currentMonth;
  final ValueChanged<DueCharge> onBook;
  final ValueChanged<DueCharge> onSkip;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses.due;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.title, style: context.typo.section),
          const Gap(AppSpacing.sm),
          for (final due in charges)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(due.charge.title, style: context.typo.bodyStrong),
                  Text(
                    [
                      if (due.month != currentMonth) t.forMonth(month: formatMonthYear(monthStart(due.month))),
                      if (due.charge.variable) t.variable else formatMoney(due.charge.amount),
                    ].join(" · "),
                    style: context.typo.secondary,
                  ),
                  const Gap(AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      AppButton(
                        label: t.add,
                        icon: AppIcons.plus,
                        size: AppButtonSize.small,
                        variant: AppButtonVariant.soft,
                        onPressed: () => onBook(due),
                      ),
                      AppButton(
                        label: t.skip,
                        size: AppButtonSize.small,
                        variant: AppButtonVariant.text,
                        onPressed: () => onSkip(due),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
