import "package:domownik/core/notifications.dart";
import "package:domownik/models/notification_action.dart";
import "package:domownik/models/reminder.dart";

/// Notifications that only record what would be scheduled or shown.
class FakeNotifications extends AppNotifications {
  final scheduled = <List<Reminder>>[];
  final shown = <({String title, String body})>[];
  final snoozed = <NotificationAction>[];
  var cancelled = 0;

  /// The deadlines whose snoozed reminders stayed at the last replacement.
  Set<String> openDeadlines = const {};

  /// The cooking timer's notice as planned now; null when there is none.
  ({DateTime at, String title, String body})? timer;
  final rung = <({String title, String body})>[];

  @override
  Stream<NotificationAction> get actions => const Stream.empty();

  @override
  Future<void> replaceAll(List<Reminder> reminders, {required Set<String> openDeadlines}) async {
    scheduled.add(reminders);
    this.openDeadlines = openDeadlines;
  }

  @override
  Future<void> cancelAll() async => cancelled++;

  @override
  Future<void> showNow(String title, String body) async => shown.add((title: title, body: body));

  @override
  Future<void> planTimer({required DateTime at, required String title, required String body}) async =>
      timer = (at: at, title: title, body: body);

  @override
  Future<void> ringTimer({required String title, required String body}) async => rung.add((title: title, body: body));

  @override
  Future<void> cancelTimer() async => timer = null;

  @override
  Future<void> snooze(NotificationAction action) async => snoozed.add(action);
}
