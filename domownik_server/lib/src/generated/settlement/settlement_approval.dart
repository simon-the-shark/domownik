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

/// One person's approval of a month's balance. The month closes when both approve the same balance.
abstract class SettlementApproval implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  SettlementApproval._({
    this.id,
    this.spaceId,
    required this.month,
    required this.memberId,
    required this.balanceA,
    required this.approvedAt,
  });

  factory SettlementApproval({
    _is.UuidValue? id,
    int? spaceId,
    required String month,
    required _is.UuidValue memberId,
    required int balanceA,
    required DateTime approvedAt,
  }) = _SettlementApprovalImpl;

  factory SettlementApproval.fromJson(Map<String, dynamic> jsonSerialization) {
    return SettlementApproval(
      id: jsonSerialization['id'] == null ? null : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      month: jsonSerialization['month'] as String,
      memberId: _is.UuidValueJsonExtension.fromJson(jsonSerialization['memberId']),
      balanceA: jsonSerialization['balanceA'] as int,
      approvedAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['approvedAt']),
    );
  }

  static final t = SettlementApprovalTable();

  static const db = SettlementApprovalRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  /// "2026-11".
  String month;

  _is.UuidValue memberId;

  /// The balance (grosze, positive: B transfers to A) the person saw when approving.
  int balanceA;

  DateTime approvedAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [SettlementApproval]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  SettlementApproval copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    String? month,
    _is.UuidValue? memberId,
    int? balanceA,
    DateTime? approvedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SettlementApproval',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'month': month,
      'memberId': memberId.toJson(),
      'balanceA': balanceA,
      'approvedAt': approvedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SettlementApproval',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'month': month,
      'memberId': memberId.toJson(),
      'balanceA': balanceA,
      'approvedAt': approvedAt.toJson(),
    };
  }

  static SettlementApprovalInclude include() {
    return SettlementApprovalInclude._();
  }

  static SettlementApprovalIncludeList includeList({
    _is.WhereExpressionBuilder<SettlementApprovalTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SettlementApprovalTable>? orderBy,
    _is.OrderByListBuilder<SettlementApprovalTable>? orderByList,
    SettlementApprovalInclude? include,
  }) {
    return SettlementApprovalIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SettlementApproval.t),
      orderByList: orderByList?.call(SettlementApproval.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SettlementApprovalImpl extends SettlementApproval {
  _SettlementApprovalImpl({
    _is.UuidValue? id,
    int? spaceId,
    required String month,
    required _is.UuidValue memberId,
    required int balanceA,
    required DateTime approvedAt,
  }) : super._(id: id, spaceId: spaceId, month: month, memberId: memberId, balanceA: balanceA, approvedAt: approvedAt);

  /// Returns a shallow copy of this [SettlementApproval]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  SettlementApproval copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? month,
    _is.UuidValue? memberId,
    int? balanceA,
    DateTime? approvedAt,
  }) {
    return SettlementApproval(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      month: month ?? this.month,
      memberId: memberId ?? this.memberId,
      balanceA: balanceA ?? this.balanceA,
      approvedAt: approvedAt ?? this.approvedAt,
    );
  }
}

class SettlementApprovalUpdateTable extends _is.UpdateTable<SettlementApprovalTable> {
  SettlementApprovalUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(table.spaceId, value);

  _is.ColumnValue<String, String> month(String value) => _is.ColumnValue(table.month, value);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> memberId(_is.UuidValue value) => _is.ColumnValue(table.memberId, value);

  _is.ColumnValue<int, int> balanceA(int value) => _is.ColumnValue(table.balanceA, value);

  _is.ColumnValue<DateTime, DateTime> approvedAt(DateTime value) => _is.ColumnValue(table.approvedAt, value);
}

class SettlementApprovalTable extends _is.Table<_is.UuidValue?> {
  SettlementApprovalTable({super.tableRelation}) : super(tableName: 'settlement_approval') {
    updateTable = SettlementApprovalUpdateTable(this);
    spaceId = _is.ColumnInt('spaceId', this);
    month = _is.ColumnString('month', this);
    memberId = _is.ColumnUuid('memberId', this);
    balanceA = _is.ColumnInt('balanceA', this);
    approvedAt = _is.ColumnDateTime('approvedAt', this);
  }

  late final SettlementApprovalUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  /// "2026-11".
  late final _is.ColumnString month;

  late final _is.ColumnUuid memberId;

  /// The balance (grosze, positive: B transfers to A) the person saw when approving.
  late final _is.ColumnInt balanceA;

  late final _is.ColumnDateTime approvedAt;

  @override
  List<_is.Column> get columns => [id, spaceId, month, memberId, balanceA, approvedAt];
}

class SettlementApprovalInclude extends _is.IncludeObject {
  SettlementApprovalInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => SettlementApproval.t;
}

