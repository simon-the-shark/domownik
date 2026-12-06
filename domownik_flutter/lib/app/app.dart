import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../i18n/strings.g.dart";
import "../providers/reminders_provider.dart";
import "../providers/settings_provider.dart";
import "../theme/app_scroll_behavior.dart";
import "../theme/app_theme.dart";

class App extends ConsumerWidget {
  const App({required this.router, super.key});

  final GoRouter router;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(settingsProvider.select((settings) => settings.themeMode));
    // Reminders follow the local data; signed out it just fails quietly until a session opens.
    ref.listen(remindersProvider, (_, _) {});
    return MaterialApp.router(
      onGenerateTitle: (context) => context.t.common.appName,
      routerConfig: router,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: TranslationProvider.of(context).flutterLocale,
      supportedLocales: AppLocaleUtils.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      scrollBehavior: const AppScrollBehavior(),
      debugShowCheckedModeBanner: false,
    );
  }
}
