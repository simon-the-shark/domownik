import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/report_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../providers/household_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/money.dart";
import "../../../utils/month_key.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/status_badge.dart";
import "../api/month_report_provider.dart";
import "../models/month_report.dart";
import "report_screen_fixtures.dart";

/// The month in a few numbers: spending against last month, categories and stores, the settlement and a few
/// things from the rest of the home. No charts, as the spec asks.
class ReportScreen extends ConsumerWidget {
  const ReportScreen({
    required this.month,
    required this.onBack,
    required this.onMonth,
    required this.onOpenSettlement,
    super.key,
  });

  /// "2026-11".
  final String month;
  final VoidCallback onBack;
  final ValueChanged<String> onMonth;
  final VoidCallback onOpenSettlement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final household = ref.watch(householdStateProvider).value;
    final monthName = formatMonthYear(monthStart(month));

    List<Widget> content(MonthReport report) => [
      SliverToBoxAdapter(child: _Total(report: report)),
      const SliverGap(AppSpacing.md),
      SliverToBoxAdapter(
        child: _Split(report: report, household: household),
      ),
      const SliverGap(AppSpacing.md),
      if (report.categories.isNotEmpty) ...[
        SliverToBoxAdapter(child: _Categories(report: report)),
        const SliverGap(AppSpacing.md),
        SliverToBoxAdapter(child: _Changes(report: report)),
        const SliverGap(AppSpacing.md),
      ],
      if (report.stores.isNotEmpty) ...[
        SliverToBoxAdapter(child: _Stores(report: report)),
        const SliverGap(AppSpacing.md),
      ],
      SliverToBoxAdapter(
        child: _SettlementCard(report: report, household: household, onOpen: onOpenSettlement),
      ),
      const SliverGap(AppSpacing.md),
      SliverToBoxAdapter(child: _Home(report: report)),
    ];

    return AppScreen(
      title: t.reports.title,
      subtitle: t.reports.subtitle(month: monthName),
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
      slivers: switch (ref.watch(monthReportProvider(month))) {
        AsyncError(:final error, :final stackTrace) => [
          SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace)),
        ],
        AsyncData(:final value) => content(value),
        _ => [Skeletonizer.sliver(child: SliverMainAxisGroup(slivers: content(reportFixture(month))))],
      },
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.report});

  final MonthReport report;

  @override
  Widget build(BuildContext context) {
    final t = context.t.reports;
    final c = context.appColors;
    final change = report.total - report.previousTotal;
    return AppCard(
      color: c.cobaltSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.total, style: context.typo.bodyStrong.copyWith(color: c.onCobaltSoft)),
          const Gap(AppSpacing.xs),
          Text(formatMoney(report.total), style: context.typo.amount.copyWith(color: c.cobalt)),
          const Gap(AppSpacing.xs),
          Text(switch ((report.previousTotal, change)) {
            (0, _) => t.noPrevious,
            (_, 0) => t.sameAsPrevious,
            _ => t.vsPrevious(change: "${change > 0 ? "+" : "−"}${formatMoney(change.abs())}"),
          }, style: context.typo.secondary.copyWith(color: c.onCobaltSoft)),
        ],
      ),
    );
  }
}

class _Split extends StatelessWidget {
  const _Split({required this.report, required this.household});

  final MonthReport report;
  final HouseholdState? household;

  @override
  Widget build(BuildContext context) {
    final t = context.t.reports.split;
    final a = household?.settlerBySlot(MemberSlot.a)?.name ?? "A";
    final b = household?.settlerBySlot(MemberSlot.b)?.name ?? "B";
    return _Section(
      title: t.title,
      rows: [
        (label: t.shared, value: formatMoney(report.shared)),
        if (report.joint > 0) (label: t.joint, value: formatMoney(report.joint)),
        (label: t.personal(name: a), value: formatMoney(report.personalA)),
        (label: t.personal(name: b), value: formatMoney(report.personalB)),
      ],
    );
  }
}

class _Categories extends StatelessWidget {
  const _Categories({required this.report});

