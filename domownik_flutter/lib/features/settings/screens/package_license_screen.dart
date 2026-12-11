import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/error_view.dart";
import "../api/licenses_provider.dart";
import "../models/package_license.dart";
import "licenses_fixtures.dart";

/// The license texts of one bundled package.
class PackageLicenseScreen extends ConsumerWidget {
  const PackageLicenseScreen({required this.name, required this.onBack, super.key});

  final String name;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settings.licenses;
    return AppScreen(
      title: name,
      leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: context.t.common.back, onPressed: onBack),
      slivers: [
        switch (ref.watch(packageLicenseProvider(name))) {
          AsyncError(:final error, :final stackTrace) => SliverToBoxAdapter(
            child: ErrorView(error, stackTrace: stackTrace),
          ),
          AsyncData(value: null) => SliverToBoxAdapter(
            child: EmptyState(message: t.notFound, icon: AppIcons.fileText),
          ),
          AsyncData(:final value?) => _Texts(license: value),
          _ => Skeletonizer.sliver(child: _Texts(license: licensesFixture.first)),
        },
      ],
    );
  }
}

class _Texts extends StatelessWidget {
  const _Texts({required this.license});

  final PackageLicense license;

  @override
  Widget build(BuildContext context) => SliverList.separated(
    itemCount: license.texts.length,
    separatorBuilder: (context, _) => const Gap(AppSpacing.md),
    itemBuilder: (context, index) => AppCard(child: Text(license.texts[index], style: context.typo.caption)),
  );
}
