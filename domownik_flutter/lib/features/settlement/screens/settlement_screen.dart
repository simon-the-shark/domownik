import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/household_config.dart";
import "../../../config/spacing_config.dart";
import "../../../core/share.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/month_expenses_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_duplicates.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/format_ratio.dart";
import "../../../utils/money.dart";
import "../../../utils/month_key.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/pressable.dart";
import "../../../widgets/status_badge.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/settlement_provider.dart";
import "../api/settlement_writer.dart";
import "../utils/settlement_csv.dart";
import "../utils/settlement_math.dart";
import "../widgets/expense_list_sheet.dart";

/// The month's settlement: one balance, the steps behind it, shared expenses by category, closing the month.
class SettlementScreen extends ConsumerWidget {
  const SettlementScreen({required this.month, required this.onBack, required this.onMonth, super.key});

  /// "2026-11".
  final String month;
  final VoidCallback onBack;
  final ValueChanged<String> onMonth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final household = ref.watch(householdStateProvider).value;
    final settlement = ref.watch(monthSettlementProvider(month)).value;
    final expenses = ref.watch(monthExpensesProvider(month));
    final writer = ref.read(settlementWriterProvider.notifier);
    final monthName = formatMonthYear(monthStart(month));
    final ratioA = settlement?.ratioA ?? household?.ratioA ?? HouseholdConfig.defaultRatioA;
    final isFuture = month.compareTo(monthKey(today())) >= 0;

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

    Future<void> close(MonthBreakdown breakdown) async {
      await writer.close(month: month, balanceA: breakdown.balanceA, ratioA: ratioA);
      if (!context.mounted) return;
      showUndoSnackbar(context, message: t.settlement.closedMessage(month: monthName));
    }

