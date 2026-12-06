// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deadlines_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Writes to the deadline safe. Reading goes through the shared `activeDeadlinesProvider`. Kept alive: it is also
/// called from notification buttons, with no screen listening.

@ProviderFor(DeadlinesRepository)
final deadlinesRepositoryProvider = DeadlinesRepositoryProvider._();

/// Writes to the deadline safe. Reading goes through the shared `activeDeadlinesProvider`. Kept alive: it is also
/// called from notification buttons, with no screen listening.
final class DeadlinesRepositoryProvider extends $NotifierProvider<DeadlinesRepository, void> {
  /// Writes to the deadline safe. Reading goes through the shared `activeDeadlinesProvider`. Kept alive: it is also
  /// called from notification buttons, with no screen listening.
  DeadlinesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deadlinesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deadlinesRepositoryHash();

  @$internal
  @override
  DeadlinesRepository create() => DeadlinesRepository();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<void>(value));
  }
}

String _$deadlinesRepositoryHash() => r'85d48104a8996de86307479266f3977734e5b1fb';

/// Writes to the deadline safe. Reading goes through the shared `activeDeadlinesProvider`. Kept alive: it is also
/// called from notification buttons, with no screen listening.

abstract class _$DeadlinesRepository extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
