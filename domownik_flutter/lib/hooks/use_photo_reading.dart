import "dart:async";

import "package:flutter/foundation.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../core/assistant.dart";
import "../core/logger.dart";
import "../models/photo_field.dart";
import "../models/photo_reading.dart";
import "../providers/assistant_provider.dart";

/// Fills a form from a photo, see [usePhotoReading].
class PhotoReader {
  const PhotoReader({required this.state, required this.start, required this.retry});

  final PhotoReading state;

  /// Asks the assistant with `read` in the background and fills `fields` when it answers. A new start drops an
  /// unfinished one.
  final void Function<T>({required Future<T> Function(Assistant assistant) read, required List<PhotoField<T>> fields})
  start;

  /// Asks about the last photo again.
  final VoidCallback retry;
}

/// Reads a photo with the assistant on the server without making the person wait: the form is usable at once, and the
/// answer fills only the fields the person has not changed since the photo.
PhotoReader usePhotoReading(WidgetRef ref) {
  // Watched so the assistant is ready (or known to be off) when the photo comes.
  ref.watch(assistantProvider);
  final state = useState<PhotoReading>(const PhotoReading.idle());
  final run = useRef(0);
  final last = useRef<VoidCallback?>(null);
  final context = useContext();

  void start<T>({required Future<T> Function(Assistant assistant) read, required List<PhotoField<T>> fields}) {
    final before = [for (final field in fields) field.current()];

    Future<PhotoReading> attempt(Future<Assistant?> ready, bool Function() cancelled) async {
      try {
        final assistant = await ready;
        if (assistant == null) return const PhotoReading.idle();
        final reading = await read(assistant);
        if (cancelled()) return const PhotoReading.idle();
        return PhotoReading.done([
          for (final (index, field) in fields.indexed)
            if (field.current() == before[index] && field.fill(reading)) field.label,
        ]);
      } on Object catch (e, stackTrace) {
        // Errors, too: the card must not say "reading" forever.
        appLogger.warning("Reading a photo failed", e, stackTrace);
        return PhotoReading.failed(assistantProblemOf(e));
      }
    }

    void ask() {
      final id = ++run.value;
      bool cancelled() => !context.mounted || id != run.value;
      state.value = const PhotoReading.reading();
      unawaited(
        attempt(ref.read(assistantProvider.future), cancelled).then((result) {
          if (!cancelled()) state.value = result;
        }),
      );
    }

    last.value = ask;
    ask();
  }

  return PhotoReader(state: state.value, start: start, retry: () => last.value?.call());
}
