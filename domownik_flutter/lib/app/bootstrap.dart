import "dart:async";

import "package:flutter/foundation.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart";
import "package:talker_riverpod_logger/talker_riverpod_logger.dart";

import "../core/logger.dart";
import "../core/sentry.dart";
import "../core/serverpod_client.dart";
import "../i18n/strings.g.dart";
import "../providers/auth_provider.dart";
import "../providers/settings_provider.dart";
import "../providers/sync_session_provider.dart";
import "../routes/deadlines/deadlines_route.dart";
import "../routes/router.dart";
import "app.dart";
import "background_work.dart";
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
    try {
      await client.auth.restore();
    } on Object catch (error, stackTrace) {
      // No keyring, a denied keychain: the person signs in again instead of looking at an empty screen.
      reportError(error, stackTrace, message: "Could not read the stored session");
    }
    unawaited(
      client.auth.validateAuthentication().catchError((Object error, StackTrace stackTrace) {
        appLogger.warning("Could not validate the session", error, stackTrace);
        return false;
      }),
    );

    if (appContainer.read(authProvider) != null) {
      try {
        await appContainer.read(syncSessionProvider.future);
      } on Object catch (error, stackTrace) {
        // Also an Error (a missing library, a web worker that doesn't match): the screens say what they can't load.
        reportError(error, stackTrace, message: "Could not open the local database");
      }
    }

    final initialLink = earlyLink.take();
    if (initialLink != null) appLogger.info("Opened from a link");
    final router = createRouter(appContainer, initialLocation: initialLink);
    unawaited(Incoming(appContainer, router).start());
    startBackgroundWork(appContainer, openDeadlines: () => router.go(const DeadlinesRoute().location));

    runApp(
      UncontrolledProviderScope(
        container: appContainer,
        child: TranslationProvider(child: App(router: router)),
      ),
    );
  });
}
