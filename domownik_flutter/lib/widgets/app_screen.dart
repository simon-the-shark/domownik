import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../i18n/strings.g.dart";
import "../theme/app_icons.dart";
import "../theme/theme_context.dart";
import "app_icon_button.dart";

/// Screen layout: our own large title (no system app bar), optional subtitle and trailing widgets, then [slivers].
/// Margins grow on tablets and content is capped at `size-content-max`.
class AppScreen extends StatelessWidget {
  const AppScreen({
    required this.title,
    required this.slivers,
    this.subtitle,
    this.subtitleTrailing,
    this.trailing = const [],
    this.onBack,
    this.leading,
    this.titleColor,
    this.onRefresh,
    this.bottomPadding = AppSpacing.xxxl,
    this.footer,
    super.key,
  });

  final String title;
  final String? subtitle;

  /// At the end of the subtitle's line, which then spans the whole width below the title and [trailing]. For screens
  /// whose header would not fit in one row on a phone. Shown only with a [subtitle].
  final Widget? subtitleTrailing;
  final List<Widget> trailing;

  /// The back button of a screen opened from another one.
  final VoidCallback? onBack;

  /// Another button in place of the back one, e.g. "Anuluj" of a form.
  final Widget? leading;
  final Color? titleColor;
  final List<Widget> slivers;
  final Future<void> Function()? onRefresh;

  /// Room below the content, e.g. for the undo snackbar.
  final double bottomPadding;

  /// The screen's main action (e.g. "Zapisz"), pinned below the scrolling content so it never needs a scroll. The
  /// app lifts every route above the keyboard, so it stays in reach while typing.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final margin = width >= AppSizes.tabletBreakpoint ? AppSpacing.xxl : AppSpacing.lg;
    final horizontal = width > AppSizes.contentMax + margin * 2 ? (width - AppSizes.contentMax) / 2 : margin;
    final subtitle = this.subtitle;
    final subtitleTrailing = this.subtitleTrailing;
    final onBack = this.onBack;
    final leading =
        this.leading ??
        (onBack == null
            ? null
            : AppIconButton(icon: AppIcons.caretLeft, tooltip: context.t.common.back, onPressed: onBack));
    final footer = this.footer;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final content = SafeArea(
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
                            if (subtitle != null && subtitleTrailing == null) ...[
                              const Gap(AppSpacing.xxs),
                              Text(subtitle, style: context.typo.secondary),
                            ],
                          ],
                        ),
                      ),
                      for (final widget in trailing) ...[const Gap(AppSpacing.sm), widget],
                    ],
                  ),
                  if (subtitle != null && subtitleTrailing != null) ...[
                    const Gap(AppSpacing.xs),
                    Row(
                      children: [
                        Expanded(child: Text(subtitle, style: context.typo.secondary)),
                        const Gap(AppSpacing.sm),
                        subtitleTrailing,
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          for (final sliver in slivers)
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: horizontal),
              sliver: sliver,
            ),
          SliverGap(footer == null ? bottomPadding + bottomInset : bottomPadding),
        ],
      ),
    );
    if (footer == null) return content;
    final c = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: content),
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.bg,
            border: Border(top: BorderSide(color: c.line)),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(horizontal, AppSpacing.md, horizontal, AppSpacing.md + bottomInset),
            child: footer,
          ),
        ),
      ],
    );
  }
}
