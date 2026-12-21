import "package:flutter/foundation.dart";

import "logger.dart";
import "old_ai_model_stub.dart" if (dart.library.io) "old_ai_model_io.dart" as disk;

/// Versions up to 0.15 could download an on-device language model (2.6 GB). Nothing uses it any more, so its file is
/// deleted at the first start of a newer version.
Future<void> removeOldAiModel() async {
  if (kIsWeb || (defaultTargetPlatform != TargetPlatform.android && defaultTargetPlatform != TargetPlatform.iOS)) {
    return;
  }
  try {
    final removed = await disk.deleteOldAiModel();
    if (removed > 0) appLogger.info("Deleted the old on-device AI model ($removed files)");
  } on Exception catch (error, stackTrace) {
    appLogger.warning("Could not delete the old on-device AI model", error, stackTrace);
  }
}
