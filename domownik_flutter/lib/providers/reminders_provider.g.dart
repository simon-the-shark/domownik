// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminders_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Keeps this phone's reminders in step with the local data: rescheduled whenever deadlines, medicines, the
/// household or the language change. Returns how many are scheduled. The app listens to it for its whole life.

@ProviderFor(reminders)
final remindersProvider = RemindersProvider._();

/// Keeps this phone's reminders in step with the local data: rescheduled whenever deadlines, medicines, the
/// household or the language change. Returns how many are scheduled. The app listens to it for its whole life.

final class RemindersProvider extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  /// Keeps this phone's reminders in step with the local data: rescheduled whenever deadlines, medicines, the
  /// household or the language change. Returns how many are scheduled. The app listens to it for its whole life.
  RemindersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'remindersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$remindersHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return reminders(ref);
  }
}

String _$remindersHash() => r'f7512f58d8fe33cbe72880ac802b476ca7cd6a55';