  final MonthReport report;

  @override
  Widget build(BuildContext context) => _Section(
    title: context.t.reports.categories,
    rows: [
      for (final category in report.categories.where((c) => c.amount > 0).take(ReportConfig.topCount))
        (label: expenseCategoryName(category.category), value: formatMoney(category.amount)),
    ],
  );
}

class _Changes extends StatelessWidget {
  const _Changes({required this.report});

  final MonthReport report;

  @override
  Widget build(BuildContext context) {
    final t = context.t.reports.changes;
    final up = report.rising.take(_changesShown);
    final down = report.falling.take(_changesShown);
    final lines = [
      for (final c in up) t.up(category: expenseCategoryName(c.category), amount: formatMoney(c.amount - c.previous)),
      for (final c in down)
        t.down(category: expenseCategoryName(c.category), amount: formatMoney(c.previous - c.amount)),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.title, style: context.typo.section),
          const Gap(AppSpacing.sm),
          if (lines.isEmpty) Text(t.none, style: context.typo.secondary),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Text(line, style: context.typo.body),
            ),
        ],
      ),
    );
  }
}

class _Stores extends StatelessWidget {
  const _Stores({required this.report});

  final MonthReport report;

  @override
  Widget build(BuildContext context) {
    final t = context.t.reports;
    return _Section(
      title: t.stores,
      rows: [
        for (final store in report.stores)
          (label: "${store.store} · ${t.storeCount(n: store.count)}", value: formatMoney(store.amount)),
      ],
    );
  }
}

class _SettlementCard extends StatelessWidget {
  const _SettlementCard({required this.report, required this.household, required this.onOpen});

  final MonthReport report;
  final HouseholdState? household;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.t.reports.settlement;
    final a = household?.settlerBySlot(MemberSlot.a)?.name ?? "A";
    final b = household?.settlerBySlot(MemberSlot.b)?.name ?? "B";
    final balance = report.balanceA;
    final (from, to) = balance >= 0 ? (b, a) : (a, b);
    final settlement = report.settlement;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.title, style: context.typo.section),
          const Gap(AppSpacing.sm),
          Text(
            balance == 0 ? t.settled : t.transfer(from: from, to: to, amount: formatMoney(balance.abs())),
            style: context.typo.bodyStrong,
          ),
          const Gap(AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (settlement == null)
                StatusBadge(label: t.open, tone: StatusTone.warning)
              else ...[
                StatusBadge(label: t.closed, tone: StatusTone.success),
                if (balance != 0)
                  StatusBadge(
                    label: settlement.transferredAt == null ? t.notTransferred : t.transferred,
                    tone: settlement.transferredAt == null ? StatusTone.neutral : StatusTone.success,
                  ),
              ],
            ],
          ),
          const Gap(AppSpacing.sm),
          AppButton(label: t.openButton, variant: AppButtonVariant.soft, onPressed: onOpen),
        ],
      ),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home({required this.report});

  final MonthReport report;

  @override
  Widget build(BuildContext context) {
    final t = context.t.reports.home;
    final recipe = report.topRecipe;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.title, style: context.typo.section),
          const Gap(AppSpacing.sm),
          Text(t.deadlines(n: report.doneDeadlines), style: context.typo.body),
          const Gap(AppSpacing.xs),
          Text(t.medicines(n: report.expiringMedicines), style: context.typo.body),
          if (recipe != null) ...[
            const Gap(AppSpacing.xs),
            Text(
              t.recipe(n: recipe.times, name: recipe.name),
              style: context.typo.body,
            ),
          ],
        ],
      ),
    );
  }
}

/// A card with a title and label – amount rows.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.rows});

  final String title;
  final List<({String label, String value})> rows;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: context.typo.section),
        const Gap(AppSpacing.sm),
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              children: [
                Expanded(child: Text(row.label, style: context.typo.body)),
                Text(row.value, style: context.typo.bodyStrong),
              ],
            ),
          ),
      ],
    ),
  );
}

/// How many categories go up or down in "what changed".
const _changesShown = 2;
