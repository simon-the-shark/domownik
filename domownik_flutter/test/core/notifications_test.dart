import "dart:convert";

import "package:domownik/core/notifications.dart";
import "package:flutter/services.dart";
import "package:flutter_local_notifications/flutter_local_notifications.dart";
import "package:flutter_test/flutter_test.dart";

const _channel = MethodChannel("dexterous.com/flutter/local_notifications");

String _payload(String deadlineId) =>
    jsonEncode({"deadlineId": deadlineId, "title": "OC", "body": "Termin jutro, 5 stycznia"});

void main() {
  final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late List<int> cancelled;

  setUp(() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    cancelled = [];
    messenger.setMockMethodCallHandler(_channel, (call) async {
      switch (call.method) {
        case "initialize":
          return true;
        case "pendingNotificationRequests":
          return [
            {"id": 3, "title": "OC", "body": "", "payload": _payload("open")},
            {"id": 100007, "title": "OC", "body": "", "payload": _payload("open")},
            {"id": 100008, "title": "OC", "body": "", "payload": _payload("done")},
            {"id": 1000000, "title": "Makaron", "body": "", "payload": null},
          ];
        case "cancel":
          cancelled.add((call.arguments as Map<Object?, Object?>)["id"]! as int);
      }
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
  });

  test("a new plan takes back the old one and the snoozed reminders of deadlines dealt with", () async {
    await AppNotifications().replaceAll(const [], openDeadlines: {"open"});
    expect(cancelled, [3, 100008]);
  });

  test("a tapped deadline reminder opens the deadlines, other notices do nothing of their own", () async {
    final notifications = AppNotifications();
    final actions = <String>[];
    notifications.actions.listen((action) => actions.add("${action.action} ${action.deadlineId}"));
    await notifications.cancelAll();
    Future<void> tap(String? payload, {String? button}) => messenger.handlePlatformMessage(
      _channel.name,
      _channel.codec.encodeMethodCall(
        MethodCall("didReceiveNotificationResponse", {
          "notificationId": 3,
          "actionId": button,
          "input": null,
          "payload": payload,
          "notificationResponseType": button == null ? 0 : 1,
          "data": const <String, Object?>{},
        }),
      ),
      (_) {},
    );

    await tap(_payload("d1"));
    await tap(_payload("d1"), button: AppNotifications.actionDone);
    await tap(null);
    await pumpEventQueue();

    expect(actions, ["open d1", "done d1"]);
  });
}
