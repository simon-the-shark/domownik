import "dart:async";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/motion_config.dart";
import "../../../config/recipes_config.dart";
import "../../../config/spacing_config.dart";
import "../../../core/haptics.dart";
import "../../../core/notifications.dart";
import "../../../hooks/use_keep_screen_on.dart";
import "../../../hooks/use_save.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/format_quantity.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/section_label.dart";
import "../api/recipe_detail_provider.dart";
import "../api/recipes_repository.dart";
import "../hooks/use_countdown.dart";
import "../models/recipe_detail.dart";
import "../utils/parse_recipe_text.dart";
import "../widgets/rating_sheet.dart";

/// Cooking mode: ingredients first, then one large step per page, a timer when the step mentions minutes, and
/// "done, rate it" at the end.
class CookingScreen extends ConsumerWidget {
  const CookingScreen({required this.id, required this.servings, required this.onClose, super.key});

  final UuidValue id;

  /// Servings chosen on the recipe card; null = as written.
  final int? servings;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final close = AppIconButton(icon: AppIcons.x, tooltip: context.t.common.close, onPressed: onClose);
    final c = context.appColors;
    return ColoredBox(
      color: c.bg,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: RecipesConfig.cookingMaxWidth),
            child: switch (ref.watch(recipeDetailProvider(id))) {
              AsyncData(value: final detail?) => _Cooking(
                detail: detail,
                servings: servings,
                close: close,
                onDone: onClose,
              ),
              AsyncData() || AsyncError() => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: close),
                  EmptyState(message: context.t.recipes.notFound, icon: AppIcons.cookingPot),
                ],
              ),
              _ => const SizedBox.shrink(),
            },
          ),
        ),
      ),
    );
  }
}

typedef _Page = ({String label, Duration? timer, Widget child});

class _Cooking extends HookConsumerWidget {
  const _Cooking({required this.detail, required this.servings, required this.close, required this.onDone});

