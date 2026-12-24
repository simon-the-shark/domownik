import "dart:io";

import "package:serverpod/serverpod.dart";

/// Which sources this server was built from. Open to anyone: CD asks before it ships the apps
/// (`scripts/wait_for_server.sh`), and a hash says nothing about the household.
class ServerVersionEndpoint extends Endpoint {
  /// The hash from `scripts/server_version.sh`, stored next to the executable by the Dockerfile; "dev" without one.
  Future<String> current(Session session) async => _version;

  static final String _version = _read(File("version.txt"));

  static String _read(File file) {
    final version = file.existsSync() ? file.readAsStringSync().trim() : "";
    return version.isEmpty ? "dev" : version;
  }
}
