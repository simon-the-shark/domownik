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

/// One unit of a diabetes supply used up (a sensor changed, a pen finished): the usage history for the doctor.
abstract class MedicineUsage implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  MedicineUsage._({this.id, this.spaceId, required this.medicineId, required this.usedOn, this.usedBy});

  factory MedicineUsage({
    _is.UuidValue? id,
    int? spaceId,
    required _is.UuidValue medicineId,
    required DateTime usedOn,
    _is.UuidValue? usedBy,
  }) = _MedicineUsageImpl;

  factory MedicineUsage.fromJson(Map<String, dynamic> jsonSerialization) {
    return MedicineUsage(
      id: jsonSerialization['id'] == null ? null : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      medicineId: _is.UuidValueJsonExtension.fromJson(jsonSerialization['medicineId']),
      usedOn: _is.DateTimeJsonExtension.fromJson(jsonSerialization['usedOn']),
      usedBy: jsonSerialization['usedBy'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['usedBy']),
    );
  }

  static final t = MedicineUsageTable();

  static const db = MedicineUsageRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  _is.UuidValue medicineId;

  DateTime usedOn;

  _is.UuidValue? usedBy;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [MedicineUsage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  MedicineUsage copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    _is.UuidValue? medicineId,
    DateTime? usedOn,
    _is.UuidValue? usedBy = const _is.$UndefinedUuidValue(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MedicineUsage',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'medicineId': medicineId.toJson(),
      'usedOn': usedOn.toJson(),
      if (usedBy != null) 'usedBy': usedBy?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MedicineUsage',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'medicineId': medicineId.toJson(),
      'usedOn': usedOn.toJson(),
      if (usedBy != null) 'usedBy': usedBy?.toJson(),
    };
  }

  static MedicineUsageInclude include() {
    return MedicineUsageInclude._();
  }

  static MedicineUsageIncludeList includeList({
    _is.WhereExpressionBuilder<MedicineUsageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MedicineUsageTable>? orderBy,
    _is.OrderByListBuilder<MedicineUsageTable>? orderByList,
    MedicineUsageInclude? include,
  }) {
    return MedicineUsageIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MedicineUsage.t),
      orderByList: orderByList?.call(MedicineUsage.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MedicineUsageImpl extends MedicineUsage {
  _MedicineUsageImpl({
    _is.UuidValue? id,
    int? spaceId,
    required _is.UuidValue medicineId,
    required DateTime usedOn,
    _is.UuidValue? usedBy,
  }) : super._(id: id, spaceId: spaceId, medicineId: medicineId, usedOn: usedOn, usedBy: usedBy);

  /// Returns a shallow copy of this [MedicineUsage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  MedicineUsage copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _is.UuidValue? medicineId,
    DateTime? usedOn,
    _is.UuidValue? usedBy = const _is.$UndefinedUuidValue(),
  }) {
    return MedicineUsage(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      medicineId: medicineId ?? this.medicineId,
      usedOn: usedOn ?? this.usedOn,
      usedBy: usedBy is _is.UndefinedSentinel ? this.usedBy : usedBy,
    );
  }
}

class MedicineUsageUpdateTable extends _is.UpdateTable<MedicineUsageTable> {
  MedicineUsageUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(table.spaceId, value);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> medicineId(_is.UuidValue value) =>
      _is.ColumnValue(table.medicineId, value);

  _is.ColumnValue<DateTime, DateTime> usedOn(DateTime value) => _is.ColumnValue(table.usedOn, value);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> usedBy(_is.UuidValue? value) => _is.ColumnValue(table.usedBy, value);
}

class MedicineUsageTable extends _is.Table<_is.UuidValue?> {
  MedicineUsageTable({super.tableRelation}) : super(tableName: 'medicine_usage') {
    updateTable = MedicineUsageUpdateTable(this);
    spaceId = _is.ColumnInt('spaceId', this);
    medicineId = _is.ColumnUuid('medicineId', this);
    usedOn = _is.ColumnDateTime('usedOn', this);
    usedBy = _is.ColumnUuid('usedBy', this);
  }

  late final MedicineUsageUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  late final _is.ColumnUuid medicineId;

  late final _is.ColumnDateTime usedOn;

  late final _is.ColumnUuid usedBy;

  @override
  List<_is.Column> get columns => [id, spaceId, medicineId, usedOn, usedBy];
}

class MedicineUsageInclude extends _is.IncludeObject {
  MedicineUsageInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => MedicineUsage.t;
}

