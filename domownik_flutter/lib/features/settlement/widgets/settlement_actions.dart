import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../core/share.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/money.dart";
import "../../../utils/month_key.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/settlement_exporter.dart";
import "../api/settlement_writer.dart";
import "../utils/settlement_math.dart";
import "../utils/settlement_xlsx.dart";
import "month_range_sheet.dart";
import "transfer_sheet.dart";

/// What can be done with the month: approve and close it (both persons), mark the transfer, reopen, export.
class SettlementActions extends ConsumerWidget {
  const SettlementActions({
    required this.month,
    required this.settlement,
    required this.breakdown,
    required this.expenses,
    required this.correctionA,
    required this.balanceA,
    required this.ratioA,
    required this.household,
    required this.approvals,
    required this.enabled,
    required this.onOpenReport,
    super.key,
  });

  final String month;
  final Settlement? settlement;
  final MonthBreakdown breakdown;
  final List<Expense> expenses;
  final int correctionA;
  final int balanceA;
  final int ratioA;
  final HouseholdState? household;
  final IList<SettlementApproval> approvals;

  /// False under the loading skeleton.
  final bool enabled;
  final VoidCallback onOpenReport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settlement;
    final writer = ref.watch(settlementWriterProvider.notifier);
    final monthName = formatMonthYear(monthStart(month));
    final settlement = this.settlement;
    final isFuture = month.compareTo(monthKey(today())) >= 0;
    // Members outside the settlement see it, but only A and B approve, close and transfer.
    final settles = household?.iSettle ?? true;

    void closed() => showUndoSnackbar(context, message: t.closedMessage(month: monthName));

    Future<void> approve() async {
      final result = await writer.approve(month: month, balanceA: balanceA, ratioA: ratioA, correctionA: correctionA);
      if (result != null && context.mounted) closed();
    }

    Future<void> close() async {
      await writer.close(month: month, balanceA: balanceA, ratioA: ratioA, correctionA: correctionA);
      if (context.mounted) closed();
    }

