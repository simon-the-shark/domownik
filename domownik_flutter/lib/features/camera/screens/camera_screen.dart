import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../core/logger.dart";
import "../../../core/photo_taker.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/pending_attachment.dart";
import "../../../providers/assistant_provider.dart";
import "../../../providers/pending_photo_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/empty_state.dart";

/// One camera for everything: takes a photo and opens the right form (a receipt, a medicine box, a document with a
/// deadline, a recipe), where the photo is attached and fills the fields. The assistant on the server tells what the
/// photo shows; the person can pick it right away, and does when the assistant doesn't know or can't be reached.
class CameraScreen extends HookConsumerWidget {
  const CameraScreen({required this.onKind, required this.onCancel, super.key});

  /// Called once; the photo waits in `pendingPhotoProvider` for the form opened for [PhotoKind].
  final ValueChanged<PhotoKind> onKind;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.camera;
    final camera = ref.watch(photoTakerProvider);
    final asking = useState(!camera.isSupported);
    // Watched so the assistant is ready (or known to be off) by the time the photo is taken.
    ref.watch(assistantProvider);
    final guessing = useState(false);
    final photo = useRef(0);
    final taken = useRef(false);
    final picked = useRef(false);

    void pick(PhotoKind kind) {
      if (picked.value) return;
      picked.value = true;
      onKind(kind);
    }

    Future<void> guess(PendingAttachment file) async {
      final id = ++photo.value;
      guessing.value = true;
      PhotoKind? kind;
      try {
        final assistant = await ref.read(assistantProvider.future);
        kind = await assistant?.photoKind(file);
      } on Exception catch (e, stackTrace) {
        // The buttons are there anyway.
        appLogger.warning("The assistant could not sort a photo", e, stackTrace);
      }
      if (!context.mounted || id != photo.value) return;
      guessing.value = false;
      if (kind != null) pick(kind);
    }

    Future<void> take() async {
      // The guess about the previous photo no longer counts.
      photo.value++;
      asking.value = false;
      guessing.value = false;
      final file = await camera.take();
      if (!context.mounted) return;
      if (file == null) {
        // Gave up on another photo: the one before still waits for its form.
        if (!taken.value) return onCancel();
        asking.value = true;
        return;
      }
      taken.value = true;
      ref.read(pendingPhotoProvider.notifier).put(file);
      asking.value = true;
      await guess(file);
    }

    useEffect(() {
      if (camera.isSupported) WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(take()));
      return null;
    }, const []);

    return AppScreen(
      title: t.title,
      leading: AppIconButton(icon: AppIcons.x, tooltip: context.t.common.cancel, onPressed: onCancel),
      slivers: [
        SliverToBoxAdapter(
          child: asking.value
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(t.question, style: context.typo.section),
                    if (guessing.value) ...[const Gap(AppSpacing.xs), Text(t.guessing, style: context.typo.secondary)],
                    const Gap(AppSpacing.md),
                    for (final (kind, label, icon) in [
                      (PhotoKind.receipt, t.kinds.receipt, AppIcons.receipt),
                      (PhotoKind.medicine, t.kinds.medicine, AppIcons.firstAidKit),
                      (PhotoKind.document, t.kinds.document, AppIcons.shieldCheck),
                      (PhotoKind.recipe, t.kinds.recipe, AppIcons.cookingPot),
                    ]) ...[
                      AppButton(
                        label: label,
                        icon: icon,
                        variant: AppButtonVariant.soft,
                        expand: true,
                        onPressed: () => pick(kind),
                      ),
                      const Gap(AppSpacing.sm),
                    ],
                    if (camera.isSupported)
                      AppButton(
                        label: t.again,
                        icon: AppIcons.camera,
                        variant: AppButtonVariant.text,
                        expand: true,
                        onPressed: () => unawaited(take()),
                      ),
                  ],
                )
              : EmptyState(message: t.reading, icon: AppIcons.camera),
        ),
      ],
    );
  }
}
