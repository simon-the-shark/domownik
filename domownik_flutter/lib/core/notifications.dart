import "dart:async";
import "dart:convert";

import "package:clock/clock.dart";

import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:flutter_local_notifications/flutter_local_notifications.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:timezone/timezone.dart" as tz;

import "../config/reminder_config.dart";
import "../i18n/strings.g.dart";
import "../models/notification_action.dart";
import "../models/reminder.dart";
import "logger.dart";
import "sentry.dart";

part "notifications.g.dart";

/// Reminders on this phone (deadlines, medicine, settling the month) and notices from the other person. Never fails
/// the caller: without support (web, tests) or permission it only logs.
///
/// Deadline reminders carry "Załatwione" and "Przypomnij jutro"; both open the app, which reads them from [actions].
class AppNotifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  final _actions = StreamController<NotificationAction>.broadcast();
  Future<bool>? _initialized;
  AppLocale? _labelled;
  var _launchReplayed = false;
  var _permissionAsked = false;
  var _nextInstantId = _instantBase;
  Future<void> _replacing = Future.value();
  var _replacement = 0;

  /// Deadline reminders tapped and buttons pressed on them (also the one that started the app).
  Stream<NotificationAction> get actions {
    unawaited(_guard(_init));
    return _actions.stream;
  }

  /// "Załatwione": the app marks the deadline done.
  static const actionDone = "done";

  /// "Przypomnij jutro": shown again tomorrow at the reminder hour.
  static const actionSnooze = "snooze";

  /// The reminder itself was tapped: the app shows the deadlines.
  static const actionOpen = "open";

  /// Replaces every planned reminder with [reminders]. Snoozed ones stay while their deadline is among the
  /// [openDeadlines] (ids). Asks for permission the first time.
  ///
  /// One replacement at a time, and one that a newer call has made out of date is skipped: two at once would leave
  /// reminders of both.
  Future<void> replaceAll(List<Reminder> reminders, {required Set<String> openDeadlines}) {
    final number = ++_replacement;
    return _inTurn(() async {
      if (number == _replacement) await _replaceAll(reminders, openDeadlines);
    });
  }

  /// Takes back everything planned, the snoozed reminders too: nobody is signed in on this phone.
  Future<void> cancelAll() {
    _replacement++;
    return _inTurn(
      () => _guard(() async {
        if (await _init()) await _plugin.cancelAll();
      }),
    );
  }

  /// Runs [body] after the calls before it, whether they worked or not.
  Future<void> _inTurn(Future<void> Function() body) =>
      _replacing = _replacing.then((_) {}, onError: (_) {}).then((_) => body());

  Future<void> _replaceAll(List<Reminder> reminders, Set<String> openDeadlines) => _guard(() async {
    if (!await _init()) return;
    if (reminders.isNotEmpty) await _askPermission();
    for (final pending in await _plugin.pendingNotificationRequests()) {
      final snoozed = pending.id >= _snoozeBase && pending.id < _instantBase;
      if (pending.id < _snoozeBase || (snoozed && !openDeadlines.contains(_deadlineOf(pending.payload)?.deadlineId))) {
        await _plugin.cancel(id: pending.id);
      }
    }
    for (final (index, reminder) in reminders.indexed) {
      await _schedule(index, reminder);
    }
  });

  /// Shows the reminder of [action] again tomorrow.
  Future<void> snooze(NotificationAction action) => _guard(() async {
    if (!await _init()) return;
    final now = clock.now();
    final at = DateTime(now.year, now.month, now.day + 1, ReminderConfig.hour);
    await _schedule(_snoozeBase + action.deadlineId.hashCode.abs() % _snoozeSlots, (
      at: at,
      title: action.title,
      body: action.body,
      deadlineId: action.deadlineId,
    ));
  });

  /// A notice right now (a task from the other person).
  Future<void> showNow(String title, String body) => _guard(() async {
    if (!await _init()) return;
    await _askPermission();
    await _plugin.show(
      id: _nextInstantId++,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _tasksChannel,
          t.reminders.tasksChannel,
          channelDescription: t.reminders.tasksChannelDescription,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  });

  /// The cooking timer: a notice at [at], for when the phone is locked or another app is open. One at a time, apart
  /// from the reminders; [cancelTimer] takes it back.
  Future<void> planTimer({required DateTime at, required String title, required String body}) => _inTurn(
    () => _guard(() async {
      if (!await _init()) return;
      await _askPermission();
      await _plugin.zonedSchedule(
        id: _timerId,
        scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
        notificationDetails: _timerDetails(),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: title,
        body: body,
      );
    }),
  );

  /// Shows the notice of [planTimer] now, unless the phone already did: Android may be minutes late with a planned one.
  Future<void> ringTimer({required String title, required String body}) => _inTurn(
    () => _guard(() async {
      if (!await _init()) return;
      final planned = await _plugin.pendingNotificationRequests();
      if (!planned.any((request) => request.id == _timerId)) return;
      await _plugin.cancel(id: _timerId);
      await _plugin.show(id: _timerId, title: title, body: body, notificationDetails: _timerDetails());
    }),
  );

  /// Takes back the notice of [planTimer], shown or not.
  Future<void> cancelTimer() => _inTurn(
    () => _guard(() async {
      if (await _init()) await _plugin.cancel(id: _timerId);
    }),
  );

  NotificationDetails _timerDetails() => NotificationDetails(
    android: AndroidNotificationDetails(
      _timerChannel,
      t.reminders.timerChannel,
      channelDescription: t.reminders.timerChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.alarm,
    ),
    iOS: const DarwinNotificationDetails(),
  );

  Future<void> _schedule(int id, Reminder reminder) {
    final deadlineId = reminder.deadlineId;
    final darwin = DarwinNotificationDetails(categoryIdentifier: deadlineId == null ? null : _deadlineCategory);
    return _plugin.zonedSchedule(
      id: id,
      scheduledDate: tz.TZDateTime.from(reminder.at.toUtc(), tz.UTC),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel,
          t.reminders.channel,
          channelDescription: t.reminders.channelDescription,
          actions: deadlineId == null
              ? null
              : [
                  AndroidNotificationAction(actionDone, t.reminders.actions.done, showsUserInterface: true),
                  AndroidNotificationAction(actionSnooze, t.reminders.actions.snooze, showsUserInterface: true),
                ],
        ),
        iOS: darwin,
        // Without its own details a Mac shows the reminder without the buttons.
        macOS: darwin,
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: reminder.title,
      body: reminder.body,
      payload: deadlineId == null
          ? null
          : jsonEncode({"deadlineId": deadlineId, "title": reminder.title, "body": reminder.body}),
    );
  }

  /// Initialises the plugin (without asking for permission) and replays the action that opened the app. Done once, and
  /// again after a failure or a change of language: iOS keeps the buttons' labels from here.
  Future<bool> _init() async {
    // Windows lets only an installed (MSIX) app take a planned reminder back, so there they would pile up. Linux can't
    // plan any.
    const without = {TargetPlatform.windows, TargetPlatform.linux};
    if (kIsWeb || without.contains(defaultTargetPlatform)) return false;
    final locale = LocaleSettings.currentLocale;
    if (_labelled != locale) _initialized = null;
    _labelled = locale;
    final initialized = _initialized ??= _initialize();
    try {
      return await initialized;
    } on Object {
      if (identical(_initialized, initialized)) _initialized = null;
      rethrow;
    }
  }

  Future<bool> _initialize() async {
    try {
      final actions = [
        DarwinNotificationAction.plain(
          actionDone,
          t.reminders.actions.done,
          options: {DarwinNotificationActionOption.foreground},
        ),
        DarwinNotificationAction.plain(
          actionSnooze,
          t.reminders.actions.snooze,
          options: {DarwinNotificationActionOption.foreground},
        ),
      ];
      final darwin = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
        notificationCategories: [DarwinNotificationCategory(_deadlineCategory, actions: actions)],
      );
      await _plugin.initialize(
        settings: InitializationSettings(
          android: const AndroidInitializationSettings("@mipmap/ic_launcher"),
          iOS: darwin,
          macOS: darwin,
        ),
        onDidReceiveNotificationResponse: _onResponse,
      );
      if (_launchReplayed) return true;
      final launch = await _plugin.getNotificationAppLaunchDetails();
      _launchReplayed = true;
      final response = launch?.notificationResponse;
      if ((launch?.didNotificationLaunchApp ?? false) && response != null) _onResponse(response);
      return true;
    } on MissingPluginException catch (e, stackTrace) {
      appLogger.warning("Notifications are not available here", e, stackTrace);
      return false;
    }
  }

  Future<void> _askPermission() async {
    if (_permissionAsked) return;
    _permissionAsked = true;
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
    await _plugin.resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>()?.requestPermissions(
      alert: true,
      sound: true,
    );
  }

  void _onResponse(NotificationResponse response) {
    if (_deadlineOf(response.payload) case (:final deadlineId, :final title, :final body)) {
      _actions.add((action: response.actionId ?? actionOpen, deadlineId: deadlineId, title: title, body: body));
    }
  }

  /// The deadline reminder a notification carries, null for the others.
  ({String deadlineId, String title, String body})? _deadlineOf(String? payload) {
    if (payload == null) return null;
    try {
      if (jsonDecode(payload) case {
        "deadlineId": final String deadlineId,
        "title": final String title,
        "body": final String body,
      }) {
        return (deadlineId: deadlineId, title: title, body: body);
      }
    } on FormatException catch (e, stackTrace) {
      appLogger.warning("Unreadable notification payload", e, stackTrace);
    }
    return null;
  }

  Future<void> _guard(Future<void> Function() body) async {
    try {
      await body();
    } on MissingPluginException catch (e, stackTrace) {
      appLogger.warning("Notifications are not available here", e, stackTrace);
    } on PlatformException catch (e, stackTrace) {
      reportError(e, stackTrace, message: "Scheduling reminders failed");
    }
  }
}

const _channel = "reminders";
const _tasksChannel = "tasks";
const _timerChannel = "timer";
const _deadlineCategory = "deadline";

/// Ids: planned reminders from 0, snoozed ones from [_snoozeBase], instant notices from [_instantBase], the cooking
/// timer [_timerId].
const _snoozeBase = 100000;
const _snoozeSlots = 100000;
const _instantBase = 200000;
const _timerId = 1000000;

@Riverpod(keepAlive: true)
AppNotifications appNotifications(Ref ref) => AppNotifications();