  final RecipeDetail detail;
  final int? servings;
  final Widget close;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.recipes;
    final recipe = detail.recipe;
    final servings = this.servings ?? recipe.servings;
    final scale = servings / recipe.servings;
    final steps = detail.steps;
    final notes = recipe.notes?.trim() ?? "";
    final pages = <_Page>[
      if (detail.ingredients.isNotEmpty)
        (
          label: "${t.ingredients} · ${t.servings(n: servings)}",
          timer: null,
          child: ListView(
            children: [
              for (final MapEntry(key: section, value: items) in detail.ingredientsBySection.entries) ...[
                if (section != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.sm),
                    child: SectionLabel(section),
                  ),
                for (final item in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _IngredientLine(item: item, scale: scale),
                  ),
              ],
            ],
          ),
        ),
      for (final (index, step) in steps.indexed)
        (
          label: "${t.cooking.stepOf(current: index + 1, total: steps.length)} · ${t.servings(n: servings)}",
          timer: findTimer(step.text),
          child: SingleChildScrollView(child: Text(step.text, style: context.typo.cookingStep)),
        ),
      // Without steps the notes are what there is to cook from.
      if (steps.isEmpty && notes.isNotEmpty)
        (
          label: t.notes,
          timer: null,
          child: SingleChildScrollView(child: Text(notes, style: context.typo.cookingStep)),
        ),
    ];
    if (pages.isEmpty) {
      pages.add((
        label: t.servings(n: servings),
        timer: null,
        child: EmptyState(message: t.cooking.empty, icon: AppIcons.cookingPot),
      ));
    }
    final controller = usePageController();
    final page = useState(0);
    final notifications = ref.watch(appNotificationsProvider);
    final timerTitle = t.cooking.timerDone;
    final countdown = useCountdown(
      onDone: () {
        AppHaptics.alert();
        unawaited(notifications.ringTimer(title: timerTitle, body: recipe.title));
      },
    );
    void startTimer(Duration duration) {
      countdown.start(duration);
      unawaited(notifications.planTimer(at: clock.now().add(duration), title: timerTitle, body: recipe.title));
    }

    void stopTimer() {
      countdown.stop();
      unawaited(notifications.cancelTimer());
    }

    useEffect(
      () =>
          () => unawaited(notifications.cancelTimer()),
      [notifications],
    );
    useKeepScreenOn();
    final current = pages[page.value.clamp(0, pages.length - 1)];
    final timer = current.timer;

    void go(int index) {
      final duration = context.reduceMotion ? Duration.zero : MotionConfig.page;
      if (duration == Duration.zero) {
        controller.jumpToPage(index);
      } else {
        controller.animateToPage(index, duration: duration, curve: MotionConfig.curve);
      }
    }

    final finish = useSave(() async {
      final rating = await showAppSheet<int?>(
        context,
        title: t.cooking.rateTitle,
        builder: (sheet) => RatingSheet(onSave: (value) => Navigator.of(sheet).pop(value ?? 0)),
      );
      if (rating == null) return;
      await ref.read(recipesRepositoryProvider.notifier).logCooked(recipe.id!, rating: rating == 0 ? null : rating);
      if (context.mounted) onDone();
    });

    final left = countdown.left;
    return CallbackShortcuts(
      bindings: {
        if (page.value > 0) const SingleActivator(LogicalKeyboardKey.arrowLeft): () => go(page.value - 1),
        if (page.value < pages.length - 1)
          const SingleActivator(LogicalKeyboardKey.arrowRight): () => go(page.value + 1),
      },
      child: Focus(
        autofocus: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Gap(AppSpacing.md),
              Row(
                children: [
                  close,
                  const Gap(AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(recipe.title, style: context.typo.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(current.label, style: context.typo.secondary),
                      ],
                    ),
                  ),
                ],
              ),
              const Gap(AppSpacing.lg),
              Expanded(
                child: PageView(
                  controller: controller,
                  onPageChanged: (index) {
                    // A running timer goes on while the next steps are read.
                    if (countdown.left == Duration.zero) stopTimer();
                    page.value = index;
                  },
                  children: [for (final entry in pages) entry.child],
                ),
              ),
              if (left ?? timer case final shown?) ...[
                AppButton(
                  label: switch (left) {
                    null => "${t.cooking.startTimer} · ${_clock(shown)}",
                    Duration.zero => t.cooking.timerDone,
                    final left => "${_clock(left)} · ${t.cooking.stopTimer}",
                  },
                  icon: AppIcons.timer,
                  variant: AppButtonVariant.soft,
                  expand: true,
                  onPressed: left == null ? () => startTimer(shown) : stopTimer,
                ),
                const Gap(AppSpacing.sm),
              ],
              Row(
                children: [
                  if (page.value > 0) ...[
                    Expanded(
                      child: AppButton(
                        label: t.cooking.previous,
                        variant: AppButtonVariant.outlined,
                        onPressed: () => go(page.value - 1),
                      ),
                    ),
                    const Gap(AppSpacing.sm),
                  ],
                  Expanded(
                    flex: 2,
                    child: page.value < pages.length - 1
                        ? AppButton(label: t.cooking.next, onPressed: () => go(page.value + 1))
                        : AppButton(label: t.cooking.finish, onPressed: finish),
                  ),
                ],
              ),
              const Gap(AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  static String _clock(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = (duration.inSeconds % Duration.secondsPerMinute).toString().padLeft(2, "0");
    return "$minutes:$seconds";
  }
}

class _IngredientLine extends StatelessWidget {
  const _IngredientLine({required this.item, required this.scale});

  final Ingredient item;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final quantity = item.quantity;
    final amount = formatQuantity(quantity == null ? null : quantity * scale, item.unit);
    return Text.rich(
      TextSpan(
        children: [
          if (amount.isNotEmpty)
            TextSpan(
              text: "$amount ",
              style: context.typo.cookingStep.copyWith(color: context.appColors.clay),
            ),
          TextSpan(text: item.name),
        ],
      ),
      style: context.typo.cookingStep,
    );
  }
}
