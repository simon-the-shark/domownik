import "dart:convert";

import "package:flutter/foundation.dart";
import "package:flutter_secure_storage/flutter_secure_storage.dart";

import "../config/apartment_config.dart";
import "logger.dart";
import "sentry.dart";

/// What signs the household in to ToMojDom, and the id of the user who typed it in.
typedef TomojdomLogin = ({String owner, int userNumber, String password});

/// Keeps the ToMojDom login in the keychain / Android keystore of the device it was typed on, never in
/// SharedPreferences, the synced database, on our server or in the logs. A browser has no such place, so there it is not
/// kept. Without a working keychain the app only asks for the password again, so nothing here fails the caller.
class TomojdomLoginStore {
  const TomojdomLoginStore([
    this._storage = const FlutterSecureStorage(
      // See `_sessionStorage` in serverpod_client.dart: the macOS build may use only the login keychain.
      mOptions: MacOsOptions(usesDataProtectionKeychain: false),
    ),
  ]);

  final FlutterSecureStorage _storage;

  Future<TomojdomLogin?> read() async {
    if (kIsWeb) return null;
    try {
      final raw = await _storage.read(key: ApartmentConfig.loginKey);
      if (raw == null) return null;
      return switch (jsonDecode(raw)) {
        {"owner": final String owner, "userNumber": final int userNumber, "password": final String password} => (
          owner: owner,
          userNumber: userNumber,
          password: password,
        ),
        _ => null,
      };
    } on Exception catch (error) {
      // Only the type: the message could quote what was read.
      appLogger.warning("Could not read the ToMojDom login (${error.runtimeType})");
      return null;
    }
  }

  Future<void> write(TomojdomLogin login) async {
    if (kIsWeb) return;
    try {
      await _storage.write(
        key: ApartmentConfig.loginKey,
        value: jsonEncode({"owner": login.owner, "userNumber": login.userNumber, "password": login.password}),
      );
    } on Exception catch (error) {
      appLogger.warning("Could not keep the ToMojDom login (${error.runtimeType})");
    }
  }

  Future<void> clear() async {
    if (kIsWeb) return;
    try {
      await _storage.delete(key: ApartmentConfig.loginKey);
    } on Exception catch (error, stackTrace) {
      reportError(error, stackTrace, message: "Could not forget the ToMojDom login");
    }
  }
}