    Future<void> reopen(Settlement current) async {
      final removed = await writer.reopen(current);
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: t.reopenedMessage(month: monthName),
        onUndo: () => unawaited(writer.restore(current, removed)),
      );
    }

    Future<void> exportRange() async {
      final range = await showAppSheet<({String from, String to})>(
        context,
        title: t.export.rangeTitle,
        builder: (_) => MonthRangeSheet(initial: month, firstMonth: household?.firstMonth),
      );
      if (range == null) return;
      final bytes = await ref.read(settlementExporterProvider.notifier).rangeXlsx(range.from, range.to);
      await AppShare.bytesFile(
        bytes,
        name: t.export.rangeFileName(from: range.from, to: range.to),
        mimeType: settlementXlsxMime,
      );
    }

    void export() => unawaited(
      AppShare.bytesFile(
        settlementXlsx(
          title: t.export.title(month: monthName),
          expenses: expenses,
          correctionA: correctionA,
          household: household,
        ),
        name: t.export.fileName(month: month),
        mimeType: settlementXlsxMime,
      ),
    );

    void showQr() => unawaited(
      showAppSheet<void>(
        context,
        title: t.qr.button,
        builder: (_) => TransferSheet(
          grosze: balanceA.abs(),
          title: t.export.title(month: monthName),
        ),
      ),
    );

    void requestTransfer() {
      final a = household?.settlerBySlot(MemberSlot.a)?.name ?? "A";
      final b = household?.settlerBySlot(MemberSlot.b)?.name ?? "B";
      final (from, to) = balanceA >= 0 ? (b, a) : (a, b);
      unawaited(
        AppShare.text(t.request.message(month: monthName, from: from, to: to, amount: formatMoney(balanceA.abs()))),
      );
    }

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        if (settlement == null && !settles)
          SizedBox(
            width: double.infinity,
            child: Text(
              t.approval.onlySettling(
                a: household?.settlerBySlot(MemberSlot.a)?.name ?? "A",
                b: household?.settlerBySlot(MemberSlot.b)?.name ?? "B",
              ),
              style: context.typo.secondary,
            ),
          )
        else if (settlement == null)
          _Approval(
            approvals: approvals,
            household: household,
            balanceA: balanceA,
            enabled: enabled && !isFuture,
            onApprove: () => unawaited(approve()),
            onWithdraw: () => unawaited(writer.withdraw(month)),
            onClose: () => unawaited(close()),
          )
        else if (settles) ...[
          if (balanceA != 0)
            AppButton(label: t.qr.button, icon: AppIcons.qrCode, variant: AppButtonVariant.soft, onPressed: showQr),
          if (balanceA != 0 && settlement.transferredAt == null)
            AppButton(
              label: t.request.button,
              icon: AppIcons.paperPlaneTilt,
              variant: AppButtonVariant.soft,
              onPressed: requestTransfer,
            ),
          if (balanceA != 0)
            AppButton(
              label: settlement.transferredAt == null ? t.markTransferred : t.unmarkTransferred,
              icon: AppIcons.handCoins,
              variant: settlement.transferredAt == null ? AppButtonVariant.primary : AppButtonVariant.soft,
              onPressed: () => unawaited(writer.setTransferred(settlement, done: settlement.transferredAt == null)),
            ),
          AppButton(label: t.reopen, variant: AppButtonVariant.text, onPressed: () => unawaited(reopen(settlement))),
        ],
        if (expenses.isNotEmpty)
          AppButton(
            label: t.export.button,
            icon: AppIcons.export,
            variant: AppButtonVariant.text,
            onPressed: enabled ? export : null,
          ),
        AppButton(
          label: t.export.range,
          variant: AppButtonVariant.text,
          onPressed: enabled ? () => unawaited(exportRange()) : null,
        ),
        AppButton(
          label: t.openReport,
          icon: AppIcons.chartBar,
          variant: AppButtonVariant.text,
          onPressed: onOpenReport,
        ),
      ],
    );
  }
}

/// Approve / withdraw / close, with who approved what.
class _Approval extends StatelessWidget {
  const _Approval({
    required this.approvals,
    required this.household,
    required this.balanceA,
    required this.enabled,
    required this.onApprove,
    required this.onWithdraw,
    required this.onClose,
  });

  final IList<SettlementApproval> approvals;
  final HouseholdState? household;
  final int balanceA;
  final bool enabled;
  final VoidCallback onApprove;
  final VoidCallback onWithdraw;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final t = context.t.settlement;
    final me = household?.me;
    final partner = household?.partner;
    final mine = approvals.where((approval) => approval.memberId == me?.id).firstOrNull;
    final theirs = approvals.where((approval) => approval.memberId == partner?.id).firstOrNull;
    final iApproved = mine != null && mine.balanceA == balanceA;
    final theyApproved = theirs != null && theirs.balanceA == balanceA;
    final status = switch ((partner, theirs)) {
      (null, _) => null,
      _ when iApproved && theyApproved => t.approval.both,
      (final partner?, null) => t.approval.waiting(name: partner.name),
      (final partner?, final approval?) when approval.balanceA != balanceA => t.approval.stale(
        name: partner.name,
        amount: formatMoney(approval.balanceA.abs()),
      ),
      (final partner?, _) => t.approval.approved(name: partner.name),
    };
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        if (status != null)
          SizedBox(
            width: double.infinity,
            child: Text(status, style: context.typo.secondary),
          ),
        if (iApproved && theyApproved)
          AppButton(label: t.close, icon: AppIcons.checkCircle, onPressed: enabled ? onClose : null)
        else if (iApproved)
          AppButton(label: t.withdraw, variant: AppButtonVariant.soft, onPressed: enabled ? onWithdraw : null)
        else
          AppButton(label: t.approve, icon: AppIcons.checkCircle, onPressed: enabled ? onApprove : null),
      ],
    );
  }
}
