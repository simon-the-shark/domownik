// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'events_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Events of the household calendar ("Dom") and of each person, by start time.

@ProviderFor(EventsRepository)
final eventsRepositoryProvider = EventsRepositoryProvider._();

/// Events of the household calendar ("Dom") and of each person, by start time.
final class EventsRepositoryProvider extends $StreamNotifierProvider<EventsRepository, IList<CalendarEvent>> {
  /// Events of the household calendar ("Dom") and of each person, by start time.
  EventsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'eventsRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$eventsRepositoryHash();

  @$internal
  @override
  EventsRepository create() => EventsRepository();
}

String _$eventsRepositoryHash() => r'c1bfdf9214813855823f9f5e66c6a140047d23b4';

/// Events of the household calendar ("Dom") and of each person, by start time.

abstract class _$EventsRepository extends $StreamNotifier<IList<CalendarEvent>> {
  Stream<IList<CalendarEvent>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<IList<CalendarEvent>>, IList<CalendarEvent>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<IList<CalendarEvent>>, IList<CalendarEvent>>,
              AsyncValue<IList<CalendarEvent>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
