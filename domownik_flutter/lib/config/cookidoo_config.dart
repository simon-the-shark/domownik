/// Cookidoo, Vorwerk's recipe platform (unofficial API, see `domownik_server/lib/src/cookidoo/`).
abstract class CookidooConfig {
  /// The Cookidoo market of the household's account.
  static const locale = "pl-PL";

  /// Shared preferences key of the last synced state (`CookidooMemory`).
  static const memoryKey = "cookidoo.memory";

  /// Shared preferences key of the linked items deleted here that Cookidoo doesn't know about yet (`CookidooRemoved`).
  static const removedKey = "cookidoo.removed";

  /// UUID v5 namespace for rows made from Cookidoo items (the URL namespace of RFC 4122).
  static const idNamespace = "6ba7b811-9dad-11d1-80b4-00c04fd430c8";

  /// Coming back to the app asks Cookidoo for its list again, but not more often than this.
  static const resumeInterval = Duration(minutes: 5);

  /// Check-offs wait this long before going to Cookidoo, so ticking several items sends one request.
  static const pushDelay = Duration(seconds: 3);
}
