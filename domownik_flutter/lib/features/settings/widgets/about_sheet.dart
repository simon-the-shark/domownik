import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/app_version_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/oczko.dart";

/// "O aplikacji": the mark, the name, the version and the way to the open source licenses. Shown in a sheet.
class AboutSheet extends ConsumerWidget {
  const AboutSheet({required this.onOpenLicenses, super.key});

  final VoidCallback onOpenLicenses;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settings.about;
    final version = ref.watch(appVersionProvider).value;
    return SingleChildScrollView(
      child: Column(
        children: [
          const Oczko(),
          const Gap(AppSpacing.lg),
          Text(context.t.common.appName, style: context.typo.screenTitle, textAlign: TextAlign.center),
          if (version != null) ...[
            const Gap(AppSpacing.xs),
            Text(
              t.versionLabel(version: version.version, build: version.build),
              style: context.typo.secondary,
              textAlign: TextAlign.center,
            ),
          ],
          const Gap(AppSpacing.lg),
          Text(t.tagline, style: context.typo.body, textAlign: TextAlign.center),
          const Gap(AppSpacing.xl),
          AppButton(
            label: t.licenses,
            icon: AppIcons.fileText,
            variant: AppButtonVariant.soft,
            expand: true,
            onPressed: onOpenLicenses,
          ),
        ],
      ),
    );
  }
}
