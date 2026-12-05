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

import 'package:serverpod/serverpod.dart' as _is;

/// Invitation code for the second person. Server only: the code grants access to the household space.
abstract class HouseholdInvite implements _is.TableRow<int?>, _is.ProtocolSerialization {
  HouseholdInvite._({
    this.id,
    required this.code,
    required this.spaceUuid,
    required this.createdBy,
    required this.expiresAt,
    this.usedBy,
  });

  factory HouseholdInvite({
    int? id,
    required String code,
    required _is.UuidValue spaceUuid,
    required _is.UuidValue createdBy,
    required DateTime expiresAt,
    _is.UuidValue? usedBy,
  }) = _HouseholdInviteImpl;

  factory HouseholdInvite.fromJson(Map<String, dynamic> jsonSerialization) {
    return HouseholdInvite(
      id: jsonSerialization['id'] as int?,
      code: jsonSerialization['code'] as String,
      spaceUuid: _is.UuidValueJsonExtension.fromJson(jsonSerialization['spaceUuid']),
      createdBy: _is.UuidValueJsonExtension.fromJson(jsonSerialization['createdBy']),
      expiresAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['expiresAt']),
      usedBy: jsonSerialization['usedBy'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['usedBy']),
    );
  }

  static final t = HouseholdInviteTable();

  static const db = HouseholdInviteRepository._();

  @override
  int? id;

  String code;

  _is.UuidValue spaceUuid;

  _is.UuidValue createdBy;

  DateTime expiresAt;

  _is.UuidValue? usedBy;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [HouseholdInvite]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  HouseholdInvite copyWith({
    int? id,
    String? code,
    _is.UuidValue? spaceUuid,
    _is.UuidValue? createdBy,
    DateTime? expiresAt,
    _is.UuidValue? usedBy = const _is.$UndefinedUuidValue(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HouseholdInvite',
      if (id != null) 'id': id,
      'code': code,
      'spaceUuid': spaceUuid.toJson(),
      'createdBy': createdBy.toJson(),
      'expiresAt': expiresAt.toJson(),
      if (usedBy != null) 'usedBy': usedBy?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'HouseholdInvite',
      if (id != null) 'id': id,
      'code': code,
      'spaceUuid': spaceUuid.toJson(),
      'createdBy': createdBy.toJson(),
      'expiresAt': expiresAt.toJson(),
      if (usedBy != null) 'usedBy': usedBy?.toJson(),
    };
  }

  static HouseholdInviteInclude include() {
    return HouseholdInviteInclude._();
  }

  static HouseholdInviteIncludeList includeList({
    _is.WhereExpressionBuilder<HouseholdInviteTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HouseholdInviteTable>? orderBy,
    _is.OrderByListBuilder<HouseholdInviteTable>? orderByList,
    HouseholdInviteInclude? include,
  }) {
    return HouseholdInviteIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HouseholdInvite.t),
      orderByList: orderByList?.call(HouseholdInvite.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _HouseholdInviteImpl extends HouseholdInvite {
  _HouseholdInviteImpl({
    int? id,
    required String code,
    required _is.UuidValue spaceUuid,
    required _is.UuidValue createdBy,
    required DateTime expiresAt,
    _is.UuidValue? usedBy,
  }) : super._(id: id, code: code, spaceUuid: spaceUuid, createdBy: createdBy, expiresAt: expiresAt, usedBy: usedBy);

  /// Returns a shallow copy of this [HouseholdInvite]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  HouseholdInvite copyWith({
    Object? id = _Undefined,
    String? code,
    _is.UuidValue? spaceUuid,
    _is.UuidValue? createdBy,
    DateTime? expiresAt,
    _is.UuidValue? usedBy = const _is.$UndefinedUuidValue(),
  }) {
    return HouseholdInvite(
      id: id is int? ? id : this.id,
      code: code ?? this.code,
      spaceUuid: spaceUuid ?? this.spaceUuid,
      createdBy: createdBy ?? this.createdBy,
      expiresAt: expiresAt ?? this.expiresAt,
      usedBy: usedBy is _is.UndefinedSentinel ? this.usedBy : usedBy,
    );
  }
}

