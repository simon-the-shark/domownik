/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;

import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:serverpod_database/serverpod_database.dart' as _isd;

import '../tasks/task_suggestion_kind.dart' as _it7xh449;

/// A change requested on the other person's list; the owner accepts or rejects it.
abstract class TaskSuggestion implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  TaskSuggestion._({
    this.id,
    this.spaceId,
    required this.taskId,
    required this.kind,
    required this.requestedBy,
    required this.createdAt,
    this.resolvedAt,
    this.accepted,
  });

  factory TaskSuggestion({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue taskId,
    required _it7xh449.TaskSuggestionKind kind,
    required _isc.UuidValue requestedBy,
    required DateTime createdAt,
    DateTime? resolvedAt,
    bool? accepted,
  }) = _TaskSuggestionImpl;

  factory TaskSuggestion.fromJson(Map<String, dynamic> jsonSerialization) {
    return TaskSuggestion(
      id: jsonSerialization['id'] == null ? null : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      taskId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['taskId']),
      kind: _it7xh449.TaskSuggestionKind.fromJson((jsonSerialization['kind'] as String)),
      requestedBy: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['requestedBy']),
      createdAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      resolvedAt: jsonSerialization['resolvedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['resolvedAt']),
      accepted: jsonSerialization['accepted'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['accepted']),
    );
  }

  static final t = TaskSuggestionTable();

  static const db = TaskSuggestionRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  _isc.UuidValue taskId;

  _it7xh449.TaskSuggestionKind kind;

  _isc.UuidValue requestedBy;

  DateTime createdAt;

  DateTime? resolvedAt;

  bool? accepted;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [TaskSuggestion]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TaskSuggestion copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    _isc.UuidValue? taskId,
    _it7xh449.TaskSuggestionKind? kind,
    _isc.UuidValue? requestedBy,
    DateTime? createdAt,
    DateTime? resolvedAt = const _isc.$UndefinedDateTime(),
    bool? accepted,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TaskSuggestion',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'taskId': taskId.toJson(),
      'kind': kind.toJson(),
      'requestedBy': requestedBy.toJson(),
      'createdAt': createdAt.toJson(),
      if (resolvedAt != null) 'resolvedAt': resolvedAt?.toJson(),
      if (accepted != null) 'accepted': accepted,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TaskSuggestion',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'taskId': taskId.toJson(),
      'kind': kind.toJson(),
      'requestedBy': requestedBy.toJson(),
      'createdAt': createdAt.toJson(),
      if (resolvedAt != null) 'resolvedAt': resolvedAt?.toJson(),
      if (accepted != null) 'accepted': accepted,
    };
  }

  static TaskSuggestionInclude include() {
    return TaskSuggestionInclude._();
  }

  static TaskSuggestionIncludeList includeList({
    _isd.WhereExpressionBuilder<TaskSuggestionTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<TaskSuggestionTable>? orderBy,
    _isd.OrderByListBuilder<TaskSuggestionTable>? orderByList,
    TaskSuggestionInclude? include,
  }) {
    return TaskSuggestionIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TaskSuggestion.t),
      orderByList: orderByList?.call(TaskSuggestion.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TaskSuggestionImpl extends TaskSuggestion {
  _TaskSuggestionImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue taskId,
    required _it7xh449.TaskSuggestionKind kind,
    required _isc.UuidValue requestedBy,
    required DateTime createdAt,
    DateTime? resolvedAt,
    bool? accepted,
  }) : super._(
         id: id,
         spaceId: spaceId,
         taskId: taskId,
         kind: kind,
         requestedBy: requestedBy,
         createdAt: createdAt,
         resolvedAt: resolvedAt,
         accepted: accepted,
       );

  /// Returns a shallow copy of this [TaskSuggestion]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TaskSuggestion copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _isc.UuidValue? taskId,
    _it7xh449.TaskSuggestionKind? kind,
    _isc.UuidValue? requestedBy,
    DateTime? createdAt,
    DateTime? resolvedAt = const _isc.$UndefinedDateTime(),
    Object? accepted = _Undefined,
  }) {
    return TaskSuggestion(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      taskId: taskId ?? this.taskId,
      kind: kind ?? this.kind,
      requestedBy: requestedBy ?? this.requestedBy,
      createdAt: createdAt ?? this.createdAt,
      resolvedAt: resolvedAt is _isc.UndefinedSentinel ? this.resolvedAt : resolvedAt,
      accepted: accepted is bool? ? accepted : this.accepted,
    );
  }
}

