/// Cookidoo, Vorwerk's recipe platform (unofficial API, see `domownik_server/lib/src/cookidoo/`).
abstract class CookidooConfig {
  /// The Cookidoo market of the household's account.
  static const locale = "pl-PL";

  /// Shared preferences key of the last synced state (`CookidooMemory`).
  static const memoryKey = "cookidoo.memory";

  /// Check-offs wait this long before going to Cookidoo, so ticking several items sends one request.
  static const pushDelay = Duration(seconds: 3);
}
