import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_save.dart";
import "../../../hooks/use_today.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/shopping_list_writer.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/guess_section.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/copy_text.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/member_avatar.dart";
import "../../../widgets/open_link.dart";
import "../../../widgets/record_attachments.dart";
import "../../../widgets/sliver_error_view.dart";
import "../../../widgets/status_badge.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/recipe_detail_provider.dart";
import "../api/recipes_repository.dart";
import "../models/recipe_detail.dart";
import "../utils/split_tags.dart";
import "../widgets/ingredients_card.dart";
import "recipe_screen_fixtures.dart";

/// The recipe card: servings that rescale the ingredients, "missing" ingredients sent to the shopping list in one
/// tap, steps, notes, ratings and the way into cooking mode.
class RecipeScreen extends ConsumerWidget {
  const RecipeScreen({required this.id, required this.onBack, required this.onEdit, required this.onCook, super.key});

  final UuidValue id;
  final VoidCallback onBack;
  final VoidCallback onEdit;
  final ValueChanged<int> onCook;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    return switch (ref.watch(recipeDetailProvider(id))) {
      AsyncError(:final error, :final stackTrace) => AppScreen(
        title: t.recipes.title,
        onBack: onBack,
        slivers: [SliverErrorView(error, stackTrace: stackTrace)],
      ),
      AsyncData(value: null) => AppScreen(
        title: t.recipes.title,
        onBack: onBack,
        slivers: [
          SliverToBoxAdapter(
            child: EmptyState(message: t.recipes.notFound, icon: AppIcons.cookingPot),
          ),
        ],
      ),
      AsyncData(value: final detail?) => _RecipeView(
        key: ValueKey(id),
        detail: detail,
        onBack: onBack,
        onEdit: onEdit,
        onCook: onCook,
      ),
      _ => Skeletonizer(
        child: _RecipeView(detail: recipeScreenFixture, onBack: onBack, onEdit: () {}, onCook: (_) {}),
      ),
    };
  }
}

class _RecipeView extends HookConsumerWidget {
  const _RecipeView({
    required this.detail,
    required this.onBack,
    required this.onEdit,
    required this.onCook,
    super.key,
  });

  final RecipeDetail detail;
  final VoidCallback onBack;
  final VoidCallback onEdit;
  final ValueChanged<int> onCook;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final c = context.appColors;
    final recipe = detail.recipe;
    // Null until someone chooses: then the recipe's own number counts, also after an edit changes it.
    final chosenServings = useState<int?>(null);
    final servings = chosenServings.value ?? recipe.servings;
    final missing = useState<ISet<UuidValue>>(const ISetConst({}));
    final household = ref.watch(householdStateProvider).value;
    final scale = servings / recipe.servings;
    final tags = splitTags(recipe.tags);
    final minutes = recipe.totalMinutes;
    // "Ostatnio 3 dni temu" is counted from today.
    useToday();
    final days = detail.daysSinceCooked;
    final subtitle = [
      ?recipe.source,
      if (days == null)
        t.recipes.neverCooked
      else
        "${t.recipes.cooked(n: detail.timesCooked)}, ${t.recipes.lastCooked(n: days)}",
    ].join(" · ");
    final addMissing = useSave(() async {
      final writer = ref.read(shoppingListWriterProvider.notifier);
      final added = await writer.add(
        [
          for (final item in detail.ingredients.where((item) => missing.value.contains(item.id)))
            (
              name: item.name,
              quantity: item.quantity == null ? null : item.quantity! * scale,
              unit: item.unit,
              section: guessSection(item.name),
            ),
        ],
        source: recipe.source?.toLowerCase() == "cookidoo" ? ShoppingSource.cookidoo : ShoppingSource.recipe,
        sourceLabel: recipe.title,
      );
      if (!context.mounted) return;
      missing.value = const ISetConst({});
      showUndoSnackbar(
        context,
        message: t.recipes.addedToList(n: added.length),
        onUndo: () => unawaited(writer.remove(added)),
      );
    });

