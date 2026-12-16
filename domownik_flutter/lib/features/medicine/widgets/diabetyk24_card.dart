import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_async_action.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../api/diabetyk24_repository.dart";
import "../utils/diabetyk24_proposals.dart";

/// Diabetyk24 orders offered as purchases (diabetes section). Signed out, it offers to connect the account.
class Diabetyk24Card extends HookConsumerWidget {
  const Diabetyk24Card({
    required this.supplies,
    required this.purchases,
    required this.onConnect,
    required this.onRecord,
    super.key,
  });

  final List<Medicine> supplies;
  final IList<MedicinePurchase> purchases;

  /// Opens the sign-in WebView.
  final VoidCallback onConnect;

  /// Opens the purchase sheet filled from the order line.
  final ValueChanged<Diabetyk24Proposal> onRecord;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.medicine.diabetyk24;
    final status = ref.watch(diabetyk24Provider).value;
    final notifier = ref.watch(diabetyk24Provider.notifier);
    final action = useAsyncAction();
    // Checks the orders when the cabinet opens, at most once a day (Diabetyk24Config.refreshInterval).
    useEffect(() {
      unawaited(notifier.refresh());
      return null;
    }, const []);
    if (status == null) return const SizedBox.shrink();

    final header = Row(
      children: [
        Icon(AppIcons.storefront, size: AppSizes.icon, color: context.appColors.inkMuted),
        const Gap(AppSpacing.md),
        Expanded(child: Text(t.title, style: context.typo.section)),
      ],
    );

    if (!status.connected) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            header,
            const Gap(AppSpacing.xs),
            Text(t.hint, style: context.typo.secondary),
            const Gap(AppSpacing.md),
            AppButton(
              label: t.connect,
              icon: AppIcons.plugsConnected,
              variant: AppButtonVariant.soft,
              onPressed: onConnect,
            ),
          ],
        ),
      );
    }

    final proposals = diabetyk24Proposals(
      orders: status.orders,
      purchases: purchases,
      supplies: supplies,
      dismissed: status.dismissed,
    );
    final checkedAt = status.checkedAt;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          const Gap(AppSpacing.sm),
          switch (status.problem) {
            Diabetyk24Problem.signedOut => Text(t.signedOut, style: context.typo.bodyStrong),
            Diabetyk24Problem.unreachable => Text(t.unreachable, style: context.typo.secondary),
            null when proposals.isEmpty => Text(t.noNewOrders, style: context.typo.secondary),
            null => Text(t.newOrders(n: proposals.length), style: context.typo.secondary),
          },
          if (supplies.isEmpty && proposals.isNotEmpty) ...[
            const Gap(AppSpacing.xs),
            Text(context.t.medicine.purchase.noSupplies, style: context.typo.secondary),
          ],
          for (final proposal in proposals) ...[
            const Gap(AppSpacing.md),
            _ProposalRow(
              proposal: proposal,
              onRecord: supplies.isEmpty ? null : () => onRecord(proposal),
              onSkip: () => unawaited(action.run(() => notifier.dismiss([proposal.ref]))),
            ),
          ],
          const Gap(AppSpacing.md),
          if (checkedAt != null)
            Text(t.checkedAt(when: formatRelativeDay(dateOnly(checkedAt))), style: context.typo.caption),
          const Gap(AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (status.problem == Diabetyk24Problem.signedOut)
                AppButton(
                  label: t.signInAgain,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.soft,
                  onPressed: onConnect,
                )
              else
                AppButton(
                  label: t.checkNow,
                  icon: AppIcons.arrowsClockwise,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.soft,
                  onPressed: action.busy ? null : () => unawaited(action.run(() => notifier.refresh(force: true))),
                ),
              if (proposals.length > 1)
                AppButton(
                  label: t.skipAll,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.text,
                  onPressed: action.busy
                      ? null
                      : () => unawaited(action.run(() => notifier.dismiss(proposals.map((p) => p.ref)))),
                ),
              AppButton(
                label: t.disconnect,
                size: AppButtonSize.small,
                variant: AppButtonVariant.text,
                onPressed: action.busy ? null : () => unawaited(action.run(notifier.disconnect)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProposalRow extends StatelessWidget {
  const _ProposalRow({required this.proposal, required this.onRecord, required this.onSkip});

  final Diabetyk24Proposal proposal;
  final VoidCallback? onRecord;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final t = context.t.medicine.diabetyk24;
    final order = proposal.order;
    final units = proposal.item.units;
    final detail = units == null
        ? t.orderDetail(number: order.number, day: formatDay(order.placedOn))
        : t.orderDetailUnits(number: order.number, day: formatDay(order.placedOn), n: units);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(proposal.item.name, style: context.typo.bodyStrong),
        Text(detail, style: context.typo.secondary),
        if (proposal.medicine case final medicine?) Text(t.matches(name: medicine.name), style: context.typo.caption),
        const Gap(AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            AppButton(
              label: context.t.medicine.purchase.title,
              size: AppButtonSize.small,
              variant: AppButtonVariant.soft,
              onPressed: onRecord,
            ),
            AppButton(label: t.skip, size: AppButtonSize.small, variant: AppButtonVariant.text, onPressed: onSkip),
          ],
        ),
      ],
    );
  }
}
