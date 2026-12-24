import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../core/notifications.dart";
import "../features/deadlines/deadlines.dart";
import "../models/notification_action.dart";
import "../utils/dates.dart";
import "../utils/reminders.dart";

/// A deadline reminder was tapped, or "Załatwione" / "Przypomnij jutro" pressed on it.
Future<void> answerReminder(
  ProviderContainer container,
  NotificationAction action, {
  required VoidCallback openDeadlines,
}) async {
  final id = UuidValue.fromString(action.deadlineId);
  switch (action.action) {
    case AppNotifications.actionOpen:
      openDeadlines();
    case AppNotifications.actionDone:
      await container.read(deadlinesRepositoryProvider.notifier).markDoneById(id);
    case AppNotifications.actionSnooze:
      final deadline = await container.read(deadlinesRepositoryProvider.notifier).openById(id);
      if (deadline == null) return;
      final tomorrow = storeDay(addDays(dateOnly(clock.now()), 1));
      await container.read(appNotificationsProvider).snooze((
        action: action.action,
        deadlineId: action.deadlineId,
        title: deadline.title,
        body: deadlineReminderBody(deadline, daysLeft: deadline.dueOn.difference(tomorrow).inDays),
      ));
  }
}
