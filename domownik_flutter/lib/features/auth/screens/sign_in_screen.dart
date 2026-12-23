import "dart:async";

import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:google_sign_in/google_sign_in.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../core/serverpod_client.dart";
import "../../../hooks/use_form_group.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/normalize_server_url.dart";
import "../../../utils/validate_form.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/oczko.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../hooks/use_google_sign_in.dart";
import "../models/sign_in_form.dart";
import "../utils/sign_in_error_details.dart";

/// Sign-in: the address of the household's server, then Google (the only sign-in method).
class SignInScreen extends HookConsumerWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.auth;
    final google = useGoogleSignIn(ref);
    final form = SignInFormForm(
      useFormGroup(() => SignInFormForm.formElements(SignInForm(serverUrl: ref.read(serverUrlProvider)))),
      null,
      null,
    );

    Future<void> signIn() async {
      if (!validateForm(form.form)) return;
      final url = normalizeServerUrl(form.model.serverUrl);
      if (url != null) await google.signIn(url);
    }

    final configured = googleSignInConfigured;
    return AppScreen(
      title: t.title,
      subtitle: t.subtitle,
      slivers: [
        SliverToBoxAdapter(
          child: ReactiveForm(
            formGroup: form.form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(alignment: Alignment.centerLeft, child: Oczko()),
                const Gap(AppSpacing.xl),
                ReactiveAppTextField<String>(
                  formControl: form.serverUrlControl,
                  label: t.serverLabel,
                  hint: t.serverHint,
                  keyboardType: TextInputType.url,
                  autofillHints: const [AutofillHints.url],
                  textCapitalization: TextCapitalization.none,
                  textInputAction: TextInputAction.go,
                  onSubmitted: (_) => unawaited(signIn()),
                  validationMessages: {ServerUrlValidator.message: (_) => t.serverInvalid},
                ),
                const Gap(AppSpacing.xs),
                Text(t.serverHelp, style: context.typo.secondary),
                if (google.error case final error?) ...[
                  const Gap(AppSpacing.sm),
                  Text(
                    error is GoogleSignInException && error.code == GoogleSignInExceptionCode.canceled
                        ? t.googleCanceled
                        : t.error,
                    style: context.typo.secondary.copyWith(color: context.appColors.danger),
                  ),
                  const Gap(AppSpacing.xs),
                  Text(t.errorDetails(details: signInErrorDetails(error)), style: context.typo.caption),
                ],
                const Gap(AppSpacing.xl),
                AppButton(
                  label: t.google,
                  icon: AppIcons.googleLogo,
                  expand: true,
                  onPressed: !configured || google.busy ? null : () => unawaited(signIn()),
                ),
                if (google.cancel case final cancel?) ...[
                  const Gap(AppSpacing.sm),
                  Text(t.browser.waiting, style: context.typo.secondary),
                  const Gap(AppSpacing.sm),
                  AppButton(
                    label: context.t.common.cancel,
                    variant: AppButtonVariant.text,
                    expand: true,
                    onPressed: cancel,
                  ),
                ],
                if (!configured) ...[const Gap(AppSpacing.sm), Text(t.googleMissing, style: context.typo.secondary)],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
