import "package:freezed_annotation/freezed_annotation.dart";

part "ai_status.freezed.dart";

/// Where the on-device assistant is on this phone.
enum AiState { unsupported, notInstalled, downloading, ready }

@freezed
abstract class AiStatus with _$AiStatus {
  const factory AiStatus({
    required AiState state,

    /// Download progress, 0-100, while [state] is downloading.
    @Default(0) int progress,

    /// The last download failed (not cancelled); shown until the next try.
    @Default(false) bool failed,
  }) = _AiStatus;
}
