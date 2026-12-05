import "dart:async";

import "package:flutter_hooks/flutter_hooks.dart";

import "../core/screen_awake.dart";

/// Keeps the screen on while the calling widget is shown.
void useKeepScreenOn() => useEffect(() {
  unawaited(ScreenAwake.keepOn(enabled: true));
  return () => unawaited(ScreenAwake.keepOn(enabled: false));
}, const []);
