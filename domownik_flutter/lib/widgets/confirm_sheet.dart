import "dart:async";

import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../hooks/use_async_action.dart";
import "../i18n/strings.g.dart";
import "../theme/theme_context.dart";
import "app_button.dart";

/// Asks before something that can't be undone, in `showAppSheet`: what it changes, [confirm] and a way back. Closes
/// itself once [onConfirm] is done; when it fails the sheet stays and [errorText] says why.
class ConfirmSheet extends HookWidget {
  const ConfirmSheet({
    required this.paragraphs,
    required this.confirm,
    required this.working,
    required this.errorText,
    required this.onConfirm,
    super.key,
  });

  final List<String> paragraphs;
  final String confirm;

  /// The button's label while [onConfirm] runs.
  final String working;
  final String Function(Object error) errorText;
  final Future<void> Function() onConfirm;

  @override
  Widget build(BuildContext context) {
    final action = useAsyncAction();

    Future<void> run() async {
      // The router may have replaced the screen, and this sheet with it.
      if (await action.run(onConfirm) && context.mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        Navigator.of(context).pop();
      }
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, paragraph) in paragraphs.indexed) ...[
            if (index > 0) const Gap(AppSpacing.sm),
            Text(paragraph, style: context.typo.body),
          ],
          if (action.error case final error?) ...[
            const Gap(AppSpacing.md),
            Text(errorText(error), style: context.typo.secondary.copyWith(color: context.appColors.danger)),
          ],
          const Gap(AppSpacing.lg),
          AppButton(
            label: action.busy ? working : confirm,
            expand: true,
            onPressed: action.busy ? null : () => unawaited(run()),
          ),
          const Gap(AppSpacing.sm),
          AppButton(
            label: context.t.common.cancel,
            variant: AppButtonVariant.text,
            expand: true,
            onPressed: action.busy ? null : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
