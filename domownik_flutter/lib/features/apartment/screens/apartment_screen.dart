import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/apartment_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_segmented_control.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/status_badge.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/apartment_providers.dart";
import "../utils/apartment_format.dart";
import "../utils/apartment_ledger.dart";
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

    return AppScreen(
      title: t.title,
      subtitle: community ?? t.subtitle,
      leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: context.t.common.back, onPressed: onBack),
      slivers: [
        switch ((balances, entries, notices)) {
          (AsyncError(:final error, :final stackTrace), _, _) ||
          (_, AsyncError(:final error, :final stackTrace), _) ||
          (
            _,
            _,
            AsyncError(:final error, :final stackTrace),
          ) => SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace)),
          (AsyncData(value: final b), AsyncData(value: final e), AsyncData()) when b.isEmpty && e.isEmpty =>
            SliverToBoxAdapter(
              child: EmptyState(
                message: t.notConnected,
                icon: AppIcons.buildingApartment,
                actionLabel: t.openSettings,
                onAction: onOpenSettings,
              ),
            ),
          (AsyncData(value: final b), AsyncData(value: final e), AsyncData(value: final n)) => SliverToBoxAdapter(
            child: _Content(balances: b.toList(), entries: e.toList(), notices: n.toList(), interactive: true),
          ),
          _ => SliverToBoxAdapter(
            child: Skeletonizer(
              child: _Content(
                balances: apartmentBalancesFixture,
                entries: apartmentEntriesFixture,
                notices: apartmentNoticesFixture,
                interactive: false,
              ),
            ),
          ),
        },
      ],
    );
  }
}

class _Content extends HookWidget {
  const _Content({required this.balances, required this.entries, required this.notices, required this.interactive});

  final List<ApartmentBalance> balances;
  final List<ApartmentEntry> entries;
  final List<ApartmentNotice> notices;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final years = ledgerYears(entries);
    final selected = useState<int?>(null);
    final year = years.contains(selected.value) ? selected.value! : years.firstOrNull;
    final charge = currentCharge(entries);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final balance in balances) ...[
          _BalanceCard(balance: balance, interactive: interactive),
          const Gap(AppSpacing.md),
        ],
        if (charge.parts.isNotEmpty) ...[_CurrentChargeCard(charge: charge), const Gap(AppSpacing.md)],
        _NoticesCard(notices: notices, interactive: interactive),
        const Gap(AppSpacing.lg),
        if (year != null) ...[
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
          ..._ledger(context, ledgerMonths(entries, year)),
        ],
      ],
    );
  }

  List<Widget> _ledger(BuildContext context, List<LedgerMonth> months) {
    if (months.isEmpty) return [Text(context.t.apartment.ledger.empty, style: context.typo.secondary)];
    return [
      for (final month in months) ...[_LedgerMonthCard(month: month), const Gap(AppSpacing.sm)],
    ];
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance, required this.interactive});

  final ApartmentBalance balance;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final t = context.t.apartment.balance;
    final (label, tone, icon) = switch (balance.balance) {
      < 0 => (t.arrears, StatusTone.danger, AppIcons.warning),
      > 0 => (t.overpaid, StatusTone.success, AppIcons.check),
      _ => (t.settled, StatusTone.neutral, AppIcons.check),
    };
    final account = balance.bankAccount;
    final synced = balance.syncedAt.toLocal();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(t.title, style: context.typo.section)),
              StatusBadge(label: label, tone: tone, icon: icon),
            ],
          ),
          const Gap(AppSpacing.xs),
          Text(formatMoney(balance.balance.abs()), style: context.typo.amount),
          if (balance.titles case final titles?) Text(titles, style: context.typo.secondary),
          const Gap(AppSpacing.sm),
          if (balance.upcoming != 0) Text(t.upcoming(amount: formatMoney(-balance.upcoming)), style: context.typo.body),
          if (balance.lastPaymentOn case final day?)
            Text(t.lastPayment(day: formatDay(readDay(day))), style: context.typo.secondary),
          if (balance.lastStatementOn case final day?)
            Text(t.lastStatement(day: formatDay(readDay(day))), style: context.typo.secondary),
          if (account != null) ...[
            const Gap(AppSpacing.md),
            Text(t.account, style: context.typo.caption),
            Row(
              children: [
                Expanded(child: Text(groupBankAccount(account), style: context.typo.bodyStrong)),
                AppIconButton(
                  icon: AppIcons.copy,
                  tooltip: t.copy,
                  onPressed: () {
                    if (!interactive) return;
                    unawaited(Clipboard.setData(ClipboardData(text: account)));
                    showUndoSnackbar(context, message: t.copied);
                  },
                ),
              ],
            ),
          ],
          const Gap(AppSpacing.sm),
          Text(
            t.synced(when: "${formatRelativeDay(synced)} ${formatTime(synced)}"),
            style: context.typo.caption.copyWith(color: context.appColors.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _CurrentChargeCard extends StatelessWidget {
  const _CurrentChargeCard({required this.charge});

  final ({DateTime? since, List<ApartmentEntry> parts, int total}) charge;

  @override
  Widget build(BuildContext context) {
    final t = context.t.apartment.current;
    final since = charge.since;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.title, style: context.typo.section),
          if (since != null) Text(t.since(month: formatMonthYear(readDay(since))), style: context.typo.secondary),
          const Gap(AppSpacing.sm),
          for (final part in charge.parts) _AmountRow(label: part.title, amount: formatMoney(-part.amount)),
          const Gap(AppSpacing.xs),
          _AmountRow(label: t.total, amount: formatMoney(charge.total), strong: true),
        ],
      ),
    );
  }
}

