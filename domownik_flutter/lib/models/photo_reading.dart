import "package:freezed_annotation/freezed_annotation.dart";

import "assistant_problem.dart";

part "photo_reading.freezed.dart";

/// How filling a form from a photo is going; the form can be used all the time.
@freezed
sealed class PhotoReading with _$PhotoReading {
  /// No photo, or nobody to read it (the assistant is turned off): the photo is only attached.
  const factory PhotoReading.idle() = PhotoReadingIdle;

  const factory PhotoReading.reading() = PhotoReadingRunning;

  /// The assistant answered. [filled] are the labels of the fields filled from the photo, to be checked by the person;
  /// empty when nothing could be read.
  const factory PhotoReading.done(List<String> filled) = PhotoReadingDone;

  const factory PhotoReading.failed(AssistantProblem problem) = PhotoReadingFailed;
}
