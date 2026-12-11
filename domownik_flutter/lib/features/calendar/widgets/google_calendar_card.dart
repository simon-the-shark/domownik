import "dart:async";

import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_async_action.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/google_calendar_status.dart";
import "../../../providers/google_calendar_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";

/// Connects this phone's person to Google Calendar (settings → connections).
class GoogleCalendarCard extends HookConsumerWidget {
  const GoogleCalendarCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.calendar.google;
    final status = ref.watch(googleCalendarProvider).value ?? const GoogleCalendarStatus();
    final notifier = ref.watch(googleCalendarProvider.notifier);
    final action = useAsyncAction();
    final error = switch (status.error) {
      GoogleSyncError.authorization => t.errors.authorization,
      GoogleSyncError.apiDisabled => t.errors.apiDisabled,
      GoogleSyncError.offline => t.errors.offline,
      GoogleSyncError.failed => t.errors.failed,
      null => action.error == null ? null : t.errors.connect,
    };
    final lastSync = status.lastSyncAt;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.googleLogo, size: AppSizes.icon, color: context.appColors.inkMuted),
              const Gap(AppSpacing.md),
              Expanded(child: Text(t.title, style: context.typo.section)),
            ],
          ),
          const Gap(AppSpacing.xs),
          Text(t.hint, style: context.typo.secondary),
          const Gap(AppSpacing.md),
          if (!status.available)
            Text(t.unavailable, style: context.typo.secondary)
          else if (status.enabled) ...[
            Text(
              status.email == null ? t.connectedNoEmail : t.connected(email: status.email!),
              style: context.typo.bodyStrong,
            ),
            if (status.syncing)
              Text(t.syncing, style: context.typo.secondary)
            else if (lastSync != null)
              Text(t.lastSync(time: formatTime(lastSync)), style: context.typo.secondary),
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
                  onPressed: status.syncing ? null : () => unawaited(notifier.sync()),
                ),
                if (status.error == GoogleSyncError.authorization)
                  AppButton(
                    label: t.reconnect,
                    size: AppButtonSize.small,
                    variant: AppButtonVariant.soft,
                    onPressed: action.busy ? null : () => unawaited(action.run(notifier.connect)),
                  ),
                AppButton(
                  label: t.disconnect,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.text,
                  onPressed: action.busy ? null : () => unawaited(action.run(notifier.disconnect)),
                ),
              ],
            ),
          ] else
            AppButton(
              label: t.connect,
              icon: AppIcons.googleLogo,
              onPressed: action.busy ? null : () => unawaited(action.run(notifier.connect)),
            ),
          if (error != null) ...[
            const Gap(AppSpacing.sm),
            Text(error, style: context.typo.caption.copyWith(color: context.appColors.danger)),
          ],
        ],
      ),
    );
  }
}