class _NoticesCard extends StatelessWidget {
  const _NoticesCard({required this.notices, required this.interactive});

  final List<ApartmentNotice> notices;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final t = context.t.apartment.notices;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.title, style: context.typo.section),
          const Gap(AppSpacing.sm),
          if (notices.isEmpty) Text(t.empty, style: context.typo.secondary),
          for (final notice in notices) ...[
            _NoticeRow(notice: notice, interactive: interactive),
            const Gap(AppSpacing.md),
          ],
          Text(t.portal, style: context.typo.caption.copyWith(color: context.appColors.inkMuted)),
        ],
      ),
    );
  }
}

class _NoticeRow extends StatelessWidget {
  const _NoticeRow({required this.notice, required this.interactive});

  final ApartmentNotice notice;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final t = context.t.apartment.notices;
    final (label, icon, tone) = switch (notice.kind) {
      ApartmentNoticeKind.resolution => (t.kinds.resolution, AppIcons.gavel, StatusTone.warning),
      ApartmentNoticeKind.announcement => (t.kinds.announcement, AppIcons.megaphone, StatusTone.info),
      ApartmentNoticeKind.meeting => (t.kinds.meeting, AppIcons.users, StatusTone.cobalt),
    };
    final at = notice.at;
    final when = at == null
        ? null
        : notice.kind == ApartmentNoticeKind.meeting
        ? "${formatDay(at.toLocal())} ${formatTime(at)}"
        : formatDay(readDay(at));
    final link = notice.link ?? ApartmentConfig.portalUrl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StatusBadge(label: label, tone: tone, icon: icon),
            if (when != null) ...[const Gap(AppSpacing.sm), Text(when, style: context.typo.caption)],
          ],
        ),
        const Gap(AppSpacing.xs),
        Text(notice.title, style: context.typo.bodyStrong),
        if (notice.body case final body?) Text(body, style: context.typo.body),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton(
            label: t.copyLink,
            icon: AppIcons.link,
            size: AppButtonSize.small,
            variant: AppButtonVariant.text,
            onPressed: () {
              if (!interactive) return;
              unawaited(Clipboard.setData(ClipboardData(text: link)));
              showUndoSnackbar(context, message: t.copied);
            },
          ),
        ),
      ],
    );
  }
}

class _LedgerMonthCard extends StatelessWidget {
  const _LedgerMonthCard({required this.month});

  final LedgerMonth month;

  @override
  Widget build(BuildContext context) {
    final t = context.t.apartment.ledger;
    final opening = month.month.month == 1 && month.lines.every((line) => line.kind == ApartmentEntryKind.opening);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(opening ? t.opening : formatMonthYear(readDay(month.month)), style: context.typo.bodyStrong),
          const Gap(AppSpacing.xs),
          for (final line in month.lines)
            _AmountRow(
              label: _label(context, line),
              detail: [if (line.entryOn case final day?) formatDay(readDay(day)), ?line.note].join(" · "),
              amount: signedMoney(line.amount),
            ),
          const Gap(AppSpacing.xs),
          Text(t.monthTotal(amount: signedMoney(month.total)), style: context.typo.caption),
        ],
      ),
    );
  }

  String _label(BuildContext context, ApartmentEntry line) {
    final kinds = context.t.apartment.ledger.kinds;
    return switch (line.kind) {
      ApartmentEntryKind.charge || ApartmentEntryKind.settlement when line.title.isNotEmpty => line.title,
      ApartmentEntryKind.opening => kinds.opening,
      ApartmentEntryKind.charge => kinds.charge,
      ApartmentEntryKind.interest => kinds.interest,
      ApartmentEntryKind.payment => kinds.payment,
      ApartmentEntryKind.other => kinds.other,
      ApartmentEntryKind.settlement => kinds.settlement,
      ApartmentEntryKind.currentCharge => line.title,
    };
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.label, required this.amount, this.detail = "", this.strong = false});

  final String label;
  final String amount;
  final String detail;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong ? context.typo.bodyStrong : context.typo.body;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: style),
                if (detail.isNotEmpty) Text(detail, style: context.typo.caption),
              ],
            ),
          ),
          const Gap(AppSpacing.md),
          Text(amount, style: style),
        ],
      ),
    );
  }
}
