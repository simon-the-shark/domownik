import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../i18n/strings.g.dart";
import "../theme/app_icons.dart";
import "../theme/theme_context.dart";
import "app_icon_button.dart";

/// Screen layout: our own large title (no system app bar), optional subtitle and trailing widgets, then [slivers].
///
/// Fits the room it gets, not the window: margins grow from `size-window-medium`, one column is capped at
/// `size-content-max`. A screen with a [side] splits into two columns once they fit; a [wide] one lets its grids of
/// cards (`SliverCards`, `MasonryColumns`) use up to `size-content-wide`.
class AppScreen extends HookWidget {
  const AppScreen({
    required this.title,
    required this.slivers,
    this.subtitle,
    this.subtitleTrailing,
    this.side = const [],
    this.sideFirst = false,
    this.wide = false,
    this.trailing = const [],
    this.onBack,
    this.leading,
    this.titleColor,
    this.onRefresh,
    this.bottomPadding = AppSpacing.xxxl,
    this.footer,
    super.key,
  });

  static const _mainFlex = 3;
  static const _sideFlex = 2;

  /// The title is large already: with a big system font it grows up to here, so long words are not broken in half.
  static const _titleMaxTextScale = 1.4;

  final String title;
  final String? subtitle;

  /// At the end of the subtitle's line, which then spans the whole width below the title and [trailing]. For screens
  /// whose header would not fit in one row on a phone. Shown only with a [subtitle].
  final Widget? subtitleTrailing;
  final List<Widget> trailing;

  /// The back button of a screen opened from another one: above the title on a phone, next to it with more room.
  final VoidCallback? onBack;

  /// Another button in place of the back one, e.g. "Anuluj" of a form.
  final Widget? leading;
  final Color? titleColor;
  final List<Widget> slivers;

  /// The second, narrower column (a summary, a filter, what goes with the main content). Without room for two columns
  /// it is shown below [slivers], or above them with [sideFirst].
  final List<Widget> side;

  /// Whether the [side] is read before [slivers]: above them in one column, on the left in two.
  final bool sideFirst;

  /// Whether content without a [side] may go wider than one column, for grids of cards.
  final bool wide;
  final Future<void> Function()? onRefresh;

  /// Room below the content, e.g. for the undo snackbar.
  final double bottomPadding;

  /// The screen's main action (e.g. "Zapisz"), pinned below the scrolling content so it never needs a scroll. The
  /// app lifts every route above the keyboard, so it stays in reach while typing.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    // Both columns keep their state (the picked day, a typed text) when the window is resized past the split.
    final mainKey = useMemoized(GlobalKey.new);
    final sideKey = useMemoized(GlobalKey.new);
    return LayoutBuilder(
      builder: (context, constraints) => _layout(context, constraints.maxWidth, mainKey: mainKey, sideKey: sideKey),
    );
  }

  /// The content below the header: one column, or the main one and the [side] next to each other.
  List<Widget> _body({required bool twoColumns, required GlobalKey mainKey, required GlobalKey sideKey}) {
    if (side.isEmpty) return slivers;
    final main = SliverMainAxisGroup(key: mainKey, slivers: slivers);
    final aside = SliverMainAxisGroup(key: sideKey, slivers: side);
    if (!twoColumns) return sideFirst ? [aside, main] : [main, aside];
    final columns = [
      SliverCrossAxisExpanded(flex: _mainFlex, sliver: main),
      const SliverConstrainedCrossAxis(
        maxExtent: AppSpacing.xl,
        sliver: SliverToBoxAdapter(child: SizedBox.shrink()),
      ),
      SliverCrossAxisExpanded(flex: _sideFlex, sliver: aside),
    ];
    return [SliverCrossAxisGroup(slivers: sideFirst ? columns.reversed.toList() : columns)];
  }

  Widget _layout(BuildContext context, double width, {required GlobalKey mainKey, required GlobalKey sideKey}) {
    final roomy = width >= AppSizes.windowMedium;
    final margin = roomy ? AppSpacing.xxl : AppSpacing.lg;
    final twoColumns = side.isNotEmpty && width - margin * 2 >= AppSizes.twoColumnsMin;
    final contentMax = wide || twoColumns ? AppSizes.contentWide : AppSizes.contentMax;
    final horizontal = width > contentMax + margin * 2 ? (width - contentMax) / 2 : margin;
    final subtitle = this.subtitle;
    final subtitleTrailing = this.subtitleTrailing;
    final onBack = this.onBack;
    final leading =
        this.leading ??
        (onBack == null
            ? null
            : AppIconButton(icon: AppIcons.caretLeft, tooltip: context.t.common.back, onPressed: onBack));
    // The buttons go above the title when they would leave too little room for its words.
    final titleRoom = width - horizontal * 2 - trailing.length * (AppSizes.tap + AppSpacing.sm);
    final stacked = trailing.isNotEmpty && titleRoom < MediaQuery.textScalerOf(context).scale(AppSizes.titleMin);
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
                  if (stacked) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (leading != null && !roomy) leading,
                        Expanded(
                          child: Wrap(
                            alignment: WrapAlignment.end,
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: trailing,
                          ),
                        ),
                      ],
                    ),
                    const Gap(AppSpacing.md),
                  ] else if (leading != null && !roomy) ...[
                    leading,
                    const Gap(AppSpacing.sm),
                  ],
                  Row(
                    crossAxisAlignment: roomy ? CrossAxisAlignment.center : CrossAxisAlignment.end,
                    children: [
                      if (leading != null && roomy) ...[leading, const Gap(AppSpacing.lg)],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: MediaQuery.withClampedTextScaling(
                                maxScaleFactor: _titleMaxTextScale,
                                child: Text(title, style: context.typo.screenTitle.copyWith(color: titleColor)),
                              ),
                            ),
                            if (subtitle != null && subtitleTrailing == null) ...[
                              const Gap(AppSpacing.xxs),
                              Text(subtitle, style: context.typo.secondary),
                            ],
                          ],
                        ),
                      ),
                      if (!stacked)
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
          for (final sliver in _body(twoColumns: twoColumns, mainKey: mainKey, sideKey: sideKey))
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
