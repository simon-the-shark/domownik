abstract class AccountConfig {
  /// Shared preferences that stay on the device when an account is deleted, by the start of their keys: the server's
  /// address, the theme and the language. Everything else is about the person.
  static const keptPreferences = ["server.", "settings."];
}
