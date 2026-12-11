import "dart:async";

import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../core/text_scanner.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/photo_kind.dart";
import "../../../providers/local_ai_provider.dart";
import "../../../providers/pending_photo_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/classify_photo_text.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/empty_state.dart";
import "../utils/photo_kind_review.dart";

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
    // Watched so the assistant is ready (or known to be off) by the time the photo is read.
    ref.watch(aiAssistantProvider);
    final aiRunning = useState(false);
    final aiGuess = useState<PhotoKind?>(null);
    final photo = useRef(0);

    Future<void> take() async {
      asking.value = false;
      aiGuess.value = null;
      final scan = await scanner.scan(ScanSource.camera);
      if (!context.mounted) return;
      if (scan == null) return onCancel();
      ref.read(pendingPhotoProvider.notifier).put(scan);
      final kind = classifyPhotoText(scan.text);
      if (kind != null) return onKind(kind);
      asking.value = true;
      // The rules can't tell: the buttons show at once, and the assistant's guess is marked when it comes.
      final reviewer = await ref.read(aiAssistantProvider.future);
      if (reviewer == null || !context.mounted) return;
      final id = ++photo.value;
      aiRunning.value = true;
      final guess = await reviewPhotoKind(reviewer, scan);
      if (!context.mounted || id != photo.value) return;
      aiRunning.value = false;
      aiGuess.value = guess;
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
                    if (aiRunning.value) ...[
                      const Gap(AppSpacing.xs),
                      Text(t.aiThinking, style: context.typo.secondary),
                    ],
                    const Gap(AppSpacing.md),
                    for (final (kind, label, icon) in _kinds(t, first: aiGuess.value)) ...[
                      AppButton(
                        label: kind == aiGuess.value ? "$label · ${t.aiGuess}" : label,
                        icon: kind == aiGuess.value ? AppIcons.sparkle : icon,
                        variant: kind == aiGuess.value ? AppButtonVariant.primary : AppButtonVariant.soft,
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

  /// The kinds to pick from, the assistant's guess ([first]) on top.
  static List<(PhotoKind, String, IconData)> _kinds(Translations$camera$pl t, {required PhotoKind? first}) {
    final kinds = [
      (PhotoKind.receipt, t.kinds.receipt, AppIcons.receipt),
      (PhotoKind.medicine, t.kinds.medicine, AppIcons.firstAidKit),
      (PhotoKind.document, t.kinds.document, AppIcons.shieldCheck),
      (PhotoKind.recipe, t.kinds.recipe, AppIcons.cookingPot),
    ];
    return [...kinds.where((entry) => entry.$1 == first), ...kinds.where((entry) => entry.$1 != first)];
  }
}
