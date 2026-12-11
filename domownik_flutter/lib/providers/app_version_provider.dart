import "package:package_info_plus/package_info_plus.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

part "app_version_provider.g.dart";

/// The installed app's version as the stores show it (`version`, e.g. "0.1.2") and its build number (`build`).
typedef AppVersion = ({String version, String build});

/// Read once from the platform; it cannot change while the app runs.
@Riverpod(keepAlive: true)
Future<AppVersion> appVersion(Ref ref) async {
  final info = await PackageInfo.fromPlatform();
  return (version: info.version, build: info.buildNumber);
}
