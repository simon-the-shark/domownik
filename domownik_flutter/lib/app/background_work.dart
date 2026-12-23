import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../core/app_update.dart";
import "../core/notifications.dart";
import "../core/old_ai_model.dart";
import "../features/deadlines/deadlines.dart";
import "../models/notification_action.dart";
import "../providers/apartment_notice_alerts_provider.dart";
import "../providers/attachments_provider.dart";
import "../providers/auth_provider.dart";
import "../providers/google_calendar_provider.dart";
import "../providers/partner_notices_provider.dart";
import "../providers/reminders_provider.dart";
import "../providers/sync_status_provider.dart";

/// Starts everything that runs next to the screens for as long as the app lives. Nothing here holds up the start, and
/// what needs a signed-in person waits quietly for one.
void startBackgroundWork(ProviderContainer container) {
  container
    // Notifications follow the local data.
    ..listen(remindersProvider, (_, _) {})
    ..listen(partnerNoticesProvider, (_, _) {})
    ..listen(apartmentNoticeAlertsProvider, (_, _) {})
    // Files saved offline go up once sync gets through again.
    ..listen(syncStatusProvider, (previous, next) {
      if (next == SyncStatus.synced && previous != SyncStatus.synced) {
        unawaited(container.read(attachmentWriterProvider.notifier).uploadPending());
      }
    });
  container.read(appNotificationsProvider).actions.listen((action) => _answerReminder(container, action));
  // Google Calendar, when this phone connected it.
  if (container.read(authProvider) != null) unawaited(container.read(googleCalendarProvider.notifier).sync());
  unawaited(AppUpdate.start());
  unawaited(removeOldAiModel());
}

/// "Załatwione" / "Przypomnij jutro" pressed on a deadline reminder.
void _answerReminder(ProviderContainer container, NotificationAction action) {
  switch (action.action) {
    case AppNotifications.actionDone:
      unawaited(
        container.read(deadlinesRepositoryProvider.notifier).markDoneById(UuidValue.fromString(action.deadlineId)),
      );
    case AppNotifications.actionSnooze:
      unawaited(container.read(appNotificationsProvider).snooze(action));
  }
}
