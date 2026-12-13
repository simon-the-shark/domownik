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
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../api/tomojdom_connection.dart";
import "../models/tomojdom_sign_in_form.dart";

/// Connects the household's ToMojDom account (settings → connections).
class TomojdomCard extends HookConsumerWidget {
  const TomojdomCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.apartment.connection;
    final status = ref.watch(tomojdomConnectionProvider);
    final notifier = ref.watch(tomojdomConnectionProvider.notifier);
    final action = useAsyncAction();
    final form = TomojdomSignInFormForm(
      useFormGroup(() => TomojdomSignInFormForm.formElements(const TomojdomSignInForm())),
      null,
      null,
    );

    Future<void> connect() async {
      if (!form.form.valid) {
        form.form.markAllAsTouched();
        return;
      }
      final model = form.model;
      final number = parseUserNumber(model.userNumber);
      if (number == null) return;
      if (await action.run(() => notifier.connect(number, model.password))) form.form.reset();
    }

    String errorText(Object? error) => switch (error) {
      ApartmentException(:final reason) || final ApartmentError reason => switch (reason) {
        ApartmentError.notConnected => t.errors.notConnected,
        ApartmentError.signInFailed => t.errors.signInFailed,
        ApartmentError.passwordChangeRequired => t.errors.passwordChangeRequired,
        ApartmentError.sessionExpired => t.errors.sessionExpired,
        ApartmentError.noCommunity => t.errors.noCommunity,
        ApartmentError.unreachable => t.errors.unreachable,
        ApartmentError.notMember => t.errors.notMember,
      },
      _ => t.needsInternet,
    };

    final current = status.value;
    final error = action.error ?? current?.error;
    // ToMojDom no longer takes the stored token: sign in again (same account and community) instead of disconnecting.
    final expired = current?.error == ApartmentError.sessionExpired;
    final userNumber = current?.userNumber;
    useEffect(() {
      if (expired && userNumber != null && (form.userNumberControl.value ?? "").isEmpty) {
        form.userNumberControl.value = "$userNumber";
      }
      return null;
    }, [expired, userNumber]);
    final lastSynced = current?.lastSyncedAt?.toLocal();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.buildingApartment, size: AppSizes.icon, color: context.appColors.inkMuted),
              const Gap(AppSpacing.md),
              Expanded(child: Text(t.title, style: context.typo.section)),
            ],
          ),
          const Gap(AppSpacing.xs),
          Text(t.hint, style: context.typo.secondary),
          const Gap(AppSpacing.md),
          if (current == null && !status.isLoading)
            Text(t.needsInternet, style: context.typo.secondary)
          else if ((current?.connected ?? false) && !expired) ...[
            Text(t.connected(number: "${current!.userNumber ?? ""}"), style: context.typo.bodyStrong),
            if (current.community case final community?) Text(community.name, style: context.typo.body),
            Text(
              lastSynced == null
                  ? t.never
                  : t.lastSynced(when: "${formatRelativeDay(lastSynced)} ${formatTime(lastSynced)}"),
              style: context.typo.secondary,
            ),
            if (current.communities.length > 1) ...[
              const Gap(AppSpacing.sm),
              Text(t.community, style: context.typo.caption),
              const Gap(AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final community in current.communities)
                    AppChip(
                      label: community.name,
                      selected: community.id == current.community?.id,
                      onTap: () {
                        if (action.busy || community.id == current.community?.id) return;
                        unawaited(action.run(() => notifier.setCommunity(community.id)));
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
                AppButton(
                  label: t.syncNow,
                  icon: AppIcons.arrowsClockwise,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.soft,
                  onPressed: action.busy ? null : () => unawaited(action.run(notifier.syncNow)),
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
                    formControl: form.userNumberControl,
                    label: t.userNumber,
                    keyboardType: TextInputType.number,
                    textCapitalization: TextCapitalization.none,
                    autofillHints: const [AutofillHints.username],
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
                    label: expired ? t.reconnect : t.connect,
                    icon: AppIcons.plugsConnected,
                    onPressed: action.busy ? null : () => unawaited(connect()),
                  ),
                  if (expired) ...[
                    const Gap(AppSpacing.xs),
                    AppButton(
                      label: t.disconnect,
                      size: AppButtonSize.small,
                      variant: AppButtonVariant.text,
                      onPressed: action.busy ? null : () => unawaited(action.run(notifier.disconnect)),
                    ),
                  ],
                ],
              ),
            ),
          if (error != null) ...[
            const Gap(AppSpacing.sm),
            Text(errorText(error), style: context.typo.caption.copyWith(color: context.appColors.danger)),
          ],
        ],
      ),
    );
  }
}
