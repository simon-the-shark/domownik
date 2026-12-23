import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_segmented_control.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/sliver_error_view.dart";
import "../api/apartment_providers.dart";
import "../utils/apartment_ledger.dart";
import "../widgets/apartment_balance_card.dart";
import "../widgets/apartment_notices_card.dart";
import "../widgets/current_charge_card.dart";
import "../widgets/ledger_month_card.dart";
import "apartment_screen_fixtures.dart";

/// "Mieszkanie": what the housing community's ToMojDom says about the apartment — balance and the account to pay
/// to, the current monthly charge, news from the community and the ledger month by month. Written by our server,
/// read from the local database, so it works offline.
class ApartmentScreen extends ConsumerWidget {
  const ApartmentScreen({required this.onBack, required this.onOpenSettings, super.key});

  final VoidCallback onBack;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.apartment;
    final balances = ref.watch(apartmentBalancesProvider);
    final entries = ref.watch(apartmentEntriesProvider);
    final notices = ref.watch(apartmentNoticesProvider);
    final community = balances.value?.firstOrNull?.community;

    final (main, side) = switch ((balances, entries, notices)) {
      (AsyncError(:final error, :final stackTrace), _, _) ||
      (_, AsyncError(:final error, :final stackTrace), _) ||
      (_, _, AsyncError(:final error, :final stackTrace)) => (SliverErrorView(error, stackTrace: stackTrace), null),
      (AsyncData(value: final b), AsyncData(value: final e), AsyncData()) when b.isEmpty && e.isEmpty => (
        SliverToBoxAdapter(
          child: EmptyState(
            message: t.notConnected,
            icon: AppIcons.buildingApartment,
            actionLabel: t.openSettings,
            onAction: onOpenSettings,
          ),
        ),
        null,
      ),
      (AsyncData(value: final b), AsyncData(value: final e), AsyncData(value: final n)) => (
        SliverToBoxAdapter(child: _Ledger(entries: e.toList())),
        SliverToBoxAdapter(
          child: _Now(balances: b.toList(), entries: e.toList(), notices: n.toList(), interactive: true),
        ),
      ),
      _ => (
        SliverToBoxAdapter(
          child: Skeletonizer(child: _Ledger(entries: apartmentEntriesFixture)),
        ),
        SliverToBoxAdapter(
          child: Skeletonizer(
            child: _Now(
              balances: apartmentBalancesFixture,
              entries: apartmentEntriesFixture,
              notices: apartmentNoticesFixture,
              interactive: false,
            ),
          ),
        ),
      ),
    };
    return AppScreen(
      title: t.title,
      subtitle: community ?? t.subtitle,
      onBack: onBack,
      sideFirst: true,
      side: [?side],
      slivers: [main],
    );
  }
}

/// What is due now and what the housing community wrote.
class _Now extends StatelessWidget {
  const _Now({required this.balances, required this.entries, required this.notices, required this.interactive});

  final List<ApartmentBalance> balances;
  final List<ApartmentEntry> entries;
  final List<ApartmentNotice> notices;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final charge = currentCharge(entries);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final balance in balances) ...[
          ApartmentBalanceCard(balance: balance, interactive: interactive),
          const Gap(AppSpacing.md),
        ],
        if (charge.parts.isNotEmpty) ...[CurrentChargeCard(charge: charge), const Gap(AppSpacing.md)],
        ApartmentNoticesCard(notices: notices, interactive: interactive),
        const Gap(AppSpacing.lg),
      ],
    );
  }
}

/// The settlements with the community month by month, a year at a time.
class _Ledger extends HookWidget {
  const _Ledger({required this.entries});

  final List<ApartmentEntry> entries;

  @override
  Widget build(BuildContext context) {
    final years = ledgerYears(entries);
    final selected = useState<int?>(null);
    final year = years.contains(selected.value) ? selected.value! : years.firstOrNull;
    if (year == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.t.apartment.ledger.title, style: context.typo.section),
        const Gap(AppSpacing.sm),
        if (years.length > 1) ...[
          AppSegmentedControl<int>(
            segments: [for (final y in years) (y, "$y")],
            selected: year,
            onChanged: (value) => selected.value = value,
          ),
          const Gap(AppSpacing.md),
        ],
        ..._months(context, ledgerMonths(entries, year)),
      ],
    );
  }

  List<Widget> _months(BuildContext context, List<LedgerMonth> months) {
    if (months.isEmpty) return [Text(context.t.apartment.ledger.empty, style: context.typo.secondary)];
    return [
      for (final month in months) ...[LedgerMonthCard(month: month), const Gap(AppSpacing.sm)],
    ];
  }
}
