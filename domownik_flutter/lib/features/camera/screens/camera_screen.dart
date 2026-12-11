import "dart:async";

import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../core/text_scanner.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/photo_kind.dart";
import "../../../providers/pending_photo_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/classify_photo_text.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/empty_state.dart";

/// One camera for everything: takes a photo, reads its text and sends it to the right form (a receipt, a medicine
/// box, a document with a deadline, a recipe), where the photo is attached to the new record. When the text doesn't
/// tell, asks what it is.
class CameraScreen extends HookConsumerWidget {
  const CameraScreen({required this.onKind, required this.onCancel, super.key});

  /// The photo (its text and the file) waits in `pendingPhotoProvider` for the form opened for [PhotoKind], which
  /// fills itself from the text and attaches the photo.
  final ValueChanged<PhotoKind> onKind;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.camera;
    final scanner = ref.watch(textScannerProvider);
    final asking = useState(!scanner.isSupported);

    Future<void> take() async {
      asking.value = false;
      final photo = await scanner.scan(ScanSource.camera);
      if (!context.mounted) return;
      if (photo == null) return onCancel();
      ref.read(pendingPhotoProvider.notifier).put(photo);
      final kind = classifyPhotoText(photo.text);
      if (kind == null) {
        asking.value = true;
      } else {
        onKind(kind);
      }
    }

    useEffect(() {
      if (scanner.isSupported) WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(take()));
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
                        onPressed: () => onKind(kind),
                      ),
                      const Gap(AppSpacing.sm),
                    ],
                    if (scanner.isSupported)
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
