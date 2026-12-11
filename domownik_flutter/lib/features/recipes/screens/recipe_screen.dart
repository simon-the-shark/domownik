import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/shopping_list_keys_provider.dart";
import "../../../providers/shopping_list_writer.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/guess_section.dart";
import "../../../utils/product_key.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/person_avatar.dart";
import "../../../widgets/status_badge.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/recipe_detail_provider.dart";
import "../api/recipes_repository.dart";
import "../models/recipe_detail.dart";
import "../utils/split_tags.dart";
import "../widgets/ingredient_row.dart";
import "../widgets/servings_stepper.dart";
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
    final back = AppIconButton(icon: AppIcons.caretLeft, tooltip: t.common.back, onPressed: onBack);
    return switch (ref.watch(recipeDetailProvider(id))) {
      AsyncError(:final error, :final stackTrace) => AppScreen(
        title: t.recipes.title,
        leading: back,
        slivers: [SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace))],
      ),
      AsyncData(value: null) => AppScreen(
        title: t.recipes.title,
        leading: back,
        slivers: [
          SliverToBoxAdapter(
            child: EmptyState(message: t.recipes.notFound, icon: AppIcons.cookingPot),
          ),
        ],
      ),
      AsyncData(value: final detail?) => _RecipeView(
        key: ValueKey(id),
        detail: detail,
        leading: back,
        onEdit: onEdit,
        onCook: onCook,
      ),
      _ => Skeletonizer(
        child: _RecipeView(detail: recipeScreenFixture, leading: back, onEdit: () {}, onCook: (_) {}),
      ),
    };
  }
}

class _RecipeView extends HookConsumerWidget {
  const _RecipeView({
    required this.detail,
    required this.leading,
    required this.onEdit,
    required this.onCook,
    super.key,
  });

  final RecipeDetail detail;
  final Widget leading;
  final VoidCallback onEdit;
  final ValueChanged<int> onCook;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final c = context.appColors;
    final recipe = detail.recipe;
    final servings = useState(recipe.servings);
    final missing = useState<ISet<UuidValue>>(const ISetConst({}));
    final onList = ref.watch(shoppingListKeysProvider).value ?? const ISetConst<String>({});
    final household = ref.watch(householdStateProvider).value;
    final scale = servings.value / recipe.servings;
    final tags = splitTags(recipe.tags);
    final minutes = recipe.totalMinutes;
    final days = detail.daysSinceCooked;
    final subtitle = [
      ?recipe.source,
      if (days == null)
        t.recipes.neverCooked
      else
        "${t.recipes.cooked(n: detail.timesCooked)}, ${t.recipes.lastCooked(n: days)}",
    ].join(" · ");
    final toAdd = detail.ingredients.where((item) => missing.value.contains(item.id)).toList();

    Future<void> addMissing() async {
      final writer = ref.read(shoppingListWriterProvider.notifier);
      final added = await writer.add(
        [
          for (final item in toAdd)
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
      missing.value = const ISetConst({});
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: t.recipes.addedToList(n: added.length),
        onUndo: () => unawaited(writer.remove(added)),
      );
    }

    final sections = <String?, List<Ingredient>>{};
    for (final item in detail.ingredients) {
      (sections[item.section] ??= []).add(item);
    }

    return AppScreen(
      title: recipe.title,
      subtitle: subtitle,
      leading: leading,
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
      slivers: [
        if (tags.isNotEmpty || minutes != null) ...[
          SliverToBoxAdapter(
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (minutes != null)
                  StatusBadge(
                    label: t.recipes.minutes(n: minutes),
                    tone: StatusTone.neutral,
                    icon: AppIcons.timer,
                  ),
                for (final tag in tags) StatusBadge(label: tag, tone: StatusTone.kitchen),
              ],
            ),
          ),
          const SliverGap(AppSpacing.md),
        ],
        SliverToBoxAdapter(
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(t.recipes.ingredients, style: context.typo.section)),
                    ServingsStepper(servings: servings.value, onChanged: (value) => servings.value = value),
                  ],
                ),
                const Gap(AppSpacing.xs),
                Text(t.recipes.markMissingHint, style: context.typo.secondary),
                for (final MapEntry(key: section, value: items) in sections.entries) ...[
                  if (section != null) ...[
                    const Gap(AppSpacing.sm),
                    Text(section.toUpperCase(), style: context.typo.caption.copyWith(color: c.inkMuted)),
                  ],
                  for (final item in items)
                    IngredientRow(
                      ingredient: item,
                      scale: scale,
                      onList: onList.contains(productKey(item.name)),
                      missing: missing.value.contains(item.id),
                      onToggleMissing: () {
                        final id = item.id!;
                        missing.value = missing.value.contains(id) ? missing.value.remove(id) : missing.value.add(id);
                      },
                    ),
                ],
                if (toAdd.isNotEmpty) ...[
                  const Gap(AppSpacing.md),
                  AppButton(
                    label: t.recipes.addMissing(n: toAdd.length),
                    icon: AppIcons.basket,
                    variant: AppButtonVariant.soft,
                    onPressed: () => unawaited(addMissing()),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SliverGap(AppSpacing.md),
        if (detail.steps.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(t.recipes.steps, style: context.typo.section),
                  for (final (index, step) in detail.steps.indexed)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.md),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: AppSizes.avatarSmall,
                            child: Text("${index + 1}", style: context.typo.bodyStrong.copyWith(color: c.clay)),
                          ),
                          Expanded(child: Text(step.text, style: context.typo.body)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SliverGap(AppSpacing.md),
        ],
        if (recipe.notes case final notes? when notes.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: AppCard(
              color: c.mustardSoft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.recipes.notes, style: context.typo.section.copyWith(color: c.onMustardSoft)),
                  const Gap(AppSpacing.xs),
                  Text(notes, style: context.typo.body.copyWith(color: c.onMustardSoft)),
                ],
              ),
            ),
          ),
          const SliverGap(AppSpacing.md),
        ],
        if (_ratings(detail, household) case final ratings when ratings.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.sm,
              children: [
                for (final (member, rating) in ratings)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PersonAvatar(
                        tone: household?.toneOf(member) ?? member.tone,
                        initial: member.initial,
                        size: AppSizes.avatarSmall,
                      ),
                      const Gap(AppSpacing.xs),
                      Text(
                        t.recipes.rating(name: member.name, rating: rating),
                        style: context.typo.secondary,
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SliverGap(AppSpacing.lg),
        ],
        SliverToBoxAdapter(
          child: AppButton(
            label: t.recipes.cook,
            icon: AppIcons.chefHat,
            expand: true,
            onPressed: () => onCook(servings.value),
          ),
        ),
      ],
    );
  }

  List<(Member, int)> _ratings(RecipeDetail detail, HouseholdState? household) => [
    for (final MapEntry(:key, :value) in detail.ratings.entries)
      if (household?.memberById(key) case final member?) (member, value),
  ];
}
