import "package:flutter/widgets.dart";

import "../config/spacing_config.dart";
import "../theme/app_icons.dart";
import "app_button.dart";

/// The buttons of a connected account on a `ConnectionCard`: sync now, sign in again when it needs that, disconnect.
class ConnectionActions extends StatelessWidget {
  const ConnectionActions({
    required this.syncLabel,
    required this.onSync,
    required this.disconnectLabel,
    required this.onDisconnect,
    this.reconnect,
    super.key,
  });

  final String syncLabel;

  /// Null disables the button, here and below.
  final VoidCallback? onSync;
  final String disconnectLabel;
  final VoidCallback? onDisconnect;

  /// Shown between the two when the account has to be allowed again.
  final ({String label, VoidCallback? onPressed})? reconnect;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: [
      AppButton(
        label: syncLabel,
        icon: AppIcons.arrowsClockwise,
        size: AppButtonSize.small,
        variant: AppButtonVariant.soft,
        onPressed: onSync,
      ),
      if (reconnect case (:final label, :final onPressed))
        AppButton(label: label, size: AppButtonSize.small, variant: AppButtonVariant.soft, onPressed: onPressed),
      AppButton(
        label: disconnectLabel,
        size: AppButtonSize.small,
        variant: AppButtonVariant.text,
        onPressed: onDisconnect,
      ),
    ],
  );
}
