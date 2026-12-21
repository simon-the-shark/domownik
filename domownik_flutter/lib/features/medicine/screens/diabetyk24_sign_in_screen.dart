import "dart:async";

import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../core/diabetyk24_sign_in_view.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_icon_button.dart";
import "../api/diabetyk24_repository.dart";

/// Sign-in to Diabetyk24 in a WebView. Once signed in, the session is stored on this phone, the orders are checked
/// and the screen closes. The reload button starts the WebView over (its cookies stay), for a page that got stuck.
///
/// Full screen (the route sits above the tabs) with a one-row header: the shop's own header and bottom bar take room
/// already, and with the keyboard up a large title left a strip of the form.
class Diabetyk24SignInScreen extends HookConsumerWidget {
  const Diabetyk24SignInScreen({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.medicine.diabetyk24;
    final c = context.appColors;
    final attempt = useState(0);
    return ColoredBox(
      color: c.bg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, AppSpacing.sm),
              child: Row(
                children: [
                  AppIconButton(icon: AppIcons.caretLeft, tooltip: context.t.common.back, onPressed: onDone),
                  const Gap(AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            t.signInTitle,
                            style: context.typo.bodyStrong,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(t.signInHint, style: context.typo.caption.copyWith(color: c.inkMuted)),
                      ],
                    ),
                  ),
                  const Gap(AppSpacing.sm),
                  AppIconButton(icon: AppIcons.arrowsClockwise, tooltip: t.reload, onPressed: () => attempt.value++),
                ],
              ),
            ),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border(top: BorderSide(color: c.line)),
                ),
                child: Diabetyk24SignInView(
                  key: ValueKey(attempt.value),
                  onSignedIn: (session) {
                    unawaited(ref.read(diabetyk24Provider.notifier).connect(session));
                    onDone();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
