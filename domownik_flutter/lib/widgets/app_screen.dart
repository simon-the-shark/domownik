import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";

/// Screen layout: our own large title (no system app bar), optional subtitle and trailing widgets, then [slivers].
/// Margins grow on tablets and content is capped at `size-content-max`.
class AppScreen extends StatelessWidget {
  const AppScreen({
    required this.title,
    required this.slivers,
    this.subtitle,
    this.trailing = const [],
    this.leading,
    this.titleColor,
    this.onRefresh,
    this.bottomPadding = AppSizes.cameraButton + AppSpacing.xl,
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<Widget> trailing;

  /// E.g. a back button for screens pushed above the tabs.
  final Widget? leading;
  final Color? titleColor;
  final List<Widget> slivers;
  final Future<void> Function()? onRefresh;

  /// Room below the content for the camera button / snackbar.
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final margin = width >= AppSizes.tabletBreakpoint ? AppSpacing.xxl : AppSpacing.lg;
    final horizontal = width > AppSizes.contentMax + margin * 2 ? (width - AppSizes.contentMax) / 2 : margin;
    final subtitle = this.subtitle;
    final leading = this.leading;
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(horizontal, AppSpacing.xl, horizontal, AppSpacing.xl),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (leading != null) ...[leading, const Gap(AppSpacing.sm)],
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(title, style: context.typo.screenTitle.copyWith(color: titleColor)),
                            ),
                            if (subtitle != null) ...[
                              const Gap(AppSpacing.xxs),
                              Text(subtitle, style: context.typo.secondary),
                            ],
                          ],
                        ),
                      ),
                      for (final widget in trailing) ...[const Gap(AppSpacing.sm), widget],
                    ],
                  ),
                ],
              ),
            ),
          ),
          for (final sliver in slivers)
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: horizontal),
              sliver: sliver,
            ),
          SliverGap(bottomPadding + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    );
  }
}
