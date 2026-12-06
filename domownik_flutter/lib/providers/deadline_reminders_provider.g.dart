// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deadline_reminders_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Days before a deadline to remind, per type: the household's own setting or [ReminderConfig.deadlineDaysBefore].
/// Shared by the reminders and the deadline safe's settings.

@ProviderFor(deadlineReminderDays)
final deadlineReminderDaysProvider = DeadlineReminderDaysProvider._();

/// Days before a deadline to remind, per type: the household's own setting or [ReminderConfig.deadlineDaysBefore].
/// Shared by the reminders and the deadline safe's settings.

final class DeadlineReminderDaysProvider
    extends
        $FunctionalProvider<
          AsyncValue<IMap<DeadlineType, IList<int>>>,
          IMap<DeadlineType, IList<int>>,
          Stream<IMap<DeadlineType, IList<int>>>
        >
    with $FutureModifier<IMap<DeadlineType, IList<int>>>, $StreamProvider<IMap<DeadlineType, IList<int>>> {
  /// Days before a deadline to remind, per type: the household's own setting or [ReminderConfig.deadlineDaysBefore].
  /// Shared by the reminders and the deadline safe's settings.
  DeadlineReminderDaysProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deadlineReminderDaysProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deadlineReminderDaysHash();

  @$internal
  @override
  $StreamProviderElement<IMap<DeadlineType, IList<int>>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<IMap<DeadlineType, IList<int>>> create(Ref ref) {
    return deadlineReminderDays(ref);
  }
}

String _$deadlineReminderDaysHash() => r'9635d7af1b9d262e39ea6be785fcc33b49f02b01';
