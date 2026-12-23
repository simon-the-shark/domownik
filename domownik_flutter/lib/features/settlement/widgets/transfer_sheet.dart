import "dart:async";

import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:qr_flutter/qr_flutter.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/payout_details_provider.dart";
import "../../../theme/app_colors.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/transfer_qr.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../../../widgets/undo_snackbar.dart";
import "../models/payout_form.dart";

/// Account, BLIK phone and the transfer QR. The details stay on this phone.
class TransferSheet extends ConsumerWidget {
  const TransferSheet({required this.grosze, required this.title, super.key});

  /// Amount to transfer, in grosze, already positive.
  final int grosze;

  /// What the transfer is for, e.g. "Rozliczenie listopada".
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(payoutDetailsProvider)) {
      AsyncData(:final value) => _Form(initial: value, grosze: grosze, title: title),
      AsyncError(:final error, :final stackTrace) => ErrorView(error, stackTrace: stackTrace),
      _ => const SizedBox(height: AppSpacing.xxxl),
    };
  }
}

class _Form extends HookConsumerWidget {
  const _Form({required this.initial, required this.grosze, required this.title});

  final PayoutDetails initial;
  final int grosze;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settlement.qr;
    final form = PayoutFormForm(
      useFormGroup(
        () => PayoutFormForm.formElements(PayoutForm(account: initial.account, name: initial.name, blik: initial.blik)),
      ),
      null,
      null,
    );
    final account = useStream(form.accountControl.valueChanges, initialData: form.accountControl.value).data ?? "";
    final name = useStream(form.nameControl.valueChanges, initialData: form.nameControl.value).data ?? "";
    final payload = transferQrPayload(account: account, grosze: grosze, name: name, title: title);

    Future<void> save() async {
      final model = form.model;
      await ref.read(payoutDetailsProvider.notifier).save(account: model.account, name: model.name, blik: model.blik);
      if (context.mounted) showUndoSnackbar(context, message: t.saved);
    }

    return ReactiveForm(
      formGroup: form.form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (payload != null) ...[
            Center(
              // Dark on light in the dark theme too: many bank apps can't read a code in inverted colours.
              child: QrImageView(
                data: payload,
                size: 220,
                backgroundColor: AppColors.light.surface,
                eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.light.ink),
                dataModuleStyle: QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: AppColors.light.ink,
                ),
              ),
            ),
            const Gap(AppSpacing.md),
          ] else
            Text(t.missing, style: context.typo.secondary),
          const Gap(AppSpacing.md),
          ReactiveAppTextField<String>(formControl: form.accountControl, label: t.account, hint: t.accountHint),
          const Gap(AppSpacing.md),
          ReactiveAppTextField<String>(formControl: form.nameControl, label: t.name),
          const Gap(AppSpacing.md),
          ReactiveAppTextField<String>(formControl: form.blikControl, label: t.blik, hint: t.blikHint),
          if ((form.blikControl.value ?? "").trim().isNotEmpty) ...[
            const Gap(AppSpacing.sm),
            AppButton(
              label: t.copyBlik,
              variant: AppButtonVariant.text,
              onPressed: () => Clipboard.setData(ClipboardData(text: form.blikControl.value!.trim())),
            ),
          ],
          const Gap(AppSpacing.lg),
          AppButton(label: t.save, expand: true, onPressed: () => unawaited(save())),
        ],
      ),
    );
  }
}