class MedicineUsageIncludeList extends _is.IncludeList {
  MedicineUsageIncludeList._({
    _is.WhereExpressionBuilder<MedicineUsageTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(MedicineUsage.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => MedicineUsage.t;
}

class MedicineUsageRepository {
  const MedicineUsageRepository._();

  /// Returns a list of [MedicineUsage]s matching the given query parameters.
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
  Future<List<MedicineUsage>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MedicineUsageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MedicineUsageTable>? orderBy,
    _is.OrderByListBuilder<MedicineUsageTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<MedicineUsage>(
      where: where?.call(MedicineUsage.t),
      orderBy: orderBy?.call(MedicineUsage.t),
      orderByList: orderByList?.call(MedicineUsage.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [MedicineUsage]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `MedicineUsage.t`.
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
  _ida.Stream<List<MedicineUsage>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MedicineUsageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MedicineUsageTable>? orderBy,
    _is.OrderByListBuilder<MedicineUsageTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<MedicineUsage>(
      where: where?.call(MedicineUsage.t),
      orderBy: orderBy?.call(MedicineUsage.t),
      orderByList: orderByList?.call(MedicineUsage.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [MedicineUsage] matching the given query parameters.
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
  Future<MedicineUsage?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MedicineUsageTable>? where,
    int? offset,
    _is.OrderByBuilder<MedicineUsageTable>? orderBy,
    _is.OrderByListBuilder<MedicineUsageTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<MedicineUsage>(
      where: where?.call(MedicineUsage.t),
      orderBy: orderBy?.call(MedicineUsage.t),
      orderByList: orderByList?.call(MedicineUsage.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [MedicineUsage] by its [id] or null if no such row exists.
  Future<MedicineUsage?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<MedicineUsage>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [MedicineUsage]s in the list and returns the inserted rows.
  ///
  /// The returned [MedicineUsage]s will have their `id` fields set.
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
  Future<List<MedicineUsage>> insert(
    _is.DatabaseSession session,
    List<MedicineUsage> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<MedicineUsage>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [MedicineUsage] and returns the inserted row.
  ///
  /// The returned [MedicineUsage] will have its `id` field set.
  Future<MedicineUsage> insertRow(
    _is.DatabaseSession session,
    MedicineUsage row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<MedicineUsage>(row, transaction: transaction);
  }

  /// Upserts all [MedicineUsage]s in the list and returns the resulting rows.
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
  /// The returned [MedicineUsage]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MedicineUsage>> upsert(
    _is.DatabaseSession session,
    List<MedicineUsage> rows, {
    required _is.ColumnSelections<MedicineUsageTable> conflictColumns,
    _is.ColumnSelections<MedicineUsageTable>? updateColumns,
    _is.WhereExpressionBuilder<MedicineUsageTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<MedicineUsage>(
      rows,
      conflictColumns: conflictColumns(MedicineUsage.t),
      updateColumns: updateColumns?.call(MedicineUsage.t),
      updateWhere: updateWhere?.call(MedicineUsage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [MedicineUsage] and returns the resulting row.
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
  /// The returned [MedicineUsage] will have its `id` field set.
  Future<MedicineUsage?> upsertRow(
    _is.DatabaseSession session,
    MedicineUsage row, {
    required _is.ColumnSelections<MedicineUsageTable> conflictColumns,
    _is.ColumnSelections<MedicineUsageTable>? updateColumns,
    _is.WhereExpressionBuilder<MedicineUsageTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<MedicineUsage>(
      row,
      conflictColumns: conflictColumns(MedicineUsage.t),
      updateColumns: updateColumns?.call(MedicineUsage.t),
      updateWhere: updateWhere?.call(MedicineUsage.t),
      transaction: transaction,
    );
  }

  /// Updates all [MedicineUsage]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MedicineUsage>> update(
    _is.DatabaseSession session,
    List<MedicineUsage> rows, {
    _is.ColumnSelections<MedicineUsageTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<MedicineUsage>(
      rows,
      columns: columns?.call(MedicineUsage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [MedicineUsage]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<MedicineUsage> updateRow(
    _is.DatabaseSession session,
    MedicineUsage row, {
    _is.ColumnSelections<MedicineUsageTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<MedicineUsage>(row, columns: columns?.call(MedicineUsage.t), transaction: transaction);
  }

  /// Updates a single [MedicineUsage] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<MedicineUsage?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<MedicineUsageUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<MedicineUsage>(
      id,
      columnValues: columnValues(MedicineUsage.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [MedicineUsage]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MedicineUsage>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<MedicineUsageUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<MedicineUsageTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MedicineUsageTable>? orderBy,
    _is.OrderByListBuilder<MedicineUsageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<MedicineUsage>(
      columnValues: columnValues(MedicineUsage.t.updateTable),
      where: where(MedicineUsage.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MedicineUsage.t),
      orderByList: orderByList?.call(MedicineUsage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [MedicineUsage]s in the list and returns the deleted rows.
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
  Future<List<MedicineUsage>> delete(
    _is.DatabaseSession session,
    List<MedicineUsage> rows, {
    _is.OrderByBuilder<MedicineUsageTable>? orderBy,
    _is.OrderByListBuilder<MedicineUsageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<MedicineUsage>(
      rows,
      orderBy: orderBy?.call(MedicineUsage.t),
      orderByList: orderByList?.call(MedicineUsage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [MedicineUsage].
  Future<MedicineUsage> deleteRow(
    _is.DatabaseSession session,
    MedicineUsage row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<MedicineUsage>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MedicineUsage>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MedicineUsageTable> where,
    _is.OrderByBuilder<MedicineUsageTable>? orderBy,
    _is.OrderByListBuilder<MedicineUsageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<MedicineUsage>(
      where: where(MedicineUsage.t),
      orderBy: orderBy?.call(MedicineUsage.t),
      orderByList: orderByList?.call(MedicineUsage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MedicineUsageTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<MedicineUsage>(where: where?.call(MedicineUsage.t), limit: limit, transaction: transaction);
  }

  /// Acquires row-level locks on [MedicineUsage] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MedicineUsageTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<MedicineUsage>(
      where: where(MedicineUsage.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