class HouseholdInviteUpdateTable extends _is.UpdateTable<HouseholdInviteTable> {
  HouseholdInviteUpdateTable(super.table);

  _is.ColumnValue<String, String> code(String value) => _is.ColumnValue(table.code, value);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> spaceUuid(_is.UuidValue value) =>
      _is.ColumnValue(table.spaceUuid, value);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> createdBy(_is.UuidValue value) =>
      _is.ColumnValue(table.createdBy, value);

  _is.ColumnValue<DateTime, DateTime> expiresAt(DateTime value) => _is.ColumnValue(table.expiresAt, value);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> usedBy(_is.UuidValue? value) => _is.ColumnValue(table.usedBy, value);
}

class HouseholdInviteTable extends _is.Table<int?> {
  HouseholdInviteTable({super.tableRelation}) : super(tableName: 'household_invite') {
    updateTable = HouseholdInviteUpdateTable(this);
    code = _is.ColumnString('code', this);
    spaceUuid = _is.ColumnUuid('spaceUuid', this);
    createdBy = _is.ColumnUuid('createdBy', this);
    expiresAt = _is.ColumnDateTime('expiresAt', this);
    usedBy = _is.ColumnUuid('usedBy', this);
  }

  late final HouseholdInviteUpdateTable updateTable;

  late final _is.ColumnString code;

  late final _is.ColumnUuid spaceUuid;

  late final _is.ColumnUuid createdBy;

  late final _is.ColumnDateTime expiresAt;

  late final _is.ColumnUuid usedBy;

  @override
  List<_is.Column> get columns => [id, code, spaceUuid, createdBy, expiresAt, usedBy];
}

class HouseholdInviteInclude extends _is.IncludeObject {
  HouseholdInviteInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => HouseholdInvite.t;
}

