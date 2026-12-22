import "dart:async";

import "package:flutter/foundation.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart";
import "package:talker_riverpod_logger/talker_riverpod_logger.dart";

import "../core/app_update.dart";
import "../core/logger.dart";
import "../core/old_ai_model.dart";
import "../core/sentry.dart";
import "../core/serverpod_client.dart";
import "../i18n/strings.g.dart";
import "../providers/auth_provider.dart";
import "../providers/google_calendar_provider.dart";
import "../providers/settings_provider.dart";
import "../providers/sync_session_provider.dart";
import "../routes/router.dart";
import "app.dart";
import "boot_splash.dart";
import "early_deep_link.dart";
import "incoming.dart";

/// App-wide container; route guards read auth state from it.
late final ProviderContainer appContainer;

/// Init order: env → Sentry → stored server address → serverpod client → sync session → router.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Before any await: a cold-start link on iOS arrives while the rest of this runs, and only after a first frame.
  final earlyLink = EarlyDeepLink();
  runApp(const BootSplash());
  await LocaleSettings.useDeviceLocale();
  final settings = await loadStoredSettings();

  await initSentry(() async {
    final serverUrl = await loadStoredServerUrl();
    appContainer = ProviderContainer(
      overrides: [
        storedServerUrlProvider.overrideWithValue(serverUrl),
        storedSettingsProvider.overrideWithValue(settings),
      ],
      observers: [if (!kReleaseMode) TalkerRiverpodObserver(talker: appLogger)],
    );

    final client = appContainer.read(serverpodClientProvider);
    try {
      await initializeGoogleSignIn(client);
    } on Object catch (error, stackTrace) {
      // A bad id in `.env` must not stop the app from starting; the sign-in screen reports it on use.
      appLogger.warning("Google sign-in is not configured", error, stackTrace);
    }
    // Restores the stored session from disk only; validating it needs the network, so it runs in the background.
    await client.auth.restore();
    unawaited(
      client.auth.validateAuthentication().catchError((Object error, StackTrace stackTrace) {
        appLogger.warning("Could not validate the session", error, stackTrace);
        return false;
      }),
    );

    if (appContainer.read(authProvider) != null) {
      try {
        await appContainer.read(syncSessionProvider.future);
        // Google Calendar syncs in the background when this phone connected it (never blocks the start).
        unawaited(appContainer.read(googleCalendarProvider.notifier).sync());
      } on Exception catch (error, stackTrace) {
        reportError(error, stackTrace, message: "Could not open the local database");
      }
    }

    final initialLink = earlyLink.take();
    if (initialLink != null) appLogger.info("Opened from a link");
    final router = createRouter(appContainer, initialLocation: initialLink);
    unawaited(Incoming(appContainer, router).start());
    unawaited(AppUpdate.start());
    unawaited(removeOldAiModel());

    runApp(
      UncontrolledProviderScope(
        container: appContainer,
        child: TranslationProvider(child: App(router: router)),
      ),
    );
  });
}
