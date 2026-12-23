import "package:domownik/core/notifications.dart";
import "package:domownik/models/notification_action.dart";
import "package:domownik/models/reminder.dart";

/// Notifications that only record what would be scheduled or shown.
class FakeNotifications extends AppNotifications {
  final scheduled = <List<Reminder>>[];
  final shown = <({String title, String body})>[];
  final snoozed = <NotificationAction>[];
  var cancelled = 0;

  @override
  Stream<NotificationAction> get actions => const Stream.empty();

  @override
  Future<void> replaceAll(List<Reminder> reminders) async => scheduled.add(reminders);

  @override
  Future<void> cancelAll() async => cancelled++;

  @override
  Future<void> showNow(String title, String body) async => shown.add((title: title, body: body));

  @override
  Future<void> snooze(NotificationAction action) async => snoozed.add(action);
}
