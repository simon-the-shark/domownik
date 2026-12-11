import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../core/notifications.dart";
import "../features/deadlines/deadlines.dart";
import "../i18n/strings.g.dart";
import "../providers/apartment_notice_alerts_provider.dart";
import "../providers/attachments_provider.dart";
import "../providers/partner_notices_provider.dart";
import "../providers/reminders_provider.dart";
import "../providers/settings_provider.dart";
import "../providers/sync_status_provider.dart";
import "../theme/app_scroll_behavior.dart";
import "../theme/app_theme.dart";
import "../theme/theme_context.dart";

class App extends HookConsumerWidget {
  const App({required this.router, super.key});

  final GoRouter router;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(settingsProvider.select((settings) => settings.themeMode));
    // Reminders follow the local data; signed out they just fail quietly until a session opens.
    ref
      ..listen(remindersProvider, (_, _) {})
      ..listen(partnerNoticesProvider, (_, _) {})
      ..listen(apartmentNoticeAlertsProvider, (_, _) {})
      // Files saved offline go up once sync gets through again.
      ..listen(syncStatusProvider, (previous, next) {
        if (next == SyncStatus.synced && previous != SyncStatus.synced) {
          unawaited(ref.read(attachmentWriterProvider.notifier).uploadPending());
        }
      });
    // "Załatwione" / "Przypomnij jutro" pressed on a deadline reminder.
    useEffect(() {
      final notifications = ref.read(appNotificationsProvider);
      final subscription = notifications.actions.listen((action) {
        switch (action.action) {
          case AppNotifications.actionDone:
            unawaited(
              ref.read(deadlinesRepositoryProvider.notifier).markDoneById(UuidValue.fromString(action.deadlineId)),
            );
          case AppNotifications.actionSnooze:
            unawaited(notifications.snooze(action));
        }
      });
      return subscription.cancel;
    }, const []);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.t.common.appName,
      routerConfig: router,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: TranslationProvider.of(context).flutterLocale,
      supportedLocales: AppLocaleUtils.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      scrollBehavior: const AppScrollBehavior(),
      // No Scaffold anywhere: give every page (sign-in, onboarding, board included) the screen background and a base
      // text style, otherwise Flutter falls back to its debug style (black, yellow double underline).
      // Also do what Scaffold's resizeToAvoidBottomInset would: shrink the pages and sheets above the keyboard, so
      // their scroll views reach the bottom and a focused field scrolls into view instead of hiding under it.
      builder: (context, child) => ColoredBox(
        color: context.appColors.bg,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: MediaQuery.removeViewInsets(
            context: context,
            removeBottom: true,
            child: DefaultTextStyle(style: context.typo.body, child: child ?? const SizedBox.shrink()),
          ),
        ),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
