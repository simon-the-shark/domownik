// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tasks_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The three task lists (mine, the partner's, shared: owner null) and suggestions.
/// Changes to the partner's list are only suggestions, which the owner accepts or rejects.

@ProviderFor(TasksRepository)
final tasksRepositoryProvider = TasksRepositoryProvider._();

/// The three task lists (mine, the partner's, shared: owner null) and suggestions.
/// Changes to the partner's list are only suggestions, which the owner accepts or rejects.
final class TasksRepositoryProvider extends $StreamNotifierProvider<TasksRepository, TasksData> {
  /// The three task lists (mine, the partner's, shared: owner null) and suggestions.
  /// Changes to the partner's list are only suggestions, which the owner accepts or rejects.
  TasksRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tasksRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tasksRepositoryHash();

  @$internal
  @override
  TasksRepository create() => TasksRepository();
}

String _$tasksRepositoryHash() => r'8003700872aa313429d33483cad08e3aa0d1c8d1';

/// The three task lists (mine, the partner's, shared: owner null) and suggestions.
/// Changes to the partner's list are only suggestions, which the owner accepts or rejects.

abstract class _$TasksRepository extends $StreamNotifier<TasksData> {
  Stream<TasksData> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<TasksData>, TasksData>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<TasksData>, TasksData>,
              AsyncValue<TasksData>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
