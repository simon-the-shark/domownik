// Development entry point used by `serverpod start`, so agents can drive the app through the Dart MCP.
import "package:flutter_driver/driver_extension.dart";

import "main.dart" as app;

Future<void> main() async {
  enableFlutterDriverExtension(
    // Off by default so the app stays usable by hand; agents that need to type set it to true and hot restart.
    enableTextEntryEmulation: false,
  );
  await app.main();
}
