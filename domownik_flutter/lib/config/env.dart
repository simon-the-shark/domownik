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
}
