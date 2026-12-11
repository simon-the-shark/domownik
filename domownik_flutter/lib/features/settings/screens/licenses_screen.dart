import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/pressable.dart";
import "../api/licenses_provider.dart";
import "../models/package_license.dart";
import "licenses_fixtures.dart";

/// Every package bundled in the app with the number of its licenses; a row opens the texts.
class LicensesScreen extends ConsumerWidget {
  const LicensesScreen({required this.onBack, required this.onOpenPackage, super.key});

  final VoidCallback onBack;
  final ValueChanged<String> onOpenPackage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settings.licenses;
    final licenses = ref.watch(licensesProvider);
    return AppScreen(
      title: t.title,
      subtitle: licenses.value == null ? null : t.packages(n: licenses.value!.length),
      leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: context.t.common.back, onPressed: onBack),
      slivers: [
        switch (licenses) {
          AsyncError(:final error, :final stackTrace) => SliverToBoxAdapter(
            child: ErrorView(error, stackTrace: stackTrace),
          ),
          AsyncData(:final value) => _List(licenses: value, onOpen: onOpenPackage),
          _ => Skeletonizer.sliver(child: _List(licenses: licensesFixture, onOpen: null)),
        },
      ],
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.licenses, required this.onOpen});

  final IList<PackageLicense> licenses;

  /// Null while loading.
  final ValueChanged<String>? onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return DecoratedSliver(
      decoration: ShapeDecoration(shape: AppShapes.rounded(AppRadius.lg), color: c.surface),
      sliver: SliverList.separated(
        itemCount: licenses.length,
        separatorBuilder: (context, _) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: SizedBox(
            height: AppSizes.hairline,
            child: ColoredBox(color: c.line),
          ),
        ),
        itemBuilder: (context, index) {
          final license = licenses[index];
          final onOpen = this.onOpen;
          return Pressable(
            onTap: onOpen == null ? null : () => onOpen(license.name),
            shape: AppShapes.rounded(AppRadius.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.row),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                child: Row(
                  children: [
                    Expanded(child: Text(license.name, style: context.typo.bodyStrong)),
                    Text(context.t.settings.licenses.count(n: license.texts.length), style: context.typo.secondary),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(AppIcons.caretRight, size: AppSizes.iconSmall, color: c.inkMuted),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
