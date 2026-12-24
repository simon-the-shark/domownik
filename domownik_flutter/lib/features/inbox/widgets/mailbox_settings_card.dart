import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/inbox_config.dart";
import "../../../config/spacing_config.dart";
import "../../../hooks/use_async_action.dart";
import "../../../hooks/use_form_group.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/inbox_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/validate_form.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/card_header.dart";
import "../../../widgets/copy_text.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../models/alias_form.dart";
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
    final own = mailbox?.ownAddresses ?? const <String>[];

    Future<void> save(List<String> next) => ref.read(inboxActionsProvider.notifier).setTrustedSenders(next);

    Future<void> add() async {
      if (!validateForm(form.form)) return;
      final sender = form.model.sender.trim().toLowerCase();
      if (await action.run(() => save([...senders, sender]))) form.form.reset();
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardHeader(icon: AppIcons.at, title: t.addressTitle),
          const Gap(AppSpacing.xs),
          if (mailbox?.address case final address?)
            _Address(address: address)
          else
            Text(t.addressMissing, style: context.typo.secondary),
          if (mailbox?.address != null) ...[
            if (own.isNotEmpty) ...[
              const Gap(AppSpacing.lg),
              Text(t.own.title, style: context.typo.bodyStrong),
              Text(t.own.hint, style: context.typo.secondary),
              const Gap(AppSpacing.sm),
              for (final address in own) Text(address, style: context.typo.body),
            ],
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
            if (senders.length >= InboxConfig.maxTrustedSenders)
              Text(t.trusted.full(n: InboxConfig.maxTrustedSenders), style: context.typo.secondary)
            else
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

/// The address with copy and "Zmień": a short alias of your own (`<local>+<alias>@<domain>`), checked on the server.
class _Address extends HookConsumerWidget {
  const _Address({required this.address});

  final String address;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.inbox.alias;
    final editing = useState(false);
    final action = useAsyncAction();
    final plus = address.indexOf("+");
    final at = address.lastIndexOf("@");
    final current = plus < 0 || at < plus ? "" : address.substring(plus + 1, at);
    final form = AliasFormForm(
      useFormGroup(() => AliasFormForm.formElements(AliasForm(alias: current)), [current]),
      null,
      null,
    );

    Future<void> save() async {
      if (!validateForm(form.form)) return;
      final alias = form.model.alias.trim().toLowerCase();
      if (alias == current) {
        editing.value = false;
        return;
      }
      if (await action.run(() => ref.read(inboxActionsProvider.notifier).setAlias(alias))) editing.value = false;
    }

    final style = context.typo.bodyStrong.copyWith(color: context.appColors.cobalt);
    if (!editing.value) {
      return Row(
        children: [
          Expanded(child: Text(address, style: style)),
          AppIconButton(
            icon: AppIcons.copy,
            tooltip: context.t.common.copy,
            onPressed: () => copyText(context, address, message: context.t.inbox.copied),
          ),
          AppIconButton(icon: AppIcons.pencilSimple, tooltip: t.change, onPressed: () => editing.value = true),
        ],
      );
    }
    final prefix = plus < 0 ? "" : address.substring(0, plus + 1);
    final domain = at < 0 ? "" : address.substring(at);
    return ReactiveForm(
      formGroup: form.form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReactiveAppTextField<String>(
            formControl: form.aliasControl,
            label: t.label(prefix: prefix, domain: domain),
            hint: t.hint,
            autofocus: true,
            textCapitalization: TextCapitalization.none,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => unawaited(save()),
            validationMessages: {AliasValidator.key: (_) => t.invalid},
          ),
          const Gap(AppSpacing.xs),
          Text(t.warning, style: context.typo.caption.copyWith(color: context.appColors.inkMuted)),
          if (action.error case final error?) ...[
            const Gap(AppSpacing.xs),
            Text(switch (error) {
              MailboxAliasException(reason: MailboxAliasError.taken) => t.taken,
              MailboxAliasException(reason: MailboxAliasError.invalid) => t.invalid,
              _ => t.failed,
            }, style: context.typo.caption.copyWith(color: context.appColors.danger)),
          ],
          const Gap(AppSpacing.sm),
          Row(
            children: [
              AppButton(
                label: context.t.common.save,
                size: AppButtonSize.small,
                variant: AppButtonVariant.soft,
                onPressed: action.busy ? null : () => unawaited(save()),
              ),
              const Gap(AppSpacing.sm),
              AppButton(
                label: context.t.common.cancel,
                size: AppButtonSize.small,
                variant: AppButtonVariant.text,
                onPressed: () {
                  form.aliasControl.value = current;
                  editing.value = false;
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
