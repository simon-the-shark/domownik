import "package:flutter/widgets.dart";

import "../../../i18n/strings.g.dart";
import "../../../widgets/app_screen.dart";

/// Starts as a [StatelessWidget]. Switch the base class only when the screen needs it: `HookWidget` for local
/// state, `ConsumerWidget` for providers, `HookConsumerWidget` for both (AGENTS.md → State: hooks vs Riverpod).
class {{name.pascalCase()}}Screen extends StatelessWidget {
  const {{name.pascalCase()}}Screen({super.key});

  @override
  Widget build(BuildContext context) => AppScreen(title: context.t.{{name.camelCase()}}.title, slivers: const []);
}
