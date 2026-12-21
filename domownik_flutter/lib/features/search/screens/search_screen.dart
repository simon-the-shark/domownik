import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/search_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_text_field.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/module_tone.dart";
import "../api/search_results_provider.dart";
import "../models/search_hit.dart";
import "../utils/search_text.dart";
import "search_screen_fixtures.dart";

/// Searching recipes, medicines, deadlines, tasks and expenses at once; a result opens where it lives.
class SearchScreen extends HookConsumerWidget {
  const SearchScreen({required this.onBack, required this.onOpen, super.key});

  final VoidCallback onBack;
  final ValueChanged<SearchHit> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final controller = useTextEditingController();
    final text = useValueListenable(controller).text;
    final query = useDebounced(text, SearchConfig.debounce) ?? "";
    final tooShort = foldForSearch(query).length < SearchConfig.minLength;
    return AppScreen(
      title: t.search.title,
      leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: t.common.back, onPressed: onBack),
      slivers: [
        SliverToBoxAdapter(
          child: AppTextField(
            controller: controller,
            hint: t.search.hint,
            autofocus: true,
            textInputAction: TextInputAction.search,
            textCapitalization: TextCapitalization.none,
          ),
        ),
        const SliverGap(AppSpacing.lg),
        if (tooShort)
          SliverToBoxAdapter(
            child: EmptyState(icon: AppIcons.magnifyingGlass, message: t.search.start),
          )
        else
          switch (ref.watch(searchResultsProvider(query))) {
            AsyncError(:final error, :final stackTrace) => SliverToBoxAdapter(
              child: ErrorView(error, stackTrace: stackTrace),
            ),
            AsyncData(:final value) when value.isEmpty => SliverToBoxAdapter(
              child: EmptyState(icon: AppIcons.magnifyingGlass, message: t.search.empty),
            ),
            AsyncData(:final value) => _Results(hits: value, onOpen: onOpen),
            _ => Skeletonizer.sliver(
              child: _Results(hits: searchFixture, onOpen: (_) {}),
            ),
          },
      ],
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.hits, required this.onOpen});

  final IList<SearchHit> hits;
  final ValueChanged<SearchHit> onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.t.search;
    final kinds = SearchKind.values.where((kind) => hits.any((hit) => hit.kind == kind));
    return SliverList.list(
      children: [
        for (final kind in kinds) ...[
          Text(switch (kind) {
            SearchKind.recipe => t.kinds.recipes,
            SearchKind.medicine => t.kinds.medicines,
            SearchKind.deadline => t.kinds.deadlines,
            SearchKind.task => t.kinds.tasks,
            SearchKind.expense => t.kinds.expenses,
            SearchKind.note => t.kinds.notes,
          }, style: context.typo.section),
          const Gap(AppSpacing.sm),
          for (final hit in hits.where((hit) => hit.kind == kind)) ...[
            _HitRow(hit: hit, onTap: () => onOpen(hit)),
            const Gap(AppSpacing.sm),
          ],
          const Gap(AppSpacing.md),
        ],
      ],
    );
  }
}

class _HitRow extends StatelessWidget {
  const _HitRow({required this.hit, required this.onTap});

  final SearchHit hit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t.search;
    final c = context.appColors;
    final (tone, icon) = switch (hit.kind) {
      SearchKind.recipe => (ModuleTone.kitchen, AppIcons.cookingPot),
      SearchKind.medicine => (ModuleTone.medicine, AppIcons.firstAidKit),
      SearchKind.deadline => (ModuleTone.deadlines, AppIcons.shieldCheck),
      SearchKind.task => (ModuleTone.neutral, AppIcons.checkCircle),
      SearchKind.expense => (ModuleTone.settlement, AppIcons.receipt),
      SearchKind.note => (ModuleTone.deadlines, AppIcons.notepad),
    };
    final (background, _, iconColor) = tone.colors(c);
    final detail = [
      if (hit.extra case final extra?)
        if (hit.kind == SearchKind.recipe) t.ingredient(name: extra) else extra,
      if (hit.day case final day?) formatDay(readDay(day)),
      if (hit.amount case (:final cents, :final currency)) formatMoney(cents, currency: currency),
      if (hit.done) t.done,
    ].join(" · ");
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      semanticLabel: detail.isEmpty ? hit.title : "${hit.title}, $detail",
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadius.sm)),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Icon(icon, size: AppSizes.iconSmall, color: iconColor),
            ),
          ),
          const Gap(AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(hit.title, style: context.typo.bodyStrong),
                if (detail.isNotEmpty) Text(detail, style: context.typo.secondary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
