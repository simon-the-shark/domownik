import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/foundation.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart";
import "package:talker_riverpod_logger/talker_riverpod_logger.dart";

import "../config/env.dart";
import "../core/logger.dart";
import "../core/sentry.dart";
import "../core/serverpod_client.dart";
import "../i18n/strings.g.dart";
import "../providers/auth_provider.dart";
import "../providers/google_calendar_provider.dart";
import "../providers/settings_provider.dart";
import "../providers/sync_session_provider.dart";
import "../routes/router.dart";
import "app.dart";
import "incoming.dart";

/// App-wide container; route guards read auth state from it.
late final ProviderContainer appContainer;

/// Init order: env → Sentry → serverpod client → sync session → router.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocaleSettings.useDeviceLocale();
  final settings = await loadStoredSettings();

  await initSentry(() async {
    final client = createServerpodClient();
    await _google(client);
    // Restores the stored session from disk only; validating it needs the network, so it runs in the background.
    await client.auth.restore();
    unawaited(
      client.auth.validateAuthentication().catchError((Object error, StackTrace stackTrace) {
        appLogger.warning("Could not validate the session", error, stackTrace);
        return false;
      }),
    );

    appContainer = ProviderContainer(
      overrides: [
        serverpodClientProvider.overrideWithValue(client),
        storedSettingsProvider.overrideWithValue(settings),
      ],
      observers: [if (!kReleaseMode) TalkerRiverpodObserver(talker: appLogger)],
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

    final router = createRouter(appContainer);
    unawaited(Incoming(appContainer, router).start());

    runApp(
      UncontrolledProviderScope(
        container: appContainer,
        child: TranslationProvider(child: App(router: router)),
      ),
    );
  });
}

/// Google stays off until the client ids are filled in `.env`. A bad id must not block e-mail sign-in.
Future<void> _google(Client client) async {
  const clientId = Env.googleClientId;
  if (clientId.isEmpty) return;
  try {
    if (kIsWeb) {
      const redirect = Env.googleRedirectUri;
      if (redirect.isEmpty) return;
      await client.auth.initializeGoogleSignIn(clientId: clientId, redirectUri: redirect);
      return;
    }
    const serverId = Env.googleServerClientId;
    const iosId = Env.googleIosClientId;
    final platformClientId = defaultTargetPlatform == TargetPlatform.iOS && iosId.isNotEmpty ? iosId : clientId;
    await client.auth.initializeGoogleSignIn(
      clientId: platformClientId,
      serverClientId: serverId.isEmpty ? null : serverId,
    );
  } on Object catch (error, stackTrace) {
    appLogger.warning("Google sign-in is not configured", error, stackTrace);
  }
}
