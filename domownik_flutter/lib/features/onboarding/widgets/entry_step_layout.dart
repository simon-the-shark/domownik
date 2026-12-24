import "dart:async";

import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_async_action.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/account_provider.dart";
import "../../../providers/auth_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/delete_account_button.dart";
import "../../../widgets/oczko.dart";
import "step_layout.dart";

/// The two ways into a household, founding one and joining with a code: a short form, a link to the other way and
/// the ways out of onboarding before the household exists: signing out (e.g. the wrong account) and deleting the account.
class EntryStepLayout extends ConsumerWidget {
  const EntryStepLayout({
    required this.title,
    required this.subtitle,
    required this.fields,
    required this.button,
    required this.onButton,
    required this.action,
    required this.error,
    required this.switchLabel,
    required this.onSwitch,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<Widget> fields;
  final String button;
  final VoidCallback onButton;

  /// The step's action; signing out runs in it too, so the two never overlap.
  final AsyncAction action;
  final String? error;
  final String switchLabel;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context, WidgetRef ref) => StepLayout(
    header: const Oczko(),
    title: title,
    subtitle: subtitle,
    button: button,
    onButton: action.busy ? null : onButton,
    error: error,
    child: Column(
      children: [
        Column(spacing: AppSpacing.lg, children: fields),
        const Gap(AppSpacing.md),
        AppButton(label: switchLabel, variant: AppButtonVariant.text, onPressed: action.busy ? null : onSwitch),
        const Gap(AppSpacing.sm),
        AppButton(
          label: context.t.onboarding.signOut,
          icon: AppIcons.signOut,
          variant: AppButtonVariant.text,
          onPressed: action.busy ? null : () => unawaited(action.run(() => ref.read(authProvider.notifier).signOut())),
        ),
        DeleteAccountButton(
          household: null,
          enabled: !action.busy,
          onDelete: ref.watch(accountActionsProvider.notifier).delete,
        ),
      ],
    ),
  );
}
