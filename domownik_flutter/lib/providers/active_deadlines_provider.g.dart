// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_deadlines_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Deadlines not yet dealt with, soonest first. Shared so the calendar ("Dom") and Dziś can show them.

@ProviderFor(activeDeadlines)
final activeDeadlinesProvider = ActiveDeadlinesProvider._();

/// Deadlines not yet dealt with, soonest first. Shared so the calendar ("Dom") and Dziś can show them.

final class ActiveDeadlinesProvider
    extends $FunctionalProvider<AsyncValue<IList<Deadline>>, IList<Deadline>, Stream<IList<Deadline>>>
    with $FutureModifier<IList<Deadline>>, $StreamProvider<IList<Deadline>> {
  /// Deadlines not yet dealt with, soonest first. Shared so the calendar ("Dom") and Dziś can show them.
  ActiveDeadlinesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeDeadlinesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeDeadlinesHash();

  @$internal
  @override
  $StreamProviderElement<IList<Deadline>> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<IList<Deadline>> create(Ref ref) {
    return activeDeadlines(ref);
  }
}

String _$activeDeadlinesHash() => r'2800d641b0e8e4450128c55cdadbf0bc095aaddf';