    Future<void> reopen(Settlement closed) async {
      await writer.reopen(closed);
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: t.settlement.reopenedMessage(month: monthName),
        onUndo: () => unawaited(writer.restore(closed)),
      );
    }

    void export(MonthBreakdown breakdown, List<Expense> all, int balance) => unawaited(
      AppShare.textFile(
        settlementCsv(
          monthName: monthName,
          expenses: all,
          breakdown: breakdown,
          balanceA: balance,
          household: household,
        ),
        name: t.settlement.export.fileName(month: month),
        mimeType: _csv,
      ),
    );

    void requestTransfer(int balance) {
      final a = household?.memberBySlot(MemberSlot.a)?.name ?? "A";
      final b = household?.memberBySlot(MemberSlot.b)?.name ?? "B";
      final (from, to) = balance >= 0 ? (b, a) : (a, b);
      unawaited(
        AppShare.text(
          t.settlement.request.message(month: monthName, from: from, to: to, amount: formatMoney(balance.abs())),
        ),
      );
    }

    List<Widget> content(MonthBreakdown breakdown, List<Expense> all, {required bool interactive}) {
      final balance = settlement?.balanceA ?? breakdown.balanceA;
      final reviews = duplicateCount(all);
      return [
        SliverToBoxAdapter(
          child: _Hero(balanceA: balance, household: household, settlement: settlement),
        ),
        const SliverGap(AppSpacing.md),
        if (settlement != null && settlement.balanceA != breakdown.balanceA) ...[
          SliverToBoxAdapter(
            child: AppCard(
              color: context.appColors.warningSoft,
              child: Text(
                t.settlement.changedAfterClosing(amount: formatMoney(breakdown.balanceA)),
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
                ],
              ),
            ),
          ),
          const SliverGap(AppSpacing.md),
        ],
        SliverToBoxAdapter(
          child: _Steps(
            breakdown: breakdown,
            household: household,
            ratioA: ratioA,
            onShow: interactive ? showExpenses : (_, _) {},
          ),
        ),
        const SliverGap(AppSpacing.md),
        if (breakdown.categories.isNotEmpty || breakdown.joint.amount > 0) ...[
          SliverToBoxAdapter(
            child: _Categories(breakdown: breakdown, onShow: interactive ? showExpenses : (_, _) {}),
          ),
          const SliverGap(AppSpacing.md),
        ],
        SliverToBoxAdapter(
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (settlement == null)
                AppButton(
                  label: t.settlement.close,
                  icon: AppIcons.checkCircle,
                  onPressed: interactive && !isFuture ? () => unawaited(close(breakdown)) : null,
                )
              else ...[
                if (balance != 0 && settlement.transferredAt == null)
                  AppButton(
                    label: t.settlement.request.button,
                    icon: AppIcons.paperPlaneTilt,
                    variant: AppButtonVariant.soft,
                    onPressed: () => requestTransfer(balance),
                  ),
                if (balance != 0)
                  AppButton(
                    label: settlement.transferredAt == null
                        ? t.settlement.markTransferred
                        : t.settlement.unmarkTransferred,
                    icon: AppIcons.handCoins,
                    variant: settlement.transferredAt == null ? AppButtonVariant.primary : AppButtonVariant.soft,
                    onPressed: () =>
                        unawaited(writer.setTransferred(settlement, done: settlement.transferredAt == null)),
                  ),
                AppButton(
                  label: t.settlement.reopen,
                  variant: AppButtonVariant.text,
                  onPressed: () => unawaited(reopen(settlement)),
                ),
              ],
              if (all.isNotEmpty)
                AppButton(
                  label: t.settlement.export.button,
                  icon: AppIcons.export,
                  variant: AppButtonVariant.text,
                  onPressed: interactive ? () => export(breakdown, all, balance) : null,
                ),
            ],
          ),
        ),
      ];
    }

    return AppScreen(
      title: t.settlement.title,
      subtitle: t.settlement.subtitle(month: monthName, ratio: formatRatio(ratioA)),
      leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: t.common.back, onPressed: onBack),
      trailing: [
        AppIconButton(
          icon: AppIcons.arrowLeft,
          tooltip: t.common.dates.previousMonth,
          onPressed: () => onMonth(shiftMonth(month, -1)),
        ),
        AppIconButton(
          icon: AppIcons.arrowRight,
          tooltip: t.common.dates.nextMonth,
          onPressed: () => onMonth(shiftMonth(month, 1)),
        ),
      ],
      slivers: switch (expenses) {
        AsyncError(:final error, :final stackTrace) => [
          SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace)),
        ],
        AsyncData(:final value) => content(
          MonthBreakdown.of(value, (id) => household?.slotOf(id)),
          value.reversed.toList(),
          interactive: true,
        ),
        _ => [
          Skeletonizer.sliver(
            child: SliverMainAxisGroup(
              slivers: content(MonthBreakdown.of(const [], (_) => null), const [], interactive: false),
            ),
          ),
        ],
      },
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.balanceA, required this.household, required this.settlement});

  final int balanceA;
  final HouseholdState? household;
  final Settlement? settlement;

  @override
  Widget build(BuildContext context) {
    final t = context.t.settlement;
    final c = context.appColors;
    final a = household?.memberBySlot(MemberSlot.a)?.name ?? "A";
    final b = household?.memberBySlot(MemberSlot.b)?.name ?? "B";
    final (from, to) = balanceA >= 0 ? (b, a) : (a, b);
    final settlement = this.settlement;
    final transferredAt = settlement?.transferredAt;
    return AppCard(
      color: c.cobaltSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            balanceA == 0 ? t.settled : t.transfer(from: from, to: to),
            style: context.typo.bodyStrong.copyWith(color: c.onCobaltSoft),
          ),
          const Gap(AppSpacing.xs),
          Text(formatMoney(balanceA.abs()), style: context.typo.amount.copyWith(color: c.cobalt)),
          if (settlement != null) ...[
            const Gap(AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                StatusBadge(
                  label: t.closed(day: formatDay(readDay(settlement.closedAt.toLocal()))),
                  tone: StatusTone.success,
                ),
                if (balanceA != 0)
                  StatusBadge(
                    label: transferredAt == null
                        ? t.notTransferred
                        : t.transferred(day: formatDay(readDay(transferredAt.toLocal()))),
                    tone: transferredAt == null ? StatusTone.neutral : StatusTone.success,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The breakdown as a table: a label and one tappable number per person.
class _Steps extends StatelessWidget {
  const _Steps({required this.breakdown, required this.household, required this.ratioA, required this.onShow});

  final MonthBreakdown breakdown;
  final HouseholdState? household;
  final int ratioA;
  final void Function(String title, List<Expense> expenses) onShow;

  @override
  Widget build(BuildContext context) {
    final t = context.t.settlement;
    final a = household?.memberBySlot(MemberSlot.a)?.name ?? "A";
    final b = household?.memberBySlot(MemberSlot.b)?.name ?? "B";
    final common = breakdown.categories.isEmpty ? ratioA : breakdown.commonRatioA;
    String signed(int value) => value > 0 ? "+${formatMoney(value)}" : formatMoney(value);

    Widget row(String label, PerPerson? values, {String Function(int)? format, bool strong = false}) {
      final style = strong ? context.typo.bodyStrong : context.typo.body;
      final show = format ?? formatMoney;
      return _TableRow(
        label: label,
        style: style,
        cells: [
          (
            text: show(values?.a ?? 0),
            onTap: values == null ? null : () => onShow(t.expensesOf(label: label, name: a), values.expensesA),
          ),
          (
            text: show(values?.b ?? 0),
            onTap: values == null ? null : () => onShow(t.expensesOf(label: label, name: b), values.expensesB),
          ),
        ],
      );
    }

    final balance = breakdown.balanceA;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.steps.title, style: context.typo.section),
          const Gap(AppSpacing.sm),
          _TableRow(label: "", style: context.typo.secondary, cells: [(text: a, onTap: null), (text: b, onTap: null)]),
          row(t.steps.paid, breakdown.paidShared),
          row(common == null ? t.steps.shareMixed : t.steps.share(ratio: formatRatio(common)), breakdown.shareShared),
          _TableRow(
            label: t.steps.difference,
            style: context.typo.body,
            cells: [
              (text: signed(breakdown.differenceA), onTap: null),
              (text: signed(breakdown.differenceB), onTap: null),
            ],
          ),
          row(t.steps.forOther, breakdown.forOther),
          _TableRow(
            label: t.steps.balance,
            style: context.typo.bodyStrong,
            cells: [(text: signed(balance), onTap: null), (text: signed(-balance), onTap: null)],
          ),
          const Gap(AppSpacing.sm),
          Text(t.steps.hint(amount: formatMoney(breakdown.sharedTotal)), style: context.typo.secondary),
        ],
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({required this.label, required this.style, required this.cells});

  final String label;
  final TextStyle style;
  final List<({String text, VoidCallback? onTap})> cells;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      children: [
        Expanded(
          flex: _labelFlex,
          child: Text(label, style: style),
        ),
        for (final cell in cells)
          Expanded(
            flex: _cellFlex,
            child: cell.onTap == null
                ? Text(cell.text, style: style, textAlign: TextAlign.end)
                : Pressable(
                    onTap: cell.onTap,
                    shape: AppShapes.rounded(AppRadius.xs),
                    semanticLabel: "$label ${cell.text}",
                    child: Text(
                      cell.text,
                      style: style.copyWith(decoration: TextDecoration.underline),
                      textAlign: TextAlign.end,
                    ),
                  ),
          ),
      ],
    ),
  );
}

class _Categories extends StatelessWidget {
  const _Categories({required this.breakdown, required this.onShow});

  final MonthBreakdown breakdown;
  final void Function(String title, List<Expense> expenses) onShow;

  @override
  Widget build(BuildContext context) {
    final t = context.t.settlement.categories;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.title, style: context.typo.section),
          const Gap(AppSpacing.sm),
          for (final category in breakdown.categories)
            _CategoryRow(
              label: expenseCategoryName(category.category),
              ratio: switch (category.ratioA) {
                final ratio? => formatRatio(ratio),
                null => t.mixed,
              },
              amount: category.amount,
              onTap: () => onShow(expenseCategoryName(category.category), category.expenses),
            ),
          if (breakdown.joint.amount > 0)
            _CategoryRow(
              label: t.joint,
              ratio: null,
              amount: breakdown.joint.amount,
              onTap: () => onShow(t.joint, breakdown.joint.expenses),
            ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.label, required this.ratio, required this.amount, required this.onTap});

  final String label;
  final String? ratio;
  final int amount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ratio = this.ratio;
    return Pressable(
      onTap: onTap,
      shape: AppShapes.rounded(AppRadius.xs),
      semanticLabel: "$label, ${formatMoney(amount)}",
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Expanded(child: Text(label, style: context.typo.body)),
            if (ratio != null) ...[Text(ratio, style: context.typo.secondary), const Gap(AppSpacing.md)],
            Text(formatMoney(amount), style: context.typo.bodyStrong),
          ],
        ),
      ),
    );
  }
}

const _labelFlex = 4;
const _cellFlex = 3;

const _csv = "text/csv";
