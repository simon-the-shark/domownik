import "dart:async";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/bank_sync_config.dart";
import "../../../config/spacing_config.dart";
import "../../../core/open_url.dart";
import "../../../hooks/use_async_action.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/household_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_chip.dart";
import "../api/bank_link.dart";

/// Connects the household's banks (settings → connections). Hidden when the server does not offer bank sync to
/// this household.
class BankCard extends HookConsumerWidget {
  const BankCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.bank.connection;
    final status = ref.watch(bankLinkProvider);
    final notifier = ref.watch(bankLinkProvider.notifier);
    final action = useAsyncAction();
    final banks = useState<List<BankInfo>?>(null);
    final opened = useState(false);
    final cannotOpen = useState(false);

    // Back from the bank's page: the server has the new connection by now.
    useOnAppLifecycleStateChange((_, state) {
      if (state == AppLifecycleState.resumed && opened.value) {
        opened.value = false;
        ref.invalidate(bankLinkProvider);
      }
    });

    final current = status.value;
    if (current != null && !current.available) return const SizedBox.shrink();

    Future<void> connect(String bankName) async {
      cannotOpen.value = false;
      Uri? url;
      final ok = await action.run(() async => url = await notifier.connect(bankName));
      if (!ok || url == null) return;
      banks.value = null;
      opened.value = await openExternalUrl(url!);
      cannotOpen.value = !opened.value;
    }

    Future<void> showBanks() async {
      final ok = await action.run(() async => banks.value = await notifier.banks());
      if (!ok) banks.value = null;
    }

    String errorText(Object? error) => switch (error) {
      BankException(:final reason) || final BankError reason => switch (reason) {
        BankError.notAvailable => t.errors.notAvailable,
        BankError.notMember => t.errors.notMember,
        BankError.notConnected => t.errors.notConnected,
        BankError.authFailed => t.errors.authFailed,
        BankError.consentExpired => t.errors.consentExpired,
        BankError.unreachable => t.errors.unreachable,
      },
      _ => t.needsInternet,
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.bank, size: AppSizes.icon, color: context.appColors.inkMuted),
              const Gap(AppSpacing.md),
              Expanded(child: Text(t.title, style: context.typo.section)),
            ],
          ),
          const Gap(AppSpacing.xs),
          Text(t.hint, style: context.typo.secondary),
          const Gap(AppSpacing.md),
          if (current == null && !status.isLoading)
            Text(t.needsInternet, style: context.typo.secondary)
          else if (current != null) ...[
            for (final connection in current.connections) ...[
              _ConnectionView(
                connection: connection,
                busy: action.busy,
                onAccount: (account, {required payerId, required enabled}) =>
                    unawaited(action.run(() => notifier.setAccount(account, payerId: payerId, enabled: enabled))),
                onReconnect: () => unawaited(connect(connection.bankName)),
                onDisconnect: () => unawaited(action.run(() => notifier.disconnect(connection))),
                errorText: errorText,
              ),
              const Gap(AppSpacing.md),
            ],
            if (banks.value case final list?) ...[
              Text(list.isEmpty ? t.noBanks : t.chooseBank, style: context.typo.caption),
              const Gap(AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final bank in list)
                    AppChip(
                      label: bank.name,
                      selected: false,
                      onTap: () {
                        if (!action.busy) unawaited(connect(bank.name));
                      },
                    ),
                ],
              ),
            ] else
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  AppButton(
                    label: t.addBank,
                    icon: AppIcons.plugsConnected,
                    size: AppButtonSize.small,
                    variant: current.connections.isEmpty ? AppButtonVariant.primary : AppButtonVariant.soft,
                    onPressed: action.busy ? null : () => unawaited(showBanks()),
                  ),
                  if (current.connections.isNotEmpty)
                    AppButton(
                      label: t.syncNow,
                      icon: AppIcons.arrowsClockwise,
                      size: AppButtonSize.small,
                      variant: AppButtonVariant.soft,
                      onPressed: action.busy ? null : () => unawaited(action.run(notifier.syncNow)),
                    ),
                ],
              ),
            if (opened.value) ...[const Gap(AppSpacing.sm), Text(t.opening, style: context.typo.caption)],
          ],
          if (action.error != null || cannotOpen.value) ...[
            const Gap(AppSpacing.sm),
            Text(
              cannotOpen.value ? t.errors.cannotOpen : errorText(action.error),
              style: context.typo.caption.copyWith(color: context.appColors.danger),
            ),
          ],
        ],
      ),
    );
  }
}

/// One bank: its consent, accounts (who pays from each, whether it is read) and actions.
class _ConnectionView extends ConsumerWidget {
  const _ConnectionView({
    required this.connection,
    required this.busy,
    required this.onAccount,
    required this.onReconnect,
    required this.onDisconnect,
    required this.errorText,
  });

  final BankConnectionInfo connection;
  final bool busy;
  final void Function(BankAccountInfo account, {required UuidValue? payerId, required bool enabled}) onAccount;
  final VoidCallback onReconnect;
  final VoidCallback onDisconnect;
  final String Function(Object? error) errorText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.bank.connection;
    final members = ref.watch(householdStateProvider).value?.members.toList() ?? const <Member>[];
    final lastSynced = connection.lastSyncedAt?.toLocal();
    final error = connection.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(connection.bankName, style: context.typo.bodyStrong),
        Text(t.validUntil(day: formatDay(readDay(connection.validUntil.toLocal()))), style: context.typo.secondary),
        Text(
          lastSynced == null
              ? t.never
              : t.lastSynced(when: "${formatRelativeDay(lastSynced)} ${formatTime(lastSynced)}"),
          style: context.typo.secondary,
        ),
        if (error != null)
          Text(errorText(error), style: context.typo.caption.copyWith(color: context.appColors.danger)),
        for (final account in connection.accounts) ...[
          const Gap(AppSpacing.sm),
          Text(account.label, style: context.typo.body),
          const Gap(AppSpacing.xs),
          Text(t.payer, style: context.typo.caption),
          const Gap(AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final member in members)
                AppChip(
                  label: member.name,
                  selected: account.payerId == member.id,
                  onTap: () {
                    if (!busy) onAccount(account, payerId: member.id, enabled: account.enabled);
                  },
                ),
              AppChip(
                label: t.joint,
                selected: account.payerId == null,
                onTap: () {
                  if (!busy) onAccount(account, payerId: null, enabled: account.enabled);
                },
              ),
              AppChip(
                label: t.read,
                icon: account.enabled ? AppIcons.check : null,
                selected: account.enabled,
                onTap: () {
                  if (!busy) onAccount(account, payerId: account.payerId, enabled: !account.enabled);
                },
              ),
            ],
          ),
        ],
        const Gap(AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            if (error == BankError.consentExpired ||
                connection.validUntil.isBefore(clock.now().toUtc().add(BankSyncConfig.reconnectBefore)))
              AppButton(
                label: t.reconnect,
                icon: AppIcons.plugsConnected,
                size: AppButtonSize.small,
                variant: AppButtonVariant.soft,
                onPressed: busy ? null : onReconnect,
              ),
            AppButton(
              label: t.disconnect,
              size: AppButtonSize.small,
              variant: AppButtonVariant.text,
              onPressed: busy ? null : onDisconnect,
            ),
          ],
        ),
      ],
    );
  }
}
