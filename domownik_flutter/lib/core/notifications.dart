import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:flutter_local_notifications/flutter_local_notifications.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:timezone/timezone.dart" as tz;

import "../i18n/strings.g.dart";
import "../models/reminder.dart";
import "logger.dart";
import "sentry.dart";

part "notifications.g.dart";

/// Reminders on this phone (deadlines, medicine, settling the month). Never fails the caller: without support
/// (web, tests) or permission it only logs.
class AppNotifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool? _ready;

  /// Replaces every scheduled reminder with [reminders]. Asks for permission the first time there is one.
  Future<void> replaceAll(List<Reminder> reminders) async {
    if (kIsWeb) return;
    try {
      if (!await _init(ask: reminders.isNotEmpty)) return;
      await _plugin.cancelAll();
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channel,
          t.reminders.channel,
          channelDescription: t.reminders.channelDescription,
        ),
        iOS: const DarwinNotificationDetails(),
      );
      for (final (index, reminder) in reminders.indexed) {
        await _plugin.zonedSchedule(
          id: index,
          scheduledDate: tz.TZDateTime.from(reminder.at.toUtc(), tz.UTC),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: reminder.title,
          body: reminder.body,
        );
      }
    } on MissingPluginException catch (e, stackTrace) {
      appLogger.warning("Notifications are not available here", e, stackTrace);
    } on PlatformException catch (e, stackTrace) {
      reportError(e, stackTrace, message: "Scheduling reminders failed");
    }
  }

  /// Initialises the plugin once; asks for permission only when [ask] (the first reminder to schedule).
  Future<bool> _init({required bool ask}) async {
    if (_ready != null) return _ready!;
    if (!ask) return false;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings("@mipmap/ic_launcher"),
        iOS: DarwinInitializationSettings(),
        macOS: DarwinInitializationSettings(),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    return _ready = true;
  }
}

const _channel = "reminders";

@Riverpod(keepAlive: true)
AppNotifications appNotifications(Ref ref) => AppNotifications();
