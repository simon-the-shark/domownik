import "dart:async";

import "package:flutter/foundation.dart";
import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:quick_actions/quick_actions.dart";
import "package:receive_sharing_intent/receive_sharing_intent.dart";

import "../config/shortcuts_config.dart";
import "../core/home_widgets.dart";
import "../core/logger.dart";
import "../i18n/strings.g.dart";
import "../providers/auth_provider.dart";
import "../providers/home_widget_provider.dart";
import "../providers/household_provider.dart";
import "../providers/quick_commands_provider.dart";
import "../providers/shared_inbox_provider.dart";
import "../routes/app_routes.dart";
import "../routes/calendar/calendar_route.dart";
import "../routes/camera/camera_route.dart";
import "../routes/deadlines/deadlines_route.dart";
import "../routes/expenses/expense_new_route.dart";
import "../routes/expenses/settlement_route.dart";
import "../routes/inbox/inbox_route.dart";
import "../routes/medicine/medicine_route.dart";
import "../routes/recipes/recipe_new_route.dart";
import "../routes/shopping/shopping_route.dart";
import "../utils/home_widget_snapshot.dart";
import "../utils/shared_content.dart";
import "../widgets/undo_snackbar.dart";
import "early_deep_link.dart";

/// Ways into the app from outside it, wired once at startup: icon shortcuts, sharing from other apps, the home-screen
/// widgets' data and the commands widgets and voice assistants leave while the app is closed. Phones, and on a Mac the
/// widgets only; lives as long as the app.
class Incoming {
  Incoming(this._container, this._router);

  final ProviderContainer _container;
  final GoRouter _router;
  Timer? _publish;

  static bool get _mobile =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> start() async {
    if (!HomeWidgets.supported) return;
    await HomeWidgets.init();
    if (_mobile) await _quickActions();
    LocaleSettings.getLocaleStream().listen((_) => unawaited(_relabel()));
    if (_mobile) await _sharing();
    await HomeWidgets.listen(onLink: (link) => _router.go(locationOf(link)), onQueued: () => unawaited(_drain()));
    _widgets();
    unawaited(_drain());
    // What was left before signing in waits until there is a household to put it into.
    _container.listen(householdStateProvider.select((state) => state.settled?.joined ?? false), (_, joined) {
      if (joined) unawaited(_drain());
    });
    AppLifecycleListener(
      onResume: () {
        unawaited(_drain());
        // Read again: a new month may have started in the background.
        _container.invalidate(homeWidgetInputsProvider);
        _schedulePublish();
      },
    );
  }

  // Icon shortcuts: hold the app icon for "Zrób zdjęcie", "Lista zakupów", "Nowy wydatek".
  Future<void> _quickActions() async {
    const actions = QuickActions();
    await actions.initialize(
      (type) => switch (type) {
        ShortcutsConfig.actionCamera => _router.go(const CameraRoute().location),
        ShortcutsConfig.actionShopping => _router.go(const ShoppingRoute().location),
        ShortcutsConfig.actionExpense => _router.go(const ExpenseNewRoute().location),
        _ => appLogger.warning("Unknown icon shortcut"),
      },
    );
    await _setActions();
  }

  Future<void> _setActions() async {
    final a = t.shortcuts.actions;
    try {
      await const QuickActions().setShortcutItems([
        ShortcutItem(type: ShortcutsConfig.actionCamera, localizedTitle: a.camera, icon: "shortcut_camera"),
        ShortcutItem(type: ShortcutsConfig.actionShopping, localizedTitle: a.shopping, icon: "shortcut_shopping"),
        ShortcutItem(type: ShortcutsConfig.actionExpense, localizedTitle: a.expense, icon: "shortcut_expense"),
      ]);
    } on Exception catch (error, stackTrace) {
      appLogger.warning("Icon shortcuts are not available", error, stackTrace);
    }
  }

  Future<void> _relabel() async {
    if (_mobile) await _setActions();
    _schedulePublish();
  }

  // Sharing from other apps: a link becomes a recipe, files and text wait in "Do przejrzenia".
  Future<void> _sharing() async {
    final sharing = ReceiveSharingIntent.instance;
    try {
      sharing.getMediaStream().listen((files) => unawaited(_received(files)));
      final initial = await sharing.getInitialMedia();
      await _received(initial);
      await sharing.reset();
    } on Exception catch (error, stackTrace) {
      appLogger.warning("Sharing into the app is not available", error, stackTrace);
    }
  }

  Future<void> _received(List<SharedMediaFile> media) async {
    if (media.isEmpty) return;
    final text = [
      for (final item in media)
        if (item.type == SharedMediaType.text || item.type == SharedMediaType.url) item.path,
      for (final item in media)
        if (item.message case final message? when message.isNotEmpty) message,
    ].join("\n");
    final files = [
      for (final item in media)
        if (item.type != SharedMediaType.text && item.type != SharedMediaType.url)
          (path: item.path, mimeType: item.mimeType),
    ];
    switch (classifyShared(files: files, text: text)) {
      case SharedLink(:final url):
        unawaited(_router.push(RecipeNewRoute(url: url.toString()).location));
      case final SharedDocuments documents:
        try {
          final (:kept, :tooLarge) = await _container.read(sharedInboxProvider.notifier).receive(documents);
          _toast(switch ((kept, tooLarge)) {
            (_, true) => t.common.attachments.tooBig,
            (true, false) => t.shortcuts.share.saved,
            (false, false) => t.shortcuts.share.failed,
          });
          if (kept) _router.go(const InboxRoute().location);
        } on Exception catch (error, stackTrace) {
          appLogger.warning("Could not keep what was shared", error, stackTrace);
          _toast(t.shortcuts.share.failed);
        }
      case null:
        break;
    }
  }

  void _toast(String message) {
    final context = rootNavigatorKey.currentContext;
    if (context != null && context.mounted) showUndoSnackbar(context, message: message);
  }

  // Home-screen widgets: redrawn a moment after the data they show changes, emptied when the person signs out.
  void _widgets() {
    _container
      ..listen(homeWidgetInputsProvider, (_, _) => _schedulePublish())
      ..listen(authProvider.select((auth) => auth == null), (_, _) => _schedulePublish());
    _schedulePublish();
  }

  void _schedulePublish() {
    _publish?.cancel();
    _publish = Timer(ShortcutsConfig.publishDelay, () {
      if (_container.read(authProvider) == null) {
        unawaited(HomeWidgets.publish(null));
        return;
      }
      final inputs = _container.read(homeWidgetInputsProvider);
      if (inputs != null) unawaited(HomeWidgets.publish(homeWidgetSnapshot(inputs, _links)));
    });
  }

  static String _link(String location) => "${ShortcutsConfig.deepLinkBase}$location";

  HomeWidgetLinks get _links => (
    shopping: _link(const ShoppingRoute().location),
    addToShopping: _link(const ShoppingRoute(focus: true).location),
    calendar: _link(const CalendarRoute().location),
    medicine: _link(const MedicineRoute().location),
    settlement: _link(const SettlementRoute().location),
    deadlines: _link(const DeadlinesRoute().location),
    newExpense: _link(const ExpenseNewRoute().location),
  );

  // Widgets, Siri and Google Assistant leave commands in shared storage; they are applied here.
  Future<void> _drain() async {
    final applied = await _container.read(quickCommandsProvider.notifier).drain();
    if (applied > 0) appLogger.info("Applied $applied commands from widgets and assistants");
  }
}
