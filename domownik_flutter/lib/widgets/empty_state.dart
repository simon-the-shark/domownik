// Used by the features (HANDOFF steps 5+). Remove this line once something imports it.
// ignore_for_file: unused-files, unused-code
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";
import "app_button.dart";

/// Inviting empty state: one sentence and an action, no illustration.
class EmptyState extends StatelessWidget {
  const EmptyState({required this.message, this.actionLabel, this.onAction, this.icon, super.key});

  final String message;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final actionLabel = this.actionLabel;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
      child: Column(
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppSizes.icon, color: context.appColors.inkMuted),
            const Gap(AppSpacing.md),
          ],
          Text(
            message,
            style: context.typo.body.copyWith(color: context.appColors.inkMuted),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null) ...[
            const Gap(AppSpacing.lg),
            AppButton(label: actionLabel, onPressed: onAction, variant: AppButtonVariant.soft),
          ],
        ],
      ),
    );
  }
}