class HouseholdInviteIncludeList extends _is.IncludeList {
  HouseholdInviteIncludeList._({
    _is.WhereExpressionBuilder<HouseholdInviteTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(HouseholdInvite.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => HouseholdInvite.t;
}

class HouseholdInviteRepository {
  const HouseholdInviteRepository._();

  /// Returns a list of [HouseholdInvite]s matching the given query parameters.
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
  Future<List<HouseholdInvite>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HouseholdInviteTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HouseholdInviteTable>? orderBy,
    _is.OrderByListBuilder<HouseholdInviteTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<HouseholdInvite>(
      where: where?.call(HouseholdInvite.t),
      orderBy: orderBy?.call(HouseholdInvite.t),
      orderByList: orderByList?.call(HouseholdInvite.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [HouseholdInvite]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `HouseholdInvite.t`.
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
  _ida.Stream<List<HouseholdInvite>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HouseholdInviteTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HouseholdInviteTable>? orderBy,
    _is.OrderByListBuilder<HouseholdInviteTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<HouseholdInvite>(
      where: where?.call(HouseholdInvite.t),
      orderBy: orderBy?.call(HouseholdInvite.t),
      orderByList: orderByList?.call(HouseholdInvite.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [HouseholdInvite] matching the given query parameters.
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
  Future<HouseholdInvite?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HouseholdInviteTable>? where,
    int? offset,
    _is.OrderByBuilder<HouseholdInviteTable>? orderBy,
    _is.OrderByListBuilder<HouseholdInviteTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<HouseholdInvite>(
      where: where?.call(HouseholdInvite.t),
      orderBy: orderBy?.call(HouseholdInvite.t),
      orderByList: orderByList?.call(HouseholdInvite.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [HouseholdInvite] by its [id] or null if no such row exists.
  Future<HouseholdInvite?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<HouseholdInvite>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [HouseholdInvite]s in the list and returns the inserted rows.
  ///
  /// The returned [HouseholdInvite]s will have their `id` fields set.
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
  Future<List<HouseholdInvite>> insert(
    _is.DatabaseSession session,
    List<HouseholdInvite> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<HouseholdInvite>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [HouseholdInvite] and returns the inserted row.
  ///
  /// The returned [HouseholdInvite] will have its `id` field set.
  Future<HouseholdInvite> insertRow(
    _is.DatabaseSession session,
    HouseholdInvite row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<HouseholdInvite>(row, transaction: transaction);
  }

  /// Upserts all [HouseholdInvite]s in the list and returns the resulting rows.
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
  /// The returned [HouseholdInvite]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HouseholdInvite>> upsert(
    _is.DatabaseSession session,
    List<HouseholdInvite> rows, {
    required _is.ColumnSelections<HouseholdInviteTable> conflictColumns,
    _is.ColumnSelections<HouseholdInviteTable>? updateColumns,
    _is.WhereExpressionBuilder<HouseholdInviteTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<HouseholdInvite>(
      rows,
      conflictColumns: conflictColumns(HouseholdInvite.t),
      updateColumns: updateColumns?.call(HouseholdInvite.t),
      updateWhere: updateWhere?.call(HouseholdInvite.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [HouseholdInvite] and returns the resulting row.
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
  /// The returned [HouseholdInvite] will have its `id` field set.
  Future<HouseholdInvite?> upsertRow(
    _is.DatabaseSession session,
    HouseholdInvite row, {
    required _is.ColumnSelections<HouseholdInviteTable> conflictColumns,
    _is.ColumnSelections<HouseholdInviteTable>? updateColumns,
    _is.WhereExpressionBuilder<HouseholdInviteTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<HouseholdInvite>(
      row,
      conflictColumns: conflictColumns(HouseholdInvite.t),
      updateColumns: updateColumns?.call(HouseholdInvite.t),
      updateWhere: updateWhere?.call(HouseholdInvite.t),
      transaction: transaction,
    );
  }

  /// Updates all [HouseholdInvite]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HouseholdInvite>> update(
    _is.DatabaseSession session,
    List<HouseholdInvite> rows, {
    _is.ColumnSelections<HouseholdInviteTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<HouseholdInvite>(
      rows,
      columns: columns?.call(HouseholdInvite.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [HouseholdInvite]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<HouseholdInvite> updateRow(
    _is.DatabaseSession session,
    HouseholdInvite row, {
    _is.ColumnSelections<HouseholdInviteTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<HouseholdInvite>(
      row,
      columns: columns?.call(HouseholdInvite.t),
      transaction: transaction,
    );
  }

  /// Updates a single [HouseholdInvite] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<HouseholdInvite?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<HouseholdInviteUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<HouseholdInvite>(
      id,
      columnValues: columnValues(HouseholdInvite.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [HouseholdInvite]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HouseholdInvite>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<HouseholdInviteUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<HouseholdInviteTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HouseholdInviteTable>? orderBy,
    _is.OrderByListBuilder<HouseholdInviteTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<HouseholdInvite>(
      columnValues: columnValues(HouseholdInvite.t.updateTable),
      where: where(HouseholdInvite.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HouseholdInvite.t),
      orderByList: orderByList?.call(HouseholdInvite.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [HouseholdInvite]s in the list and returns the deleted rows.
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
  Future<List<HouseholdInvite>> delete(
    _is.DatabaseSession session,
    List<HouseholdInvite> rows, {
    _is.OrderByBuilder<HouseholdInviteTable>? orderBy,
    _is.OrderByListBuilder<HouseholdInviteTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<HouseholdInvite>(
      rows,
      orderBy: orderBy?.call(HouseholdInvite.t),
      orderByList: orderByList?.call(HouseholdInvite.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [HouseholdInvite].
  Future<HouseholdInvite> deleteRow(
    _is.DatabaseSession session,
    HouseholdInvite row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<HouseholdInvite>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HouseholdInvite>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<HouseholdInviteTable> where,
    _is.OrderByBuilder<HouseholdInviteTable>? orderBy,
    _is.OrderByListBuilder<HouseholdInviteTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<HouseholdInvite>(
      where: where(HouseholdInvite.t),
      orderBy: orderBy?.call(HouseholdInvite.t),
      orderByList: orderByList?.call(HouseholdInvite.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HouseholdInviteTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<HouseholdInvite>(
      where: where?.call(HouseholdInvite.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [HouseholdInvite] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<HouseholdInviteTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<HouseholdInvite>(
      where: where(HouseholdInvite.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
