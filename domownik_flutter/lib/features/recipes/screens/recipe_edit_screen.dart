import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../core/text_scanner.dart";
import "../../../hooks/use_ai_review.dart";
import "../../../hooks/use_async_action.dart";
import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_photo_on_open.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/ai_field.dart";
import "../../../models/pending_attachment.dart";
import "../../../models/scanned_photo.dart";
import "../../../providers/attachments_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/ai_review.dart";
import "../../../utils/format_quantity.dart";
import "../../../utils/review_field.dart";
import "../../../widgets/ai_review_card.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_text_field.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../../../widgets/record_attachments.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/recipe_detail_provider.dart";
import "../api/recipe_importer.dart";
import "../api/recipes_repository.dart";
import "../models/recipe_detail.dart";
import "../models/recipe_form.dart";
import "../utils/parse_recipe_text.dart";
import "../utils/recipe_photo_text.dart";
import "../utils/recipe_review.dart";
import "../utils/split_tags.dart";
import "../utils/web_recipe_form.dart";

/// Manual recipe form; [id] null adds a new recipe. Ingredients and steps are typed one per line.
class RecipeEditScreen extends ConsumerWidget {
  const RecipeEditScreen({
    required this.id,
    required this.onSaved,
    required this.onCancel,
    required this.onDeleted,
    this.importUrl,
    this.scanOnOpen = false,
    super.key,
  });

  final UuidValue? id;

  /// A new recipe read from a photo (the camera button).
  final bool scanOnOpen;

  /// A new recipe read from this web page right away (a link shared to the app).
  final String? importUrl;
  final ValueChanged<UuidValue> onSaved;
  final VoidCallback onCancel;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    if (id == null) {
      return _RecipeEditForm(
        detail: null,
        importUrl: importUrl,
        scanOnOpen: scanOnOpen,
        onSaved: onSaved,
        onCancel: onCancel,
        onDeleted: onDeleted,
      );
    }
    final t = context.t;
    final back = AppIconButton(icon: AppIcons.x, tooltip: t.common.cancel, onPressed: onCancel);
    return switch (ref.watch(recipeDetailProvider(id))) {
      AsyncData(value: final detail?) => _RecipeEditForm(
        key: ValueKey(id),
        detail: detail,
        importUrl: null,
        scanOnOpen: false,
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
    required this.importUrl,
    required this.scanOnOpen,
    required this.onSaved,
    required this.onCancel,
    required this.onDeleted,
    super.key,
  });

  final RecipeDetail? detail;
  final String? importUrl;
  final bool scanOnOpen;
  final ValueChanged<UuidValue> onSaved;
  final VoidCallback onCancel;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.recipes.edit;
    final detail = this.detail;
    final form = RecipeFormForm(useFormGroup(() => RecipeFormForm.formElements(_initial(detail))), null, null);
    final pending = useState<List<PendingAttachment>>([]);
    final action = useAsyncAction();
    final repository = ref.watch(recipesRepositoryProvider.notifier);
    final link = useTextEditingController(text: importUrl);
    final importing = useAsyncAction();

    Future<void> import() => importing.run(() async {
      final recipe = await ref.read(recipeImporterProvider.notifier).fromUrl(link.text);
      form.updateValue(webRecipeForm(recipe, form.model));
    });

    final scanner = ref.watch(textScannerProvider);
    final review = useAiReview(ref);
    void applyPhoto(ScannedPhoto scan) {
      pending.value = [...pending.value, scan.file];
      final photo = parseRecipePhoto(scan.text);
      final before = form.model;
      form.updateValue(
        before.copyWith(
          title: photo.title ?? before.title,
          servings: photo.servings?.toString() ?? before.servings,
          minutes: photo.minutes?.toString() ?? before.minutes,
          ingredients: photo.ingredients,
          steps: photo.steps,
        ),
      );
      final lines = context.t.common.ai.lines;
      review.start((reviewer) async {
        final ai = await reviewRecipePhoto(reviewer, scan, photo);
        if (ai == null) return null;
        String count(String text) => lines(n: text.split("\n").length);
        AiField text(String key, String label, String? rules, String? found, FormControl<String> control) =>
            reviewField<String>(
              key: key,
              label: label,
              rules: filledText(rules),
              ai: filledText(found),
              show: key == "title" ? (value) => value : count,
              put: (value) => control.value = value ?? "",
              current: () => filledText(control.value),
              same: sameText,
              close: closeText,
            );
        AiField number(
          String key,
          String label,
          int? rules,
          int? found,
          String fallback,
          FormControl<String> control,
        ) => reviewField<int>(
          key: key,
          label: label,
          rules: rules,
          ai: found,
          show: (value) => "$value",
          put: (value) => control.value = value?.toString() ?? fallback,
          current: () {
            final now = control.value?.trim() ?? "";
            return rules == null && now == fallback.trim() ? null : int.tryParse(now);
          },
        );
        return [
          text("title", t.titleLabel, photo.title, ai.title, form.titleControl),
          number("servings", t.servingsLabel, photo.servings, ai.servings, before.servings, form.servingsControl),
          number("minutes", t.minutesLabel, photo.minutes, ai.minutes, before.minutes, form.minutesControl),
          text("ingredients", t.aiIngredients, photo.ingredients, ai.ingredients, form.ingredientsControl),
          text("steps", t.aiSteps, photo.steps, ai.steps, form.stepsControl),
        ];
      });
    }

