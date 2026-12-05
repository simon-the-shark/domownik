import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_async_action.dart";
import "../../../hooks/use_form_group.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../utils/format_quantity.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/recipe_detail_provider.dart";
import "../api/recipes_repository.dart";
import "../models/recipe_detail.dart";
import "../models/recipe_form.dart";
import "../utils/parse_recipe_text.dart";
import "../utils/split_tags.dart";

/// Manual recipe form; [id] null adds a new recipe. Ingredients and steps are typed one per line.
class RecipeEditScreen extends ConsumerWidget {
  const RecipeEditScreen({
    required this.id,
    required this.onSaved,
    required this.onCancel,
    required this.onDeleted,
    super.key,
  });

  final UuidValue? id;
  final ValueChanged<UuidValue> onSaved;
  final VoidCallback onCancel;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    if (id == null) return _RecipeEditForm(detail: null, onSaved: onSaved, onCancel: onCancel, onDeleted: onDeleted);
    final t = context.t;
    final back = AppIconButton(icon: AppIcons.x, tooltip: t.common.cancel, onPressed: onCancel);
    return switch (ref.watch(recipeDetailProvider(id))) {
      AsyncData(value: final detail?) => _RecipeEditForm(
        key: ValueKey(id),
        detail: detail,
        onSaved: onSaved,
        onCancel: onCancel,
        onDeleted: onDeleted,
      ),
      AsyncData() => AppScreen(
        title: t.recipes.edit.editTitle,
        leading: back,
        slivers: [
          SliverToBoxAdapter(
            child: EmptyState(message: t.recipes.notFound, icon: AppIcons.cookingPot),
          ),
        ],
      ),
      AsyncError(:final error, :final stackTrace) => AppScreen(
        title: t.recipes.edit.editTitle,
        leading: back,
        slivers: [SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace))],
      ),
      _ => AppScreen(title: t.recipes.edit.editTitle, leading: back, slivers: const []),
    };
  }
}

class _RecipeEditForm extends HookConsumerWidget {
  const _RecipeEditForm({
    required this.detail,
    required this.onSaved,
    required this.onCancel,
    required this.onDeleted,
    super.key,
  });

  final RecipeDetail? detail;
  final ValueChanged<UuidValue> onSaved;
  final VoidCallback onCancel;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.recipes.edit;
    final detail = this.detail;
    final form = RecipeFormForm(useFormGroup(() => RecipeFormForm.formElements(_initial(detail))), null, null);
    final action = useAsyncAction();
    final repository = ref.read(recipesRepositoryProvider.notifier);

    Future<void> save() async {
      if (!form.form.valid) {
        form.form.markAllAsTouched();
        return;
      }
      final model = form.model;
      String? optional(String value) => value.trim().isEmpty ? null : value.trim();
      UuidValue? id;
      final ok = await action.run(() async {
        id = await repository.save((
          title: model.title,
          servings: int.parse(model.servings.trim()),
          totalMinutes: int.tryParse(model.minutes.trim()),
          source: optional(model.source),
          sourceUrl: optional(model.sourceUrl),
          tags: joinTags(model.tags.split(",")),
          notes: optional(model.notes),
          ingredients: parseIngredients(model.ingredients),
          steps: parseSteps(model.steps),
        ), existing: detail?.recipe);
      });
      if (ok && id != null) onSaved(id!);
    }

    Future<void> delete(RecipeDetail detail) async {
      final messages = context.t;
      if (!await action.run(() => repository.delete(detail))) return;
      onDeleted();
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: messages.common.deleted(name: detail.recipe.title),
        onUndo: () => unawaited(repository.restore(detail)),
      );
    }

    Widget field(FormControl<String> control, String label, {String? hint, int? lines, TextInputType? keyboard}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: ReactiveAppTextField<String>(
            formControl: control,
            label: label,
            hint: hint,
            maxLines: lines,
            minLines: lines == null ? null : 3,
            keyboardType: keyboard ?? (lines == null ? null : TextInputType.multiline),
          ),
        );

    return AppScreen(
      title: detail == null ? t.newTitle : t.editTitle,
      leading: AppIconButton(icon: AppIcons.x, tooltip: context.t.common.cancel, onPressed: onCancel),
      slivers: [
        SliverToBoxAdapter(
          child: ReactiveForm(
            formGroup: form.form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                field(form.titleControl, t.titleLabel, hint: t.titleHint),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: field(form.servingsControl, t.servingsLabel, keyboard: TextInputType.number)),
                    const Gap(AppSpacing.md),
                    Expanded(child: field(form.minutesControl, t.minutesLabel, keyboard: TextInputType.number)),
                  ],
                ),
                field(form.ingredientsControl, t.ingredientsLabel, hint: t.ingredientsHint, lines: 12),
                field(form.stepsControl, t.stepsLabel, hint: t.stepsHint, lines: 12),
                field(form.tagsControl, t.tagsLabel, hint: t.tagsHint),
                field(form.sourceControl, t.sourceLabel, hint: t.sourceHint),
                field(form.sourceUrlControl, t.sourceUrlLabel, keyboard: TextInputType.url),
                field(form.notesControl, t.notesLabel, hint: t.notesHint, lines: 4),
                const Gap(AppSpacing.sm),
                AppButton(
                  label: context.t.common.save,
                  expand: true,
                  onPressed: action.busy ? null : () => unawaited(save()),
                ),
                if (detail != null) ...[
                  const Gap(AppSpacing.sm),
                  AppButton(
                    label: t.deleteRecipe,
                    icon: AppIcons.trash,
                    variant: AppButtonVariant.text,
                    expand: true,
                    onPressed: action.busy ? null : () => unawaited(delete(detail)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  static RecipeForm _initial(RecipeDetail? detail) {
    if (detail == null) return const RecipeForm();
    final recipe = detail.recipe;
    return RecipeForm(
      title: recipe.title,
      servings: "${recipe.servings}",
      minutes: recipe.totalMinutes == null ? "" : "${recipe.totalMinutes}",
      source: recipe.source ?? "",
      sourceUrl: recipe.sourceUrl ?? "",
      tags: recipe.tags,
      notes: recipe.notes ?? "",
      ingredients: ingredientsToText([
        for (final item in detail.ingredients)
          (name: item.name, quantity: item.quantity, unit: item.unit, section: item.section),
      ], formatQuantity),
      steps: detail.steps.map((step) => step.text).join("\n"),
    );
  }
}
