import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/status_badge.dart";
import "../../../widgets/undo_snackbar.dart";
import "../utils/apartment_format.dart";

class ApartmentBalanceCard extends StatelessWidget {
  const ApartmentBalanceCard({required this.balance, required this.interactive, super.key});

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
