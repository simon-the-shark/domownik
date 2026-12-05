import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "tasks_data.freezed.dart";

/// All tasks with the suggestions still waiting for the list owner.
@freezed
abstract class TasksData with _$TasksData {
  const factory TasksData({
    @Default(IListConst([])) IList<Task> tasks,
    @Default(IListConst([])) IList<TaskSuggestion> openSuggestions,
  }) = _TasksData;

  const TasksData._();

  TaskSuggestion? suggestionFor(Task task) =>
      openSuggestions.where((suggestion) => suggestion.taskId == task.id).firstOrNull;
}
