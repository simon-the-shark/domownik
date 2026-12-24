import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../i18n/strings.g.dart";
import "../providers/settings_provider.dart";
import "../theme/app_scroll_behavior.dart";
import "../theme/app_theme.dart";
import "../theme/theme_context.dart";

class App extends ConsumerWidget {
  const App({required this.router, super.key});

  final GoRouter router;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(settingsProvider.select((settings) => settings.themeMode));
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
      // No Scaffold anywhere: give every page (sign-in, onboarding, board included) the screen background and a base
      // text style, otherwise Flutter falls back to its debug style (black, yellow double underline).
      // Also do what Scaffold's resizeToAvoidBottomInset would: shrink the pages and sheets above the keyboard, so
      // their scroll views reach the bottom and a focused field scrolls into view instead of hiding under it.
      builder: (context, child) => ColoredBox(
        color: context.appColors.bg,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: MediaQuery.removeViewInsets(
            context: context,
            removeBottom: true,
            child: SkeletonizerConfig(
              data: AppTheme.skeletons(context.appColors, animated: !MediaQuery.disableAnimationsOf(context)),
              child: DefaultTextStyle(style: context.typo.body, child: child ?? const SizedBox.shrink()),
            ),
          ),
        ),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
