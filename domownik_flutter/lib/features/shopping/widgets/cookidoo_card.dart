import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_async_action.dart";
import "../../../hooks/use_form_group.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_checkbox.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../api/cookidoo_repository.dart";
import "../models/cookidoo_sign_in_form.dart";

/// Connects the household's Cookidoo account (settings → connections).
class CookidooCard extends HookConsumerWidget {
  const CookidooCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.shopping.cookidoo;
    final status = ref.watch(cookidooProvider);
    final notifier = ref.watch(cookidooProvider.notifier);
    final action = useAsyncAction();
    final form = CookidooSignInFormForm(
      useFormGroup(() => CookidooSignInFormForm.formElements(const CookidooSignInForm())),
      null,
      null,
    );

    Future<void> connect() async {
      if (!form.form.valid) {
        form.form.markAllAsTouched();
        return;
      }
      final model = form.model;
      if (await action.run(() => notifier.connect(model.email.trim(), model.password))) form.form.reset();
    }

    String errorText(Object? error, CookidooStatus? current) => switch (error ?? current?.error) {
      CookidooException(:final reason) || final CookidooError reason => switch (reason) {
        CookidooError.signInFailed => t.errors.signInFailed,
        CookidooError.unreachable => t.errors.unreachable,
        CookidooError.notConnected => t.errors.notConnected,
        CookidooError.notMember => t.errors.notMember,
      },
      _ => t.needsInternet,
    };

    final current = status.value;
    final error = action.error ?? current?.error;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.cookingPot, size: AppSizes.icon, color: context.appColors.inkMuted),
              const Gap(AppSpacing.md),
              Expanded(child: Text(t.title, style: context.typo.section)),
            ],
          ),
          const Gap(AppSpacing.xs),
          Text(t.hint, style: context.typo.secondary),
          const Gap(AppSpacing.md),
          if (current == null && !status.isLoading)
            Text(t.needsInternet, style: context.typo.secondary)
          else if (current?.connected ?? false) ...[
            Text(t.connected(email: current!.email ?? ""), style: context.typo.bodyStrong),
            const Gap(AppSpacing.sm),
            Row(
              children: [
                AppCheckbox(
                  value: current.pushAdditional,
                  semanticLabel: t.pushAdditional,
                  onChanged: (value) => unawaited(action.run(() => notifier.setPushAdditional(value: value))),
                ),
                const Gap(AppSpacing.sm),
                Expanded(child: Text(t.pushAdditional, style: context.typo.body)),
              ],
            ),
            const Gap(AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                AppButton(
                  label: t.syncNow,
                  icon: AppIcons.arrowsClockwise,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.soft,
                  onPressed: action.busy ? null : () => unawaited(action.run(notifier.sync)),
                ),
                AppButton(
                  label: t.disconnect,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.text,
                  onPressed: action.busy ? null : () => unawaited(action.run(notifier.disconnect)),
                ),
              ],
            ),
          ] else if (current != null)
            ReactiveForm(
              formGroup: form.form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ReactiveAppTextField<String>(
                    formControl: form.emailControl,
                    label: t.email,
                    keyboardType: TextInputType.emailAddress,
                    textCapitalization: TextCapitalization.none,
                    autofillHints: const [AutofillHints.email],
                  ),
                  const Gap(AppSpacing.sm),
                  ReactiveAppTextField<String>(
                    formControl: form.passwordControl,
                    label: t.password,
                    obscureText: true,
                    textCapitalization: TextCapitalization.none,
                    autofillHints: const [AutofillHints.password],
                    onSubmitted: (_) => unawaited(connect()),
                  ),
                  const Gap(AppSpacing.md),
                  AppButton(
                    label: t.connect,
                    icon: AppIcons.plugsConnected,
                    onPressed: action.busy ? null : () => unawaited(connect()),
                  ),
                ],
              ),
            ),
          if (error != null) ...[
            const Gap(AppSpacing.sm),
            Text(errorText(error, current), style: context.typo.caption.copyWith(color: context.appColors.danger)),
          ],
        ],
      ),
    );
  }
}
