import "package:flutter/widgets.dart";

import "../../../i18n/strings.g.dart";
import "../../../widgets/app_screen.dart";

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScreen(title: context.t.calendar.title, slivers: const []);
}
