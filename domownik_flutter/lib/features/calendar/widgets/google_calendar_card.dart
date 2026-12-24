import "dart:async";

import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../core/browser_sign_in.dart";
import "../../../hooks/use_async_action.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/google_calendar_status.dart";
import "../../../providers/google_calendar_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/connection_actions.dart";
import "../../../widgets/connection_card.dart";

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
      GoogleSyncError.homeMissing => t.errors.homeMissing,
      GoogleSyncError.failed => t.errors.failed,
      null => action.error == null ? null : t.errors.connect,
    };
    final lastSync = status.lastSyncAt;
    return ConnectionCard(
      icon: AppIcons.googleLogo,
      title: t.title,
      hint: t.hint,
      error: error,
      children: [
        if (!status.available)
          Text(signsInWithBrowser ? t.onPhoneOnly : t.unavailable, style: context.typo.secondary)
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
          ConnectionActions(
            syncLabel: t.syncNow,
            onSync: status.syncing ? null : () => unawaited(notifier.sync()),
            reconnect: status.error == GoogleSyncError.authorization
                ? (label: t.reconnect, onPressed: action.busy ? null : () => unawaited(action.run(notifier.connect)))
                : null,
            disconnectLabel: t.disconnect,
            onDisconnect: action.busy ? null : () => unawaited(action.run(notifier.disconnect)),
          ),
        ] else
          AppButton(
            label: t.connect,
            icon: AppIcons.googleLogo,
            onPressed: action.busy ? null : () => unawaited(action.run(notifier.connect)),
          ),
      ],
    );
  }
}
