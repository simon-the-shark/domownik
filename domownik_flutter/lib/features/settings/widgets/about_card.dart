import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/about_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/app_version_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/oczko.dart";
import "../../../widgets/pressable.dart";
import "../../../widgets/undo_snackbar.dart";
import "../hooks/use_tap_counter.dart";

/// The app's name and version at the bottom of the settings. The card opens "O aplikacji"; tapping the version
/// [AboutConfig.tapsToLogs] times in a row opens the logs, with a countdown for the last few taps.
class AboutCard extends HookConsumerWidget {
  const AboutCard({required this.onOpenAbout, required this.onOpenLogs, super.key});

  final VoidCallback onOpenAbout;
  final VoidCallback onOpenLogs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settings.about;
    final version = ref.watch(appVersionProvider).value;
    final onVersionTap = useTapCounter(
      target: AboutConfig.tapsToLogs,
      pause: AboutConfig.tapPause,
      onProgress: (remaining) {
        if (AboutConfig.tapsToLogs - remaining >= AboutConfig.tapsHintFrom) {
          showUndoSnackbar(context, message: t.tapsLeft(n: remaining));
        }
      },
      onDone: () {
        hideUndoSnackbar();
        onOpenLogs();
      },
    );
    return AppCard(
      onTap: onOpenAbout,
      semanticLabel: t.title,
      child: Row(
        children: [
          const Oczko(size: AppSizes.oczkoSmall, ringOpacity: AppOpacity.oczkoRing),
          const Gap(AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.t.common.appName, style: context.typo.section),
                const Gap(AppSpacing.xxs),
                Text(t.hint, style: context.typo.secondary),
              ],
            ),
          ),
          if (version != null) ...[const Gap(AppSpacing.sm), _VersionPill(version: version, onTap: onVersionTap)],
          const Gap(AppSpacing.xs),
          Icon(AppIcons.caretRight, size: AppSizes.iconSmall, color: context.appColors.inkMuted),
        ],
      ),
    );
  }
}

class _VersionPill extends StatelessWidget {
  const _VersionPill({required this.version, required this.onTap});

  final AppVersion version;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t.settings.about;
    final c = context.appColors;
    return Pressable(
      onTap: onTap,
      shape: AppShapes.pill,
      semanticLabel: t.versionLabel(version: version.version, build: version.build),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.tap),
        child: Center(
          child: DecoratedBox(
            decoration: ShapeDecoration(shape: AppShapes.pill, color: c.surfaceSunk),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              child: ExcludeSemantics(
                child: Text(
                  t.short(version: version.version, build: version.build),
                  style: context.typo.badge.copyWith(color: c.inkMuted),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