    return AppScreen(
      title: recipe.title,
      subtitle: subtitle,
      onBack: onBack,
      trailing: [
        AppIconButton(
          icon: recipe.favorite ? AppIcons.heartFill : AppIcons.heart,
          tooltip: recipe.favorite ? t.recipes.unfavorite : t.recipes.favorite,
          color: recipe.favorite ? c.clay : null,
          onPressed: () =>
              unawaited(ref.read(recipesRepositoryProvider.notifier).setFavorite(recipe, favorite: !recipe.favorite)),
        ),
        AppIconButton(icon: AppIcons.pencilSimple, tooltip: t.common.edit, onPressed: onEdit),
      ],
      sideFirst: true,
      side: [
        if (tags.isNotEmpty || minutes != null) ...[
          SliverToBoxAdapter(
            child: _Badges(minutes: minutes, tags: tags),
          ),
          const SliverGap(AppSpacing.md),
        ],
        SliverToBoxAdapter(
          child: IngredientsCard(
            detail: detail,
            servings: servings,
            onServings: (value) => chosenServings.value = value,
            missing: missing.value,
            onMissing: (value) => missing.value = value,
            onAddMissing: addMissing,
          ),
        ),
        const SliverGap(AppSpacing.md),
      ],
      slivers: [
        if (detail.steps.isNotEmpty) ...[
          SliverToBoxAdapter(child: _Steps(steps: detail.steps)),
          const SliverGap(AppSpacing.md),
        ],
        if (recipe.notes case final notes? when notes.isNotEmpty) ...[
          SliverToBoxAdapter(child: _Notes(notes: notes)),
          const SliverGap(AppSpacing.md),
        ],
        if (_ratings(detail, household) case final ratings when ratings.isNotEmpty) ...[
          SliverToBoxAdapter(child: _Ratings(ratings: ratings)),
          const SliverGap(AppSpacing.lg),
        ],
        SliverToBoxAdapter(
          child: AppButton(
            label: t.recipes.cook,
            icon: AppIcons.chefHat,
            expand: true,
            onPressed: () => onCook(servings),
          ),
        ),
        if (recipe.sourceUrl case final url? when url.isNotEmpty) ...[
          const SliverGap(AppSpacing.lg),
          SliverToBoxAdapter(child: _SourceLink(url: url)),
        ],
        if (recipe.id case final id?) ...[
          const SliverGap(AppSpacing.lg),
          SliverToBoxAdapter(
            child: RecordAttachments(
              kind: AttachmentOwner.recipe,
              ownerId: id,
              pending: const [],
              onAddPending: (_) {},
              onRemovePending: (_) {},
            ),
          ),
        ],
      ],
    );
  }

  List<(Member, int)> _ratings(RecipeDetail detail, HouseholdState? household) => [
    for (final MapEntry(:key, :value) in detail.ratings.entries)
      if (household?.memberById(key) case final member?) (member, value),
  ];
}

/// How long it takes and the recipe's tags.
class _Badges extends StatelessWidget {
  const _Badges({required this.minutes, required this.tags});

  final int? minutes;
  final IList<String> tags;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      if (minutes case final minutes?)
        StatusBadge(
          label: context.t.recipes.minutes(n: minutes),
          tone: StatusTone.neutral,
          icon: AppIcons.timer,
        ),
      for (final tag in tags) StatusBadge(label: tag, tone: StatusTone.kitchen),
    ],
  );
}

class _Steps extends StatelessWidget {
  const _Steps({required this.steps});

  final IList<RecipeStep> steps;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.t.recipes.steps, style: context.typo.section),
        for (final (index, step) in steps.indexed)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: AppSizes.avatarSmall,
                  child: Text("${index + 1}", style: context.typo.bodyStrong.copyWith(color: context.appColors.clay)),
                ),
                Expanded(child: Text(step.text, style: context.typo.body)),
              ],
            ),
          ),
      ],
    ),
  );
}

class _Notes extends StatelessWidget {
  const _Notes({required this.notes});

  final String notes;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return AppCard(
      color: c.mustardSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.t.recipes.notes, style: context.typo.section.copyWith(color: c.onMustardSoft)),
          const Gap(AppSpacing.xs),
          Text(notes, style: context.typo.body.copyWith(color: c.onMustardSoft)),
        ],
      ),
    );
  }
}

/// The page the recipe comes from; a tap opens it.
class _SourceLink extends StatelessWidget {
  const _SourceLink({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => openLink(context, url),
    semanticLabel: "${context.t.common.openLink}: $url",
    child: Row(
      children: [
        Icon(AppIcons.link, size: AppSizes.icon, color: context.appColors.inkMuted),
        const Gap(AppSpacing.md),
        Expanded(
          child: Text(url, style: context.typo.secondary, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
        AppIconButton(icon: AppIcons.copy, tooltip: context.t.common.copy, onPressed: () => copyText(context, url)),
      ],
    ),
  );
}

/// What each person thought of it.
class _Ratings extends StatelessWidget {
  const _Ratings({required this.ratings});

  final List<(Member, int)> ratings;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.lg,
    runSpacing: AppSpacing.sm,
    children: [
      for (final (member, rating) in ratings)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            MemberAvatar(member: member, size: AppSizes.avatarSmall),
            const Gap(AppSpacing.xs),
            Text(
              context.t.recipes.rating(name: member.name, rating: rating),
              style: context.typo.secondary,
            ),
          ],
        ),
    ],
  );
}
