import "package:flutter/widgets.dart";

import "../../../i18n/strings.g.dart";
import "../../../widgets/app_screen.dart";

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScreen(title: context.t.today.title, slivers: const []);
}
