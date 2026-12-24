import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../core/photo_taker.dart";
import "../../../hooks/use_async_action.dart";
import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_photo_on_open.dart";
import "../../../hooks/use_photo_reading.dart";
import "../../../hooks/use_save.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/pending_attachment.dart";
import "../../../models/photo_field.dart";
import "../../../providers/attachments_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/blank_to_null.dart";
import "../../../utils/validate_form.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_text_field.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/photo_reading_card.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../../../widgets/record_attachments.dart";
import "../../../widgets/sliver_error_view.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/recipe_detail_provider.dart";
import "../api/recipe_importer.dart";
import "../api/recipes_repository.dart";
import "../models/recipe_detail.dart";
import "../models/recipe_form.dart";
import "../utils/parse_recipe_text.dart";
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
        slivers: [SliverErrorView(error, stackTrace: stackTrace)],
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
    // What the form was filled from. [detail] may already have the other person's changes, which this form never saw.
    final before = useMemoized(() => detail);
    final pending = useState<List<PendingAttachment>>([]);
    final repository = ref.watch(recipesRepositoryProvider.notifier);
    final link = useTextEditingController(text: importUrl);
    final importing = useAsyncAction();

    final importedPicture = useRef<PendingAttachment?>(null);
    // The form is ready without it; the picture of another link takes the place of the one before.
    Future<void> importPicture(String? url) async {
      final picture = url == null ? null : await ref.read(recipeImporterProvider.notifier).picture(url);
      if (!context.mounted) return;
      pending.value = [
        for (final file in pending.value)
          if (file != importedPicture.value) file,
        ?picture,
      ];
      importedPicture.value = picture;
    }

    Future<void> import() => importing.run(() async {
      final recipe = await ref.read(recipeImporterProvider.notifier).fromUrl(link.text);
      form.updateValue(webRecipeForm(recipe, form.model));
      unawaited(importPicture(recipe.imageUrl));
    });

    final camera = ref.watch(photoTakerProvider);
    final photo = usePhotoReading(ref);
    void applyPhoto(PendingAttachment file) {
      pending.value = [...pending.value, file];
      PhotoField<RecipeReading> field(
        String label,
        FormControl<String> control,
        String? Function(RecipeReading recipe) read,
      ) => (
        label: label,
        current: () => control.value,
        fill: (recipe) {
          final value = read(recipe) ?? "";
          if (value.isEmpty) return false;
          control.value = value;
          return true;
        },
      );
      photo.start<RecipeReading>(
        read: (assistant) => assistant.recipe(file),
        fields: [
          field(t.titleLabel, form.titleControl, (recipe) => recipe.name),
          field(t.servingsLabel, form.servingsControl, (recipe) => recipe.servings?.toString()),
          field(t.minutesLabel, form.minutesControl, (recipe) => recipe.minutes?.toString()),
          field(t.ingredientsShort, form.ingredientsControl, (recipe) => recipe.ingredients.join("\n")),
          field(t.stepsShort, form.stepsControl, (recipe) => recipe.steps.join("\n")),
        ],
      );
    }

    Future<void> scanPhoto() async {
      final file = await camera.take();
      if (file != null && context.mounted) applyPhoto(file);
    }

    usePhotoOnOpen(ref, enabled: scanOnOpen, onPhoto: applyPhoto);

    useEffect(() {
      // After the first frame: starting the action marks the screen busy.
      if (importUrl != null) unawaited(Future.microtask(import));
      return null;
    }, const <Object?>[]);

    final save = useSave(() async {
      if (!validateForm(form.form)) return;
      final model = form.model;
      final id = await repository.save((
        title: model.title,
        servings: int.parse(model.servings.trim()),
        totalMinutes: int.tryParse(model.minutes.trim()),
        source: model.source.blankToNull,
        sourceUrl: model.sourceUrl.blankToNull,
        tags: joinTags(model.tags.split(",")),
        notes: model.notes.blankToNull,
        ingredients: parseIngredients(model.ingredients),
        steps: parseSteps(model.steps),
      ), existing: before);
      await ref
          .read(attachmentWriterProvider.notifier)
          .addPending(kind: AttachmentOwner.recipe, ownerId: id, pending: pending.value);
      onSaved(id);
    });

    final delete = useSave(() async {
      if (detail == null) return;
      final message = context.t.common.deleted(name: detail.recipe.title);
      final files = await repository.delete(detail);
      onDeleted();
      if (!context.mounted) return;
      showUndoSnackbar(context, message: message, onUndo: () => unawaited(repository.restore(detail, files)));
    });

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
        if (detail == null && camera.isSupported)
          AppIconButton(icon: AppIcons.camera, tooltip: t.photo, onPressed: () => unawaited(scanPhoto())),
      ],
      footer: AppButton(label: context.t.common.save, expand: true, onPressed: save),
      slivers: [
        SliverToBoxAdapter(
          child: ReactiveForm(
            formGroup: form.form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PhotoReadingCard(reading: photo.state, onRetry: photo.retry),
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
                if (detail != null) ...[
                  const Gap(AppSpacing.sm),
                  AppButton(
                    label: t.deleteRecipe,
                    icon: AppIcons.trash,
                    variant: AppButtonVariant.text,
                    expand: true,
                    onPressed: delete,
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
      ]),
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
