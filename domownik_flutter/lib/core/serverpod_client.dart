import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart";
import "package:serverpod_flutter/serverpod_flutter.dart";

import "../config/env.dart";

part "serverpod_client.g.dart";

Client createServerpodClient() => Client(Env.serverUrl)
  ..connectivityMonitor = FlutterConnectivityMonitor()
  ..authSessionManager = FlutterAuthSessionManager();

/// The configured Serverpod client. Overridden with the real instance in `app/bootstrap.dart`.
@Riverpod(keepAlive: true)
Client serverpodClient(Ref ref) => throw UnimplementedError("serverpodClientProvider must be overridden");
