import "dart:async";

import "package:sentry_flutter/sentry_flutter.dart";

import "../config/env.dart";
import "logger.dart";

/// Starts Sentry (when a DSN is configured) and runs [appRunner] inside its error zone.
Future<void> initSentry(FutureOr<void> Function() appRunner) async {
  if (Env.sentryDsn.isEmpty) {
    await appRunner();
    return;
  }
  await SentryFlutter.init((options) {
    options
      ..dsn = Env.sentryDsn
      ..environment = Env.sentryEnvironment
      ..sendDefaultPii = false;
  }, appRunner: appRunner);
}

/// Logs an unexpected error and sends it to Sentry.
void reportError(Object error, StackTrace stackTrace, {required String message}) {
  appLogger.handle(error, stackTrace, message);
  unawaited(Sentry.captureException(error, stackTrace: stackTrace));
}
