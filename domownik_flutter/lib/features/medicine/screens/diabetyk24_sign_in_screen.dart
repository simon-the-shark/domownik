import "dart:async";

import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../core/diabetyk24_sign_in_view.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../api/diabetyk24_repository.dart";

/// Sign-in to Diabetyk24 in a WebView. Once signed in, the session is stored on this phone, the orders are checked
/// and the screen closes. The reload button starts the WebView over (its cookies stay), for a page that got stuck.
class Diabetyk24SignInScreen extends HookConsumerWidget {
  const Diabetyk24SignInScreen({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.medicine.diabetyk24;
    final attempt = useState(0);
    return AppScreen(
      title: t.signInTitle,
      subtitle: t.signInHint,
      bottomPadding: AppSpacing.md,
      leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: context.t.common.back, onPressed: onDone),
      trailing: [AppIconButton(icon: AppIcons.arrowsClockwise, tooltip: t.reload, onPressed: () => attempt.value++)],
      slivers: [
        SliverFillRemaining(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: DecoratedBox(
              decoration: BoxDecoration(color: context.appColors.surface),
              child: Diabetyk24SignInView(
                key: ValueKey(attempt.value),
                onSignedIn: (session) {
                  unawaited(ref.read(diabetyk24Provider.notifier).connect(session));
                  onDone();
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
