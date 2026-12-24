import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_async_action.dart";
import "../../../hooks/use_form_group.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/validate_form.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_checkbox.dart";
import "../../../widgets/connection_actions.dart";
import "../../../widgets/connection_card.dart";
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
    useEffect(() {
      unawaited(notifier.refresh());
      return null;
    }, const []);
    final form = CookidooSignInFormForm(
      useFormGroup(() => CookidooSignInFormForm.formElements(const CookidooSignInForm())),
      null,
      null,
    );

    Future<void> connect() async {
      if (!validateForm(form.form)) return;
      final model = form.model;
      if (await action.run(() => notifier.connect(model.email.trim(), model.password))) form.form.reset();
    }

    String errorText(Object error) => switch (error) {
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
    return ConnectionCard(
      icon: AppIcons.cookingPot,
      title: t.title,
      hint: t.hint,
      error: error == null ? null : errorText(error),
      children: [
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
          ConnectionActions(
            syncLabel: t.syncNow,
            onSync: action.busy ? null : () => unawaited(action.run(notifier.sync)),
            disconnectLabel: t.disconnect,
            onDisconnect: action.busy ? null : () => unawaited(action.run(notifier.disconnect)),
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
      ],
    );
  }
}