    Future<void> scanPhoto() async {
      final scan = await scanner.scan(ScanSource.camera);
      if (scan != null && context.mounted) applyPhoto(scan);
    }

    usePhotoOnOpen(ref, enabled: scanOnOpen, onPhoto: applyPhoto);

    useEffect(() {
      // After the first frame: starting the action marks the screen busy.
      if (importUrl != null) unawaited(Future.microtask(import));
      return null;
    }, const <Object?>[]);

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
        final savedId = id;
        if (savedId != null) {
          await ref
              .read(attachmentWriterProvider.notifier)
              .addPending(kind: AttachmentOwner.recipe, ownerId: savedId, pending: pending.value);
        }
      });
      if (ok && id != null) onSaved(id!);
    }

    Future<void> delete(RecipeDetail detail) async {
      final messages = context.t;
      var files = const <Attachment>[];
      if (!await action.run(() async => files = await repository.delete(detail))) return;
      onDeleted();
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: messages.common.deleted(name: detail.recipe.title),
        onUndo: () => unawaited(repository.restore(detail, files)),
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
      trailing: [
        if (detail == null && scanner.isSupported)
          AppIconButton(icon: AppIcons.camera, tooltip: t.photo, onPressed: () => unawaited(scanPhoto())),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: ReactiveForm(
            formGroup: form.form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AiReviewCard(
                  running: review.running,
                  fields: review.fields,
                  usingAi: review.usingAi,
                  onPick: review.pick,
                ),
                if (detail == null)
                  _ImportCard(
                    link: link,
                    busy: importing.busy,
                    error: importing.error,
                    onImport: () => unawaited(import()),
                  ),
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
                RecordAttachments(
                  kind: AttachmentOwner.recipe,
                  ownerId: detail?.recipe.id,
                  pending: pending.value,
                  onAddPending: (file) => pending.value = [...pending.value, file],
                  onRemovePending: (file) => pending.value = [...pending.value]..remove(file),
                ),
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

/// A link to a recipe on the web and a button that fills the form from it.
class _ImportCard extends StatelessWidget {
  const _ImportCard({required this.link, required this.busy, required this.error, required this.onImport});

  final TextEditingController link;
  final bool busy;
  final Object? error;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final t = context.t.recipes.edit.import;
    final error = this.error;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.title, style: context.typo.section),
            const Gap(AppSpacing.sm),
            AppTextField(
              controller: link,
              hint: t.hint,
              keyboardType: TextInputType.url,
              textCapitalization: TextCapitalization.none,
              textInputAction: TextInputAction.go,
              onSubmitted: (_) => onImport(),
            ),
            if (error != null) ...[
              const Gap(AppSpacing.sm),
              Text(switch (error) {
                WebFetchException(reason: WebFetchError.invalidUrl) => t.invalidUrl,
                WebFetchException(reason: WebFetchError.notFound) => t.notFound,
                WebFetchException(reason: WebFetchError.unreachable) => t.unreachable,
                _ => t.offline,
              }, style: context.typo.secondary.copyWith(color: context.appColors.danger)),
            ],
            const Gap(AppSpacing.sm),
            AppButton(
              label: t.button,
              icon: AppIcons.link,
              variant: AppButtonVariant.soft,
              onPressed: busy ? null : onImport,
            ),
          ],
        ),
      ),
    );
  }
}
