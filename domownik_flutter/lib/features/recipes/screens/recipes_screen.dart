import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_text_field.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/error_view.dart";
import "../api/ingredient_index_provider.dart";
import "../api/recipes_repository.dart";
import "../utils/filter_recipes.dart";
import "../utils/split_tags.dart";
import "../widgets/recipe_tile.dart";
import "recipes_screen_fixtures.dart";

/// The recipe base: search by name, ingredient or tag, tag and favourite filters.
class RecipesScreen extends HookConsumerWidget {
  const RecipesScreen({required this.onOpen, required this.onAdd, required this.onBack, super.key});

  final ValueChanged<UuidValue> onOpen;
  final VoidCallback onAdd;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final search = useTextEditingController();
    final query = useValueListenable(search).text;
    final tag = useState<String?>(null);
    final favoritesOnly = useState(false);
    final ingredients = ref.watch(ingredientIndexProvider).value ?? const IMapConst<UuidValue, String>({});
    final recipes = ref.watch(recipesRepositoryProvider);
    final allTags = (recipes.value ?? const IListConst<Recipe>([]))
        .expand((recipe) => splitTags(recipe.tags))
        .toISet()
        .toIList()
        .sort();

    return AppScreen(
      title: t.recipes.title,
      leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: t.common.back, onPressed: onBack),
      trailing: [AppIconButton(icon: AppIcons.plus, tooltip: t.recipes.add, onPressed: onAdd)],
      slivers: [
        SliverToBoxAdapter(
          child: AppTextField(
            controller: search,
            hint: t.recipes.searchHint,
            textInputAction: TextInputAction.search,
            textCapitalization: TextCapitalization.none,
          ),
        ),
        const SliverGap(AppSpacing.md),
        SliverToBoxAdapter(
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppChip(
                label: t.recipes.favorites,
                icon: AppIcons.heart,
                selected: favoritesOnly.value,
                onTap: () => favoritesOnly.value = !favoritesOnly.value,
              ),
              for (final name in allTags)
                AppChip(
                  label: name,
                  selected: tag.value == name,
                  onTap: () => tag.value = tag.value == name ? null : name,
                ),
            ],
          ),
        ),
        const SliverGap(AppSpacing.lg),
        ...switch (recipes) {
          AsyncError(:final error, :final stackTrace) => [
            SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace)),
          ],
          AsyncData(:final value) when value.isEmpty => [
            SliverToBoxAdapter(
              child: EmptyState(
                message: t.recipes.empty,
                icon: AppIcons.cookingPot,
                actionLabel: t.recipes.add,
                onAction: onAdd,
              ),
            ),
          ],
          AsyncData(:final value) => _list(
            context,
            filterRecipes(
              value,
              ingredients: ingredients,
              query: query,
              tag: tag.value,
              favoritesOnly: favoritesOnly.value,
            ),
          ),
          _ => [
            SliverToBoxAdapter(
              child: Skeletonizer(child: Column(children: _tiles(recipesScreenFixture))),
            ),
          ],
        },
      ],
    );
  }

  List<Widget> _list(BuildContext context, IList<Recipe> recipes) => recipes.isEmpty
      ? [
          SliverToBoxAdapter(
            child: EmptyState(message: context.t.recipes.noResults, icon: AppIcons.magnifyingGlass),
          ),
        ]
      : [SliverList.list(children: _tiles(recipes))];

  List<Widget> _tiles(Iterable<Recipe> recipes) => [
    for (final recipe in recipes)
      Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: RecipeTile(recipe: recipe, onTap: () => onOpen(recipe.id!)),
      ),
  ];
}
