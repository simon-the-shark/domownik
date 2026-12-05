import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart";

import "../../../config/spacing_config.dart";
import "../../../core/serverpod_client.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_text_field.dart";
import "../../../widgets/oczko.dart";
import "../hooks/use_email_sign_in.dart";

/// Sign-in with a one-time code sent by e-mail. Google sign-in replaces it once its client IDs are configured.
class SignInScreen extends HookConsumerWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.auth;
    final auth = useEmailSignIn(ref.watch(serverpodClientProvider));
    final loading = auth.isLoading;
    final error = auth.error;
    final (field, action, onAction) = switch (auth.currentScreen) {
      EmailOtpFlowScreen.verify => (
        AppTextField(
          controller: auth.verificationCodeController,
          label: t.codeLabel,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => auth.verifyOtpCode(),
          autofocus: true,
        ),
        t.signIn,
        auth.verifyOtpCode,
      ),
      EmailOtpFlowScreen.completeRegistration => (
        Text(t.newAccount, style: context.typo.body),
        t.createAccount,
        auth.finishOtpRegistration,
      ),
      _ => (
        AppTextField(
          controller: auth.emailController,
          label: t.emailLabel,
          hint: t.emailHint,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          textCapitalization: TextCapitalization.none,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => auth.startOtpLogin(),
        ),
        t.sendCode,
        auth.startOtpLogin,
      ),
    };
    return AppScreen(
      title: t.title,
      subtitle: t.subtitle,
      bottomPadding: AppSpacing.xxxl,
      slivers: [
        SliverToBoxAdapter(
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(alignment: Alignment.centerLeft, child: Oczko()),
                const Gap(AppSpacing.xl),
                if (auth.currentScreen == EmailOtpFlowScreen.verify) ...[
                  Text(t.codeSent(email: auth.emailController.text.trim()), style: context.typo.secondary),
                  const Gap(AppSpacing.md),
                ],
                field,
                if (error != null) ...[
                  const Gap(AppSpacing.sm),
                  Text(t.error, style: context.typo.secondary.copyWith(color: context.appColors.danger)),
                ],
                const Gap(AppSpacing.xl),
                AppButton(label: action, onPressed: loading ? null : onAction, expand: true),
                if (auth.canNavigateBack) ...[
                  const Gap(AppSpacing.sm),
                  AppButton(
                    label: t.changeEmail,
                    onPressed: loading ? null : auth.navigateBack,
                    variant: AppButtonVariant.text,
                    expand: true,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
