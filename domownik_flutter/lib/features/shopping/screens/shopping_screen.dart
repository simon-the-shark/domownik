import "package:flutter/widgets.dart";

import "../../../i18n/strings.g.dart";
import "../../../widgets/app_screen.dart";

class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScreen(title: context.t.shopping.title, slivers: const []);
}
