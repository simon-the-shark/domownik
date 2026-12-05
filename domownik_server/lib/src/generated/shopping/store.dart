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

/// A store profile: sections in the order you walk through the store.
abstract class Store implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  Store._({this.id, this.spaceId, required this.name, required this.sectionOrder, required this.createdAt});

  factory Store({
    _is.UuidValue? id,
    int? spaceId,
    required String name,
    required String sectionOrder,
    required DateTime createdAt,
  }) = _StoreImpl;

  factory Store.fromJson(Map<String, dynamic> jsonSerialization) {
    return Store(
      id: jsonSerialization['id'] == null ? null : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      sectionOrder: jsonSerialization['sectionOrder'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = StoreTable();

  static const db = StoreRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  /// Comma-separated ShopSection names.
  String sectionOrder;

  DateTime createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [Store]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Store copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    String? sectionOrder,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Store',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'sectionOrder': sectionOrder,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Store',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'sectionOrder': sectionOrder,
      'createdAt': createdAt.toJson(),
    };
  }

  static StoreInclude include() {
    return StoreInclude._();
  }

  static StoreIncludeList includeList({
    _is.WhereExpressionBuilder<StoreTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoreTable>? orderBy,
    _is.OrderByListBuilder<StoreTable>? orderByList,
    StoreInclude? include,
  }) {
    return StoreIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Store.t),
      orderByList: orderByList?.call(Store.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StoreImpl extends Store {
  _StoreImpl({
    _is.UuidValue? id,
    int? spaceId,
    required String name,
    required String sectionOrder,
    required DateTime createdAt,
  }) : super._(id: id, spaceId: spaceId, name: name, sectionOrder: sectionOrder, createdAt: createdAt);

  /// Returns a shallow copy of this [Store]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Store copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    String? sectionOrder,
    DateTime? createdAt,
  }) {
    return Store(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      sectionOrder: sectionOrder ?? this.sectionOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class StoreUpdateTable extends _is.UpdateTable<StoreTable> {
  StoreUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(table.spaceId, value);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(table.name, value);

  _is.ColumnValue<String, String> sectionOrder(String value) => _is.ColumnValue(table.sectionOrder, value);

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) => _is.ColumnValue(table.createdAt, value);
}

class StoreTable extends _is.Table<_is.UuidValue?> {
  StoreTable({super.tableRelation}) : super(tableName: 'store') {
    updateTable = StoreUpdateTable(this);
    spaceId = _is.ColumnInt('spaceId', this);
    name = _is.ColumnString('name', this);
    sectionOrder = _is.ColumnString('sectionOrder', this);
    createdAt = _is.ColumnDateTime('createdAt', this);
  }

  late final StoreUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  late final _is.ColumnString name;

  /// Comma-separated ShopSection names.
  late final _is.ColumnString sectionOrder;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [id, spaceId, name, sectionOrder, createdAt];
}

class StoreInclude extends _is.IncludeObject {
  StoreInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => Store.t;
}

class StoreIncludeList extends _is.IncludeList {
  StoreIncludeList._({
    _is.WhereExpressionBuilder<StoreTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Store.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => Store.t;
}

class StoreRepository {
  const StoreRepository._();

  /// Returns a list of [Store]s matching the given query parameters.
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
  Future<List<Store>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoreTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoreTable>? orderBy,
    _is.OrderByListBuilder<StoreTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Store>(
      where: where?.call(Store.t),
      orderBy: orderBy?.call(Store.t),
      orderByList: orderByList?.call(Store.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Store]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Store.t`.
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
  _ida.Stream<List<Store>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoreTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoreTable>? orderBy,
    _is.OrderByListBuilder<StoreTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Store>(
      where: where?.call(Store.t),
      orderBy: orderBy?.call(Store.t),
      orderByList: orderByList?.call(Store.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Store] matching the given query parameters.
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
  Future<Store?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoreTable>? where,
    int? offset,
    _is.OrderByBuilder<StoreTable>? orderBy,
    _is.OrderByListBuilder<StoreTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Store>(
      where: where?.call(Store.t),
      orderBy: orderBy?.call(Store.t),
      orderByList: orderByList?.call(Store.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Store] by its [id] or null if no such row exists.
  Future<Store?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Store>(id, transaction: transaction, lockMode: lockMode, lockBehavior: lockBehavior);
  }

  /// Inserts all [Store]s in the list and returns the inserted rows.
  ///
  /// The returned [Store]s will have their `id` fields set.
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
  Future<List<Store>> insert(
    _is.DatabaseSession session,
    List<Store> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Store>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Store] and returns the inserted row.
  ///
  /// The returned [Store] will have its `id` field set.
  Future<Store> insertRow(_is.DatabaseSession session, Store row, {_is.Transaction? transaction}) async {
    return session.db.insertRow<Store>(row, transaction: transaction);
  }

  /// Upserts all [Store]s in the list and returns the resulting rows.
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
  /// The returned [Store]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Store>> upsert(
    _is.DatabaseSession session,
    List<Store> rows, {
    required _is.ColumnSelections<StoreTable> conflictColumns,
    _is.ColumnSelections<StoreTable>? updateColumns,
    _is.WhereExpressionBuilder<StoreTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Store>(
      rows,
      conflictColumns: conflictColumns(Store.t),
      updateColumns: updateColumns?.call(Store.t),
      updateWhere: updateWhere?.call(Store.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Store] and returns the resulting row.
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
  /// The returned [Store] will have its `id` field set.
  Future<Store?> upsertRow(
    _is.DatabaseSession session,
    Store row, {
    required _is.ColumnSelections<StoreTable> conflictColumns,
    _is.ColumnSelections<StoreTable>? updateColumns,
    _is.WhereExpressionBuilder<StoreTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Store>(
      row,
      conflictColumns: conflictColumns(Store.t),
      updateColumns: updateColumns?.call(Store.t),
      updateWhere: updateWhere?.call(Store.t),
      transaction: transaction,
    );
  }

  /// Updates all [Store]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Store>> update(
    _is.DatabaseSession session,
    List<Store> rows, {
    _is.ColumnSelections<StoreTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Store>(
      rows,
      columns: columns?.call(Store.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Store]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Store> updateRow(
    _is.DatabaseSession session,
    Store row, {
    _is.ColumnSelections<StoreTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Store>(row, columns: columns?.call(Store.t), transaction: transaction);
  }

  /// Updates a single [Store] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Store?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<StoreUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Store>(id, columnValues: columnValues(Store.t.updateTable), transaction: transaction);
  }

  /// Updates all [Store]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Store>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<StoreUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<StoreTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoreTable>? orderBy,
    _is.OrderByListBuilder<StoreTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Store>(
      columnValues: columnValues(Store.t.updateTable),
      where: where(Store.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Store.t),
      orderByList: orderByList?.call(Store.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Store]s in the list and returns the deleted rows.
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
  Future<List<Store>> delete(
    _is.DatabaseSession session,
    List<Store> rows, {
    _is.OrderByBuilder<StoreTable>? orderBy,
    _is.OrderByListBuilder<StoreTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Store>(
      rows,
      orderBy: orderBy?.call(Store.t),
      orderByList: orderByList?.call(Store.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Store].
  Future<Store> deleteRow(_is.DatabaseSession session, Store row, {_is.Transaction? transaction}) async {
    return session.db.deleteRow<Store>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Store>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StoreTable> where,
    _is.OrderByBuilder<StoreTable>? orderBy,
    _is.OrderByListBuilder<StoreTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Store>(
      where: where(Store.t),
      orderBy: orderBy?.call(Store.t),
      orderByList: orderByList?.call(Store.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoreTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Store>(where: where?.call(Store.t), limit: limit, transaction: transaction);
  }

  /// Acquires row-level locks on [Store] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StoreTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Store>(
      where: where(Store.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
