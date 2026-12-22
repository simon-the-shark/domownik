import "dart:async";

import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_async_action.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/household_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "step_layout.dart";

/// The code for the other person. Asks the server for one when it opens without a [code].
class InviteStep extends HookConsumerWidget {
  const InviteStep({required this.code, required this.onCode, required this.onNext, super.key});

  /// The code created earlier, when the person comes back to this step.
  final String? code;
  final ValueChanged<String> onCode;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.onboarding;
    final action = useAsyncAction();

    void createCode() {
      final household = ref.read(householdActionsProvider.notifier);
      unawaited(action.run(() async => onCode(await household.createInvite())));
    }

    useEffect(() {
      if (code == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) createCode();
        });
      }
      return null;
    }, const []);

    return StepLayout(
      title: t.invite.title,
      subtitle: t.invite.subtitle,
      button: t.next,
      onButton: action.busy ? null : onNext,
      error: action.error == null ? null : t.error,
      child: _InviteCode(code: code, onRetry: action.busy ? null : createCode),
    );
  }
}

class _InviteCode extends StatelessWidget {
  const _InviteCode({required this.code, required this.onRetry});

  final String? code;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.t.onboarding.invite;
    final code = this.code;
    return AppCard(
      color: context.appColors.cobaltSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.codeLabel, style: context.typo.secondary.copyWith(color: context.appColors.onCobaltSoft)),
          const Gap(AppSpacing.xs),
          Text(code ?? "······", style: context.typo.amount.copyWith(color: context.appColors.cobalt)),
          const Gap(AppSpacing.md),
          if (code != null)
            AppButton(
              label: t.copy,
              icon: AppIcons.copy,
              variant: AppButtonVariant.soft,
              size: AppButtonSize.small,
              onPressed: () => Clipboard.setData(ClipboardData(text: code)),
            )
          else
            AppButton(label: t.retry, variant: AppButtonVariant.soft, size: AppButtonSize.small, onPressed: onRetry),
          const Gap(AppSpacing.md),
          Text(t.validity, style: context.typo.caption.copyWith(color: context.appColors.onCobaltSoft)),
        ],
      ),
    );
  }
}
