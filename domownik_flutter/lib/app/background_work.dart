import "dart:async";

import "package:flutter/foundation.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../core/app_update.dart";
import "../core/notifications.dart";
import "../core/old_ai_model.dart";
import "../features/apartment/apartment.dart";
import "../providers/apartment_notice_alerts_provider.dart";
import "../providers/attachments_provider.dart";
import "../providers/auth_provider.dart";
import "../providers/google_calendar_provider.dart";
import "../providers/partner_notices_provider.dart";
import "../providers/reminders_provider.dart";
import "../providers/sync_status_provider.dart";
import "reminder_answers.dart";

/// Starts everything that runs next to the screens for as long as the app lives. Nothing here holds up the start, and
/// what needs a signed-in person waits quietly for one.
/// [openDeadlines] shows the deadlines, for a tapped reminder.
void startBackgroundWork(ProviderContainer container, {required VoidCallback openDeadlines}) {
  container
    // Notifications follow the local data.
    ..listen(remindersProvider, (_, _) {})
    ..listen(partnerNoticesProvider, (_, _) {})
    ..listen(apartmentNoticeAlertsProvider, (_, _) {})
    // Signs in to ToMojDom again when its session ended, on the phone that keeps the password.
    ..listen(tomojdomConnectionProvider, (_, _) {})
    // Files saved offline go up once sync gets through again, and deleted ones go away.
    ..listen(syncStatusProvider, (previous, next) {
      if (next == SyncStatus.synced && previous != SyncStatus.synced) {
        final files = container.read(attachmentWriterProvider.notifier);
        unawaited(files.uploadPending());
        unawaited(files.dropDeletedFiles());
      }
    });
  container
      .read(appNotificationsProvider)
      .actions
      .listen((action) => unawaited(answerReminder(container, action, openDeadlines: openDeadlines)));
  // Google Calendar, when this phone connected it.
  if (container.read(authProvider) != null) unawaited(container.read(googleCalendarProvider.notifier).sync());
  unawaited(AppUpdate.start());
  unawaited(removeOldAiModel());
}
