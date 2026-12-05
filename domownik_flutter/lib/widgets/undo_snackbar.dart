// Used by the tab shell and the features (HANDOFF steps 4+). Remove this line once something imports it.
// ignore_for_file: unused-files, unused-code
import "dart:async";

import "package:flutter/widgets.dart";
import "package:flutter_animate/flutter_animate.dart";

import "../config/motion_config.dart";
import "../config/spacing_config.dart";
import "../i18n/strings.g.dart";
import "../theme/theme_context.dart";
import "app_shapes.dart";
import "pressable.dart";

/// Snackbar after a deletion or other undoable change, replacing "Are you sure?" dialogs
/// (docs/design/components/UndoSnackbar.md).
class UndoSnackbar extends StatelessWidget {
  const UndoSnackbar({required this.message, required this.onUndo, super.key});

  final String message;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final onUndo = this.onUndo;
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: AppShapes.rounded(AppRadius.md),
          color: c.inverse,
          shadows: context.sheetShadow,
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.lg, right: AppSpacing.xs),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.row),
            child: Row(
              children: [
                Expanded(
                  child: Text(message, style: context.typo.body.copyWith(color: c.onInverse)),
                ),
                if (onUndo != null)
                  Pressable(
                    onTap: onUndo,
                    shape: AppShapes.pill,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: AppSizes.tap, minWidth: AppSizes.tap),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                        child: Center(
                          child: Text(
                            context.t.common.undo,
                            style: context.typo.button.copyWith(color: c.inverseAction),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

OverlayEntry? _current;
Timer? _timer;

/// Shows an [UndoSnackbar] above the tab bar for 5 s, replacing the previous one.
void showUndoSnackbar(BuildContext context, {required String message, VoidCallback? onUndo}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  final reduceMotion = context.reduceMotion;
  hideUndoSnackbar();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) {
      final bottom = MediaQuery.paddingOf(context).bottom + AppSizes.tabBar + AppSpacing.md;
      final bar = UndoSnackbar(
        message: message,
        onUndo: onUndo == null
            ? null
            : () {
                hideUndoSnackbar();
                onUndo();
              },
      );
      return Positioned(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        bottom: bottom,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.contentMax),
            child: GestureDetector(
              onVerticalDragEnd: (details) {
                if ((details.primaryVelocity ?? 0) > 0) hideUndoSnackbar();
              },
              child: reduceMotion
                  ? bar
                  : bar.animate().slideY(begin: 1, duration: MotionConfig.enter).fadeIn(duration: MotionConfig.enter),
            ),
          ),
        ),
      );
    },
  );
  _current = entry;
  overlay.insert(entry);
  _timer = Timer(MotionConfig.undoVisible, hideUndoSnackbar);
}

void hideUndoSnackbar() {
  _timer?.cancel();
  _timer = null;
  _current?.remove();
  _current = null;
}