class TaskSuggestionUpdateTable extends _isd.UpdateTable<TaskSuggestionTable> {
  TaskSuggestionUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(table.spaceId, value);

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> taskId(_isc.UuidValue value) =>
      _isd.ColumnValue(table.taskId, value);

  _isd.ColumnValue<_it7xh449.TaskSuggestionKind, _it7xh449.TaskSuggestionKind> kind(
    _it7xh449.TaskSuggestionKind value,
  ) => _isd.ColumnValue(table.kind, value);

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> requestedBy(_isc.UuidValue value) =>
      _isd.ColumnValue(table.requestedBy, value);

  _isd.ColumnValue<DateTime, DateTime> createdAt(DateTime value) => _isd.ColumnValue(table.createdAt, value);

  _isd.ColumnValue<DateTime, DateTime> resolvedAt(DateTime? value) => _isd.ColumnValue(table.resolvedAt, value);

  _isd.ColumnValue<bool, bool> accepted(bool? value) => _isd.ColumnValue(table.accepted, value);
}

class TaskSuggestionTable extends _isd.Table<_isc.UuidValue?> {
  TaskSuggestionTable({super.tableRelation}) : super(tableName: 'task_suggestion') {
    updateTable = TaskSuggestionUpdateTable(this);
    spaceId = _isd.ColumnInt('spaceId', this);
    taskId = _isd.ColumnUuid('taskId', this);
    kind = _isd.ColumnEnum('kind', this, _isd.EnumSerialization.byName);
    requestedBy = _isd.ColumnUuid('requestedBy', this);
    createdAt = _isd.ColumnDateTime('createdAt', this);
    resolvedAt = _isd.ColumnDateTime('resolvedAt', this);
    accepted = _isd.ColumnBool('accepted', this);
  }

  late final TaskSuggestionUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnUuid taskId;

  late final _isd.ColumnEnum<_it7xh449.TaskSuggestionKind> kind;

  late final _isd.ColumnUuid requestedBy;

  late final _isd.ColumnDateTime createdAt;

  late final _isd.ColumnDateTime resolvedAt;

  late final _isd.ColumnBool accepted;

  @override
  List<_isd.Column> get columns => [id, spaceId, taskId, kind, requestedBy, createdAt, resolvedAt, accepted];
}

class TaskSuggestionInclude extends _isd.IncludeObject {
  TaskSuggestionInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => TaskSuggestion.t;
}

