import "dart:convert";

import "package:flutter_secure_storage/flutter_secure_storage.dart";

import "../config/diabetyk24_config.dart";
import "diabetyk24_api.dart";
import "diabetyk24_sign_in_view.dart";

/// Keeps the Diabetyk24 session cookies in the keychain / Android keystore: they open the person's account, so
/// they never go to SharedPreferences, the synced database or the logs.
class Diabetyk24SessionStore {
  const Diabetyk24SessionStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  Future<Diabetyk24Session?> read() async {
    final raw = await _storage.read(key: Diabetyk24Config.cookiesKey);
    if (raw == null) return null;
    return switch (jsonDecode(raw)) {
      {"userAgent": final String userAgent, "cookies": final Map<String, Object?> cookies} => (
        userAgent: userAgent,
        cookies: {
          for (final MapEntry(:key, :value) in cookies.entries)
            if (value is String) key: value,
        },
      ),
      _ => null,
    };
  }

  Future<void> write(Diabetyk24Session session) => _storage.write(
    key: Diabetyk24Config.cookiesKey,
    value: jsonEncode({"userAgent": session.userAgent, "cookies": session.cookies}),
  );

  /// The id of the user the session belongs to; null for one stored before the app remembered it.
  Future<String?> readOwner() => _storage.read(key: Diabetyk24Config.ownerKey);

  Future<void> writeOwner(String userId) => _storage.write(key: Diabetyk24Config.ownerKey, value: userId);

  Future<void> clear() async {
    await _storage.delete(key: Diabetyk24Config.cookiesKey);
    await _storage.delete(key: Diabetyk24Config.ownerKey);
  }

  /// Signs the sign-in WebView out as well.
  Future<void> clearWebCookies() => clearDiabetyk24WebCookies();
}
