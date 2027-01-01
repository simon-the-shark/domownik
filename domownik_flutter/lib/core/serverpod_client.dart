import "package:domownik_client/domownik_client.dart";
import "package:flutter/foundation.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart";
import "package:serverpod_flutter/serverpod_flutter.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../config/env.dart";
import "../config/server_config.dart";
import "browser_sign_in.dart";

part "serverpod_client.g.dart";

const _serverUrlKey = "server.url";

/// The server address saved on this phone at the last sign-in, read once in `app/bootstrap.dart`. `SERVER_URL`
/// from `.env` until the person types one on the sign-in screen.
Future<String> loadStoredServerUrl() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(_serverUrlKey) ?? Env.serverUrl;
}

/// The address [loadStoredServerUrl] read; overridden in bootstrap.
@Riverpod(keepAlive: true)
String storedServerUrl(Ref ref) => Env.serverUrl;

/// The address of the Domownik server this phone talks to. Changed only on the sign-in screen (while signed out).
@Riverpod(keepAlive: true)
class ServerUrl extends _$ServerUrl {
  @override
  String build() => ref.read(storedServerUrlProvider);

  Future<void> set(String url) async {
    if (url == state) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_serverUrlKey, url);
    state = url;
  }
}

/// The configured Serverpod client for [ServerUrl]; a new address replaces (and closes) the client.
@Riverpod(keepAlive: true)
Client serverpodClient(Ref ref) {
  final client = Client(ref.watch(serverUrlProvider))
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager(storage: _sessionStorage());
  ref.onDispose(client.close);
  return client;
}

/// The same server and account as [serverpodClientProvider], for calls that take longer than an ordinary one may: with a
/// file, or while the server asks an outside service.
@Riverpod(keepAlive: true)
Client patientClient(Ref ref) {
  final client = Client(ref.watch(serverUrlProvider), connectionTimeout: ServerConfig.patientTimeout)
    ..authKeyProvider = ref.watch(serverpodClientProvider).authKeyProvider;
  ref.onDispose(client.close);
  return client;
}

/// Where the session is kept: the keychain or its equivalent. The macOS build has no developer certificate, and without
/// one the system refuses the newer keychain Serverpod uses by default, so there it goes to the login keychain.
ClientAuthSuccessStorage? _sessionStorage() {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.macOS) return null;
  return SecureClientAuthSuccessStorage(
    secureStorage: const FlutterSecureStorage(mOptions: MacOsOptions(usesDataProtectionKeychain: false)),
  );
}

/// Whether this build has Google client ids in `.env`. Google is the only way to sign in.
bool get googleSignInConfigured => Env.googleClientId.isNotEmpty && (!kIsWeb || Env.googleRedirectUri.isNotEmpty);

/// Sets up Google sign-in for [client]; safe to call again for the same or a new client. Throws when the ids
/// in `.env` are rejected. Computers have nothing to set up, see [signsInWithBrowser].
Future<void> initializeGoogleSignIn(Client client) async {
  if (!googleSignInConfigured || signsInWithBrowser) return;
  if (kIsWeb) {
    await client.auth.initializeGoogleSignIn(clientId: Env.googleClientId, redirectUri: Env.googleRedirectUri);
    return;
  }
  const serverId = Env.googleServerClientId;
  const iosId = Env.googleIosClientId;
  final clientId = defaultTargetPlatform == TargetPlatform.iOS && iosId.isNotEmpty ? iosId : Env.googleClientId;
  await client.auth.initializeGoogleSignIn(clientId: clientId, serverClientId: serverId.isEmpty ? null : serverId);
}
