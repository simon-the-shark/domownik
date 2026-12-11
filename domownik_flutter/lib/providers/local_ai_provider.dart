import "dart:async";

import "package:flutter/widgets.dart";
import "package:flutter_edge_ai/flutter_edge_ai.dart" show CancelToken, DownloadCancelledException;
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../core/local_ai.dart";
import "../core/logger.dart";
import "../models/ai_status.dart";
import "settings_provider.dart";

part "local_ai_provider.g.dart";

/// Whether the on-device assistant is downloaded, and its download. Settings shows it; the forms ask
/// [aiAssistantProvider].
@Riverpod(keepAlive: true)
class LocalAiStatus extends _$LocalAiStatus {
  CancelToken? _cancel;

  @override
  Future<AiStatus> build() async {
    final ai = ref.watch(localAiProvider);
    // The model takes gigabytes of memory: freed as soon as the app is not on screen.
    final lifecycle = AppLifecycleListener(onHide: () => unawaited(ai.release()));
    ref.onDispose(lifecycle.dispose);
    if (!ai.isSupported) return const AiStatus(state: AiState.unsupported);
    return AiStatus(state: await ai.isInstalled() ? AiState.ready : AiState.notInstalled);
  }

  /// Downloads the model; the state follows its progress.
  Future<void> install() async {
    if (_cancel != null) return;
    final ai = ref.read(localAiProvider);
    final cancel = _cancel = CancelToken();
    state = const AsyncData(AiStatus(state: AiState.downloading));
    try {
      await ai.install(
        cancel: cancel,
        onProgress: (percent) {
          if (ref.mounted) state = AsyncData(AiStatus(state: AiState.downloading, progress: percent));
        },
      );
      appLogger.info("Local AI model downloaded");
      if (ref.mounted) state = const AsyncData(AiStatus(state: AiState.ready));
    } on DownloadCancelledException {
      if (ref.mounted) state = const AsyncData(AiStatus(state: AiState.notInstalled));
    } on Exception catch (e, stackTrace) {
      appLogger.warning("Local AI model download failed", e, stackTrace);
      if (ref.mounted) state = const AsyncData(AiStatus(state: AiState.notInstalled, failed: true));
    } finally {
      _cancel = null;
    }
  }

  void cancel() => _cancel?.cancel("Cancelled in Settings");

  Future<void> remove() async {
    await ref.read(localAiProvider).remove();
    if (ref.mounted) state = const AsyncData(AiStatus(state: AiState.notInstalled));
  }
}

/// The on-device assistant (checking photos, changing packing rules), or null: not downloaded, turned off in
/// Settings, or not on this phone.
@riverpod
Future<LocalAi?> aiAssistant(Ref ref) async {
  final enabled = ref.watch(settingsProvider.select((settings) => settings.aiReview));
  final ready = (await ref.watch(localAiStatusProvider.future)).state == AiState.ready;
  return ready && enabled ? ref.watch(localAiProvider) : null;
}
