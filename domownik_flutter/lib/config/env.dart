import "package:envied/envied.dart";

part "env.g.dart";

@Envied(path: ".env", useConstantCase: true)
abstract class Env {
  @EnviedField()
  static const String serverUrl = _Env.serverUrl;

  @EnviedField(obfuscate: true, defaultValue: "")
  static final String sentryDsn = _Env.sentryDsn;

  @EnviedField(defaultValue: "development")
  static const String sentryEnvironment = _Env.sentryEnvironment;

  /// Web application OAuth client id, used on web and Android. Empty hides the Google button.
  @EnviedField(defaultValue: "")
  static const String googleClientId = _Env.googleClientId;

  /// iOS OAuth client id. Falls back to [googleClientId] when empty.
  @EnviedField(defaultValue: "")
  static const String googleIosClientId = _Env.googleIosClientId;

  /// Web application client id, required on Android so the server can check the token.
  @EnviedField(defaultValue: "")
  static const String googleServerClientId = _Env.googleServerClientId;

  /// Web only: the redirect URI registered for the web client, e.g. http://localhost:8080/googlesignin
  @EnviedField(defaultValue: "")
  static const String googleRedirectUri = _Env.googleRedirectUri;
}
