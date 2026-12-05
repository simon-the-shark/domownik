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
import "../providers/sync_session_provider.dart";
import "../routes/router.dart";
import "app.dart";

/// App-wide container; route guards read auth state from it.
late final ProviderContainer appContainer;

/// Init order: env → Sentry → serverpod client → sync session → router.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocaleSettings.useDeviceLocale();

  await initSentry(() async {
    final client = createServerpodClient();
    // Restores the stored session from disk only; validating it needs the network, so it runs in the background.
    await client.auth.restore();
    unawaited(
      client.auth.validateAuthentication().catchError((Object error, StackTrace stackTrace) {
        appLogger.warning("Could not validate the session", error, stackTrace);
        return false;
      }),
    );

    appContainer = ProviderContainer(
      overrides: [serverpodClientProvider.overrideWithValue(client)],
      observers: [if (!kReleaseMode) TalkerRiverpodObserver(talker: appLogger)],
    );

    if (appContainer.read(authProvider) != null) {
      try {
        await appContainer.read(syncSessionProvider.future);
      } on Exception catch (error, stackTrace) {
        reportError(error, stackTrace, message: "Could not open the local database");
      }
    }

    final router = createRouter(appContainer);

    runApp(
      UncontrolledProviderScope(
        container: appContainer,
        child: TranslationProvider(child: App(router: router)),
      ),
    );
  });
}
