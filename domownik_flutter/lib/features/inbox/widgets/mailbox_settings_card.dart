import "dart:async";

import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_async_action.dart";
import "../../../hooks/use_form_group.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/inbox_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../models/sender_form.dart";

/// The household address and who besides the two of you may send to it. Kept on the server, so editing needs the
/// internet; offline the card says so instead of pretending.
class MailboxSettingsCard extends HookConsumerWidget {
  const MailboxSettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.inbox;
    final mailbox = ref.watch(mailboxProvider).value;
    final action = useAsyncAction();
    final form = SenderFormForm(useFormGroup(() => SenderFormForm.formElements(const SenderForm())), null, null);
    final senders = mailbox?.trustedSenders ?? const <String>[];

    Future<void> save(List<String> next) => ref.read(inboxActionsProvider.notifier).setTrustedSenders(next);

    Future<void> add() async {
      if (!form.form.valid) {
        form.form.markAllAsTouched();
        return;
      }
      final sender = form.model.sender.trim().toLowerCase();
      if (await action.run(() => save([...senders, sender]))) form.form.reset();
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.at, size: AppSizes.icon, color: context.appColors.inkMuted),
              const Gap(AppSpacing.md),
              Expanded(child: Text(t.addressTitle, style: context.typo.section)),
            ],
          ),
          const Gap(AppSpacing.xs),
          if (mailbox?.address case final address?)
            Text(address, style: context.typo.bodyStrong.copyWith(color: context.appColors.cobalt))
          else
            Text(t.addressMissing, style: context.typo.secondary),
          if (mailbox?.address != null) ...[
            const Gap(AppSpacing.lg),
            Text(t.trusted.title, style: context.typo.bodyStrong),
            Text(t.trusted.hint, style: context.typo.secondary),
            const Gap(AppSpacing.sm),
            if (senders.isEmpty) Text(t.trusted.none, style: context.typo.secondary),
            for (final sender in senders)
              Row(
                children: [
                  Expanded(child: Text(sender, style: context.typo.body)),
                  AppIconButton(
                    icon: AppIcons.x,
                    tooltip: t.trusted.remove(sender: sender),
                    onPressed: () => unawaited(action.run(() => save([...senders]..remove(sender)))),
                  ),
                ],
              ),
            const Gap(AppSpacing.sm),
            ReactiveForm(
              formGroup: form.form,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ReactiveAppTextField<String>(
                      formControl: form.senderControl,
                      hint: t.trusted.placeholder,
                      keyboardType: TextInputType.emailAddress,
                      textCapitalization: TextCapitalization.none,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => unawaited(add()),
                      validationMessages: {SenderValidator.key: (_) => t.trusted.invalid},
                    ),
                  ),
                  const Gap(AppSpacing.sm),
                  AppButton(
                    label: t.trusted.add,
                    size: AppButtonSize.small,
                    variant: AppButtonVariant.soft,
                    onPressed: action.busy ? null : () => unawaited(add()),
                  ),
                ],
              ),
            ),
            if (action.error != null) ...[
              const Gap(AppSpacing.xs),
              Text(t.trusted.failed, style: context.typo.caption.copyWith(color: context.appColors.danger)),
            ],
          ],
        ],
      ),
    );
  }
}