class SettlementApprovalIncludeList extends _is.IncludeList {
  SettlementApprovalIncludeList._({
    _is.WhereExpressionBuilder<SettlementApprovalTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SettlementApproval.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => SettlementApproval.t;
}

class SettlementApprovalRepository {
  const SettlementApprovalRepository._();

  /// Returns a list of [SettlementApproval]s matching the given query parameters.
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
  Future<List<SettlementApproval>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SettlementApprovalTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SettlementApprovalTable>? orderBy,
    _is.OrderByListBuilder<SettlementApprovalTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<SettlementApproval>(
      where: where?.call(SettlementApproval.t),
      orderBy: orderBy?.call(SettlementApproval.t),
      orderByList: orderByList?.call(SettlementApproval.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [SettlementApproval]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `SettlementApproval.t`.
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
  _ida.Stream<List<SettlementApproval>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SettlementApprovalTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SettlementApprovalTable>? orderBy,
    _is.OrderByListBuilder<SettlementApprovalTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<SettlementApproval>(
      where: where?.call(SettlementApproval.t),
      orderBy: orderBy?.call(SettlementApproval.t),
      orderByList: orderByList?.call(SettlementApproval.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [SettlementApproval] matching the given query parameters.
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
  Future<SettlementApproval?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SettlementApprovalTable>? where,
    int? offset,
    _is.OrderByBuilder<SettlementApprovalTable>? orderBy,
    _is.OrderByListBuilder<SettlementApprovalTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<SettlementApproval>(
      where: where?.call(SettlementApproval.t),
      orderBy: orderBy?.call(SettlementApproval.t),
      orderByList: orderByList?.call(SettlementApproval.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [SettlementApproval] by its [id] or null if no such row exists.
  Future<SettlementApproval?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<SettlementApproval>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [SettlementApproval]s in the list and returns the inserted rows.
  ///
  /// The returned [SettlementApproval]s will have their `id` fields set.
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
  Future<List<SettlementApproval>> insert(
    _is.DatabaseSession session,
    List<SettlementApproval> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<SettlementApproval>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [SettlementApproval] and returns the inserted row.
  ///
  /// The returned [SettlementApproval] will have its `id` field set.
  Future<SettlementApproval> insertRow(
    _is.DatabaseSession session,
    SettlementApproval row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<SettlementApproval>(row, transaction: transaction);
  }

  /// Upserts all [SettlementApproval]s in the list and returns the resulting rows.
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
  /// The returned [SettlementApproval]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SettlementApproval>> upsert(
    _is.DatabaseSession session,
    List<SettlementApproval> rows, {
    required _is.ColumnSelections<SettlementApprovalTable> conflictColumns,
    _is.ColumnSelections<SettlementApprovalTable>? updateColumns,
    _is.WhereExpressionBuilder<SettlementApprovalTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<SettlementApproval>(
      rows,
      conflictColumns: conflictColumns(SettlementApproval.t),
      updateColumns: updateColumns?.call(SettlementApproval.t),
      updateWhere: updateWhere?.call(SettlementApproval.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [SettlementApproval] and returns the resulting row.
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
  /// The returned [SettlementApproval] will have its `id` field set.
  Future<SettlementApproval?> upsertRow(
    _is.DatabaseSession session,
    SettlementApproval row, {
    required _is.ColumnSelections<SettlementApprovalTable> conflictColumns,
    _is.ColumnSelections<SettlementApprovalTable>? updateColumns,
    _is.WhereExpressionBuilder<SettlementApprovalTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<SettlementApproval>(
      row,
      conflictColumns: conflictColumns(SettlementApproval.t),
      updateColumns: updateColumns?.call(SettlementApproval.t),
      updateWhere: updateWhere?.call(SettlementApproval.t),
      transaction: transaction,
    );
  }

  /// Updates all [SettlementApproval]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SettlementApproval>> update(
    _is.DatabaseSession session,
    List<SettlementApproval> rows, {
    _is.ColumnSelections<SettlementApprovalTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<SettlementApproval>(
      rows,
      columns: columns?.call(SettlementApproval.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [SettlementApproval]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SettlementApproval> updateRow(
    _is.DatabaseSession session,
    SettlementApproval row, {
    _is.ColumnSelections<SettlementApprovalTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<SettlementApproval>(
      row,
      columns: columns?.call(SettlementApproval.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SettlementApproval] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SettlementApproval?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<SettlementApprovalUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<SettlementApproval>(
      id,
      columnValues: columnValues(SettlementApproval.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SettlementApproval]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SettlementApproval>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<SettlementApprovalUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<SettlementApprovalTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SettlementApprovalTable>? orderBy,
    _is.OrderByListBuilder<SettlementApprovalTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<SettlementApproval>(
      columnValues: columnValues(SettlementApproval.t.updateTable),
      where: where(SettlementApproval.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SettlementApproval.t),
      orderByList: orderByList?.call(SettlementApproval.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [SettlementApproval]s in the list and returns the deleted rows.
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
  Future<List<SettlementApproval>> delete(
    _is.DatabaseSession session,
    List<SettlementApproval> rows, {
    _is.OrderByBuilder<SettlementApprovalTable>? orderBy,
    _is.OrderByListBuilder<SettlementApprovalTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<SettlementApproval>(
      rows,
      orderBy: orderBy?.call(SettlementApproval.t),
      orderByList: orderByList?.call(SettlementApproval.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [SettlementApproval].
  Future<SettlementApproval> deleteRow(
    _is.DatabaseSession session,
    SettlementApproval row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<SettlementApproval>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SettlementApproval>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SettlementApprovalTable> where,
    _is.OrderByBuilder<SettlementApprovalTable>? orderBy,
    _is.OrderByListBuilder<SettlementApprovalTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<SettlementApproval>(
      where: where(SettlementApproval.t),
      orderBy: orderBy?.call(SettlementApproval.t),
      orderByList: orderByList?.call(SettlementApproval.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SettlementApprovalTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<SettlementApproval>(
      where: where?.call(SettlementApproval.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [SettlementApproval] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SettlementApprovalTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<SettlementApproval>(
      where: where(SettlementApproval.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
