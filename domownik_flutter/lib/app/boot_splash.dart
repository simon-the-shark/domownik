import "package:flutter/widgets.dart";

import "../theme/colors.dart";

/// The first frame, drawn while `bootstrap()` opens the database.
///
/// iOS hands a cold-start link (a home-screen widget, `domownik://…`) to Flutter only after the first frame, and drops
/// it when that frame takes longer than 3 seconds. Opening the database and the session took longer, so the app opened
/// on Today. This plain background shows at once; `EarlyDeepLink` keeps the link until the router exists.
class BootSplash extends StatelessWidget {
  const BootSplash({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: MediaQuery.platformBrightnessOf(context) == Brightness.dark ? AppPalette.darkBg : AppPalette.lightBg,
  );
}