class TaskSuggestionIncludeList extends _isd.IncludeList {
  TaskSuggestionIncludeList._({
    _isd.WhereExpressionBuilder<TaskSuggestionTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(TaskSuggestion.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => TaskSuggestion.t;
}

class TaskSuggestionRepository {
  const TaskSuggestionRepository._();

  /// Returns a list of [TaskSuggestion]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<TaskSuggestion>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<TaskSuggestionTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<TaskSuggestionTable>? orderBy,
    _isd.OrderByListBuilder<TaskSuggestionTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<TaskSuggestion>(
      where: where?.call(TaskSuggestion.t),
      orderBy: orderBy?.call(TaskSuggestion.t),
      orderByList: orderByList?.call(TaskSuggestion.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [TaskSuggestion]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `TaskSuggestion.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<TaskSuggestion>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<TaskSuggestionTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<TaskSuggestionTable>? orderBy,
    _isd.OrderByListBuilder<TaskSuggestionTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<TaskSuggestion>(
      where: where?.call(TaskSuggestion.t),
      orderBy: orderBy?.call(TaskSuggestion.t),
      orderByList: orderByList?.call(TaskSuggestion.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [TaskSuggestion] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<TaskSuggestion?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<TaskSuggestionTable>? where,
    int? offset,
    _isd.OrderByBuilder<TaskSuggestionTable>? orderBy,
    _isd.OrderByListBuilder<TaskSuggestionTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<TaskSuggestion>(
      where: where?.call(TaskSuggestion.t),
      orderBy: orderBy?.call(TaskSuggestion.t),
      orderByList: orderByList?.call(TaskSuggestion.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [TaskSuggestion] by its [id] or null if no such row exists.
  Future<TaskSuggestion?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<TaskSuggestion>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [TaskSuggestion]s in the list and returns the inserted rows.
  ///
  /// The returned [TaskSuggestion]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TaskSuggestion>> insert(
    _isd.DatabaseSession session,
    List<TaskSuggestion> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<TaskSuggestion>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [TaskSuggestion] and returns the inserted row.
  ///
  /// The returned [TaskSuggestion] will have its `id` field set.
  Future<TaskSuggestion> insertRow(
    _isd.DatabaseSession session,
    TaskSuggestion row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<TaskSuggestion>(row, transaction: transaction);
  }

  /// Upserts all [TaskSuggestion]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [TaskSuggestion]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TaskSuggestion>> upsert(
    _isd.DatabaseSession session,
    List<TaskSuggestion> rows, {
    required _isd.ColumnSelections<TaskSuggestionTable> conflictColumns,
    _isd.ColumnSelections<TaskSuggestionTable>? updateColumns,
    _isd.WhereExpressionBuilder<TaskSuggestionTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<TaskSuggestion>(
      rows,
      conflictColumns: conflictColumns(TaskSuggestion.t),
      updateColumns: updateColumns?.call(TaskSuggestion.t),
      updateWhere: updateWhere?.call(TaskSuggestion.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [TaskSuggestion] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [TaskSuggestion] will have its `id` field set.
  Future<TaskSuggestion?> upsertRow(
    _isd.DatabaseSession session,
    TaskSuggestion row, {
    required _isd.ColumnSelections<TaskSuggestionTable> conflictColumns,
    _isd.ColumnSelections<TaskSuggestionTable>? updateColumns,
    _isd.WhereExpressionBuilder<TaskSuggestionTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<TaskSuggestion>(
      row,
      conflictColumns: conflictColumns(TaskSuggestion.t),
      updateColumns: updateColumns?.call(TaskSuggestion.t),
      updateWhere: updateWhere?.call(TaskSuggestion.t),
      transaction: transaction,
    );
  }

  /// Updates all [TaskSuggestion]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TaskSuggestion>> update(
    _isd.DatabaseSession session,
    List<TaskSuggestion> rows, {
    _isd.ColumnSelections<TaskSuggestionTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<TaskSuggestion>(
      rows,
      columns: columns?.call(TaskSuggestion.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [TaskSuggestion]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<TaskSuggestion> updateRow(
    _isd.DatabaseSession session,
    TaskSuggestion row, {
    _isd.ColumnSelections<TaskSuggestionTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<TaskSuggestion>(
      row,
      columns: columns?.call(TaskSuggestion.t),
      transaction: transaction,
    );
  }

  /// Updates a single [TaskSuggestion] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<TaskSuggestion?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<TaskSuggestionUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<TaskSuggestion>(
      id,
      columnValues: columnValues(TaskSuggestion.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [TaskSuggestion]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TaskSuggestion>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<TaskSuggestionUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<TaskSuggestionTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<TaskSuggestionTable>? orderBy,
    _isd.OrderByListBuilder<TaskSuggestionTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<TaskSuggestion>(
      columnValues: columnValues(TaskSuggestion.t.updateTable),
      where: where(TaskSuggestion.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TaskSuggestion.t),
      orderByList: orderByList?.call(TaskSuggestion.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [TaskSuggestion]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TaskSuggestion>> delete(
    _isd.DatabaseSession session,
    List<TaskSuggestion> rows, {
    _isd.OrderByBuilder<TaskSuggestionTable>? orderBy,
    _isd.OrderByListBuilder<TaskSuggestionTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<TaskSuggestion>(
      rows,
      orderBy: orderBy?.call(TaskSuggestion.t),
      orderByList: orderByList?.call(TaskSuggestion.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [TaskSuggestion].
  Future<TaskSuggestion> deleteRow(
    _isd.DatabaseSession session,
    TaskSuggestion row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<TaskSuggestion>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TaskSuggestion>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<TaskSuggestionTable> where,
    _isd.OrderByBuilder<TaskSuggestionTable>? orderBy,
    _isd.OrderByListBuilder<TaskSuggestionTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<TaskSuggestion>(
      where: where(TaskSuggestion.t),
      orderBy: orderBy?.call(TaskSuggestion.t),
      orderByList: orderByList?.call(TaskSuggestion.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<TaskSuggestionTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<TaskSuggestion>(
      where: where?.call(TaskSuggestion.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [TaskSuggestion] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<TaskSuggestionTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<TaskSuggestion>(
      where: where(TaskSuggestion.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
