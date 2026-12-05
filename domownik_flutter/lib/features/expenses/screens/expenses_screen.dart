import "package:flutter/widgets.dart";

import "../../../i18n/strings.g.dart";
import "../../../widgets/app_screen.dart";

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScreen(title: context.t.expenses.title, slivers: const []);
}
