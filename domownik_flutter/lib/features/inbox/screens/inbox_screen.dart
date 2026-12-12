import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/inbox_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/undo_snackbar.dart";
import "../widgets/inbox_card.dart";
import "inbox_screen_fixtures.dart";

/// "Do przejrzenia": what came to the household e-mail. Each message becomes an expense or a deadline only through
/// its form, so a person checks every field before it is saved.
class InboxScreen extends ConsumerWidget {
  const InboxScreen({
    required this.onBack,
    required this.onExpense,
    required this.onDeadline,
    this.bankPayments,
    super.key,
  });

  final VoidCallback onBack;

  /// Opens the expense form filled from the message with this id.
  final ValueChanged<String> onExpense;

  /// Opens the deadline form filled from the message with this id.
  final ValueChanged<String> onDeadline;

  /// Payments from the household's bank waiting for review (a sliver), shown above the messages.
  final Widget? bankPayments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.inbox;
    final inbox = ref.watch(pendingInboxProvider);
    final actions = ref.watch(inboxActionsProvider.notifier);

    void dismiss(InboxDocument document) {
      unawaited(actions.setStatus(document, InboxStatus.dismissed));
      showUndoSnackbar(
        context,
        message: t.dismissed,
        onUndo: () => unawaited(actions.setStatus(document, InboxStatus.pending)),
      );
    }

    List<Widget> cards(List<InboxDocument> documents, {required bool interactive}) => [
      SliverList.list(
        children: [
          for (final document in documents)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: InboxCard(
                document: document,
                onExpense: interactive ? () => onExpense(document.id!.uuid) : () {},
                onDeadline: interactive ? () => onDeadline(document.id!.uuid) : () {},
                onDismiss: interactive ? () => dismiss(document) : () {},
              ),
            ),
        ],
      ),
    ];

    return AppScreen(
      title: t.title,
      subtitle: inbox.value == null ? null : t.subtitle(n: inbox.value!.length),
      leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: context.t.common.back, onPressed: onBack),
      slivers: [
        const SliverToBoxAdapter(child: _AddressCard()),
        const SliverGap(AppSpacing.md),
        ?bankPayments,
        ...switch (inbox) {
          AsyncError(:final error, :final stackTrace) => [
            SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace)),
          ],
          AsyncData(:final value) when value.isEmpty => [
            SliverToBoxAdapter(
              child: EmptyState(message: t.empty, icon: AppIcons.tray),
            ),
          ],
          AsyncData(:final value) => cards(value.toList(), interactive: true),
          _ => [
            Skeletonizer.sliver(child: SliverMainAxisGroup(slivers: cards(inboxScreenFixture, interactive: false))),
          ],
        },
      ],
    );
  }
}

/// The household address, to forward invoices to. Comes from the server, so it is missing while offline.
class _AddressCard extends ConsumerWidget {
  const _AddressCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.inbox;
    final address = ref.watch(mailboxProvider).value?.address;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.addressTitle, style: context.typo.section),
          const Gap(AppSpacing.xs),
          Text(address == null ? t.addressMissing : t.addressHint, style: context.typo.secondary),
          if (address != null) ...[
            const Gap(AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Text(address, style: context.typo.bodyStrong.copyWith(color: context.appColors.cobalt)),
                ),
                AppButton(
                  label: context.t.common.copy,
                  icon: AppIcons.copy,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.soft,
                  onPressed: () {
                    unawaited(Clipboard.setData(ClipboardData(text: address)));
                    showUndoSnackbar(context, message: t.copied);
                  },
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
