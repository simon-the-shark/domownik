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

/// A household shared by its members. Every other synced record belongs to its shared space.
abstract class Household implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  Household._({
    this.id,
    this.spaceId,
    required this.name,
    required this.createdAt,
    this.spaceUuid,
    int? ratioA,
    this.googleCalendarId,
  }) : ratioA = ratioA ?? 5000;

  factory Household({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    required DateTime createdAt,
    _isc.UuidValue? spaceUuid,
    int? ratioA,
    String? googleCalendarId,
  }) = _HouseholdImpl;

  factory Household.fromJson(Map<String, dynamic> jsonSerialization) {
    return Household(
      id: jsonSerialization['id'] == null ? null : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      spaceUuid: jsonSerialization['spaceUuid'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['spaceUuid']),
      ratioA: jsonSerialization['ratioA'] as int?,
      googleCalendarId: jsonSerialization['googleCalendarId'] as String?,
    );
  }

  static final t = HouseholdTable();

  static const db = HouseholdRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  DateTime createdAt;

  /// The shared offline-sync space of the household (created on the server, see HouseholdEndpoint).
  _isc.UuidValue? spaceUuid;

  /// Person A's share of shared expenses in basis points (6000 = 60/40).
  int ratioA;

  /// The shared "Dom" calendar in Google, on the founder's account and shared with the other person.
  String? googleCalendarId;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [Household]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Household copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    DateTime? createdAt,
    _isc.UuidValue? spaceUuid = const _isc.$UndefinedUuidValue(),
    int? ratioA,
    String? googleCalendarId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Household',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'createdAt': createdAt.toJson(),
      if (spaceUuid != null) 'spaceUuid': spaceUuid?.toJson(),
      'ratioA': ratioA,
      if (googleCalendarId != null) 'googleCalendarId': googleCalendarId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Household',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'createdAt': createdAt.toJson(),
      if (spaceUuid != null) 'spaceUuid': spaceUuid?.toJson(),
      'ratioA': ratioA,
      if (googleCalendarId != null) 'googleCalendarId': googleCalendarId,
    };
  }

  static HouseholdInclude include() {
    return HouseholdInclude._();
  }

  static HouseholdIncludeList includeList({
    _isd.WhereExpressionBuilder<HouseholdTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<HouseholdTable>? orderBy,
    _isd.OrderByListBuilder<HouseholdTable>? orderByList,
    HouseholdInclude? include,
  }) {
    return HouseholdIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Household.t),
      orderByList: orderByList?.call(Household.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _HouseholdImpl extends Household {
  _HouseholdImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    required DateTime createdAt,
    _isc.UuidValue? spaceUuid,
    int? ratioA,
    String? googleCalendarId,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         createdAt: createdAt,
         spaceUuid: spaceUuid,
         ratioA: ratioA,
         googleCalendarId: googleCalendarId,
       );

  /// Returns a shallow copy of this [Household]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Household copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    DateTime? createdAt,
    _isc.UuidValue? spaceUuid = const _isc.$UndefinedUuidValue(),
    int? ratioA,
    Object? googleCalendarId = _Undefined,
  }) {
    return Household(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      spaceUuid: spaceUuid is _isc.UndefinedSentinel ? this.spaceUuid : spaceUuid,
      ratioA: ratioA ?? this.ratioA,
      googleCalendarId: googleCalendarId is String? ? googleCalendarId : this.googleCalendarId,
    );
  }
}

class HouseholdUpdateTable extends _isd.UpdateTable<HouseholdTable> {
  HouseholdUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(table.spaceId, value);

  _isd.ColumnValue<String, String> name(String value) => _isd.ColumnValue(table.name, value);

  _isd.ColumnValue<DateTime, DateTime> createdAt(DateTime value) => _isd.ColumnValue(table.createdAt, value);

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> spaceUuid(_isc.UuidValue? value) =>
      _isd.ColumnValue(table.spaceUuid, value);

  _isd.ColumnValue<int, int> ratioA(int value) => _isd.ColumnValue(table.ratioA, value);

  _isd.ColumnValue<String, String> googleCalendarId(String? value) => _isd.ColumnValue(table.googleCalendarId, value);
}

class HouseholdTable extends _isd.Table<_isc.UuidValue?> {
  HouseholdTable({super.tableRelation}) : super(tableName: 'household') {
    updateTable = HouseholdUpdateTable(this);
    spaceId = _isd.ColumnInt('spaceId', this);
    name = _isd.ColumnString('name', this);
    createdAt = _isd.ColumnDateTime('createdAt', this);
    spaceUuid = _isd.ColumnUuid('spaceUuid', this);
    ratioA = _isd.ColumnInt('ratioA', this, hasDefault: true);
    googleCalendarId = _isd.ColumnString('googleCalendarId', this);
  }

  late final HouseholdUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString name;

  late final _isd.ColumnDateTime createdAt;

  /// The shared offline-sync space of the household (created on the server, see HouseholdEndpoint).
  late final _isd.ColumnUuid spaceUuid;

  /// Person A's share of shared expenses in basis points (6000 = 60/40).
  late final _isd.ColumnInt ratioA;

  /// The shared "Dom" calendar in Google, on the founder's account and shared with the other person.
  late final _isd.ColumnString googleCalendarId;

  @override
  List<_isd.Column> get columns => [id, spaceId, name, createdAt, spaceUuid, ratioA, googleCalendarId];
}

class HouseholdInclude extends _isd.IncludeObject {
  HouseholdInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Household.t;
}

class HouseholdIncludeList extends _isd.IncludeList {
  HouseholdIncludeList._({
    _isd.WhereExpressionBuilder<HouseholdTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Household.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Household.t;
}

class HouseholdRepository {
  const HouseholdRepository._();

  /// Returns a list of [Household]s matching the given query parameters.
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
  Future<List<Household>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<HouseholdTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<HouseholdTable>? orderBy,
    _isd.OrderByListBuilder<HouseholdTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Household>(
      where: where?.call(Household.t),
      orderBy: orderBy?.call(Household.t),
      orderByList: orderByList?.call(Household.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Household]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Household.t`.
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
  _ida.Stream<List<Household>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<HouseholdTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<HouseholdTable>? orderBy,
    _isd.OrderByListBuilder<HouseholdTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Household>(
      where: where?.call(Household.t),
      orderBy: orderBy?.call(Household.t),
      orderByList: orderByList?.call(Household.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Household] matching the given query parameters.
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
  Future<Household?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<HouseholdTable>? where,
    int? offset,
    _isd.OrderByBuilder<HouseholdTable>? orderBy,
    _isd.OrderByListBuilder<HouseholdTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Household>(
      where: where?.call(Household.t),
      orderBy: orderBy?.call(Household.t),
      orderByList: orderByList?.call(Household.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Household] by its [id] or null if no such row exists.
  Future<Household?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Household>(id, transaction: transaction, lockMode: lockMode, lockBehavior: lockBehavior);
  }

  /// Inserts all [Household]s in the list and returns the inserted rows.
  ///
  /// The returned [Household]s will have their `id` fields set.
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
  Future<List<Household>> insert(
    _isd.DatabaseSession session,
    List<Household> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Household>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Household] and returns the inserted row.
  ///
  /// The returned [Household] will have its `id` field set.
  Future<Household> insertRow(_isd.DatabaseSession session, Household row, {_isd.Transaction? transaction}) async {
    return session.db.insertRow<Household>(row, transaction: transaction);
  }

  /// Upserts all [Household]s in the list and returns the resulting rows.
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
  /// The returned [Household]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Household>> upsert(
    _isd.DatabaseSession session,
    List<Household> rows, {
    required _isd.ColumnSelections<HouseholdTable> conflictColumns,
    _isd.ColumnSelections<HouseholdTable>? updateColumns,
    _isd.WhereExpressionBuilder<HouseholdTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Household>(
      rows,
      conflictColumns: conflictColumns(Household.t),
      updateColumns: updateColumns?.call(Household.t),
      updateWhere: updateWhere?.call(Household.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Household] and returns the resulting row.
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
  /// The returned [Household] will have its `id` field set.
  Future<Household?> upsertRow(
    _isd.DatabaseSession session,
    Household row, {
    required _isd.ColumnSelections<HouseholdTable> conflictColumns,
    _isd.ColumnSelections<HouseholdTable>? updateColumns,
    _isd.WhereExpressionBuilder<HouseholdTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Household>(
      row,
      conflictColumns: conflictColumns(Household.t),
      updateColumns: updateColumns?.call(Household.t),
      updateWhere: updateWhere?.call(Household.t),
      transaction: transaction,
    );
  }

  /// Updates all [Household]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Household>> update(
    _isd.DatabaseSession session,
    List<Household> rows, {
    _isd.ColumnSelections<HouseholdTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Household>(
      rows,
      columns: columns?.call(Household.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Household]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Household> updateRow(
    _isd.DatabaseSession session,
    Household row, {
    _isd.ColumnSelections<HouseholdTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<Household>(row, columns: columns?.call(Household.t), transaction: transaction);
  }

  /// Updates a single [Household] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Household?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<HouseholdUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<Household>(
      id,
      columnValues: columnValues(Household.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Household]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Household>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<HouseholdUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<HouseholdTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<HouseholdTable>? orderBy,
    _isd.OrderByListBuilder<HouseholdTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Household>(
      columnValues: columnValues(Household.t.updateTable),
      where: where(Household.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Household.t),
      orderByList: orderByList?.call(Household.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Household]s in the list and returns the deleted rows.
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
  Future<List<Household>> delete(
    _isd.DatabaseSession session,
    List<Household> rows, {
    _isd.OrderByBuilder<HouseholdTable>? orderBy,
    _isd.OrderByListBuilder<HouseholdTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Household>(
      rows,
      orderBy: orderBy?.call(Household.t),
      orderByList: orderByList?.call(Household.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Household].
  Future<Household> deleteRow(_isd.DatabaseSession session, Household row, {_isd.Transaction? transaction}) async {
    return session.db.deleteRow<Household>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Household>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<HouseholdTable> where,
    _isd.OrderByBuilder<HouseholdTable>? orderBy,
    _isd.OrderByListBuilder<HouseholdTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Household>(
      where: where(Household.t),
      orderBy: orderBy?.call(Household.t),
      orderByList: orderByList?.call(Household.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<HouseholdTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<Household>(where: where?.call(Household.t), limit: limit, transaction: transaction);
  }

  /// Acquires row-level locks on [Household] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<HouseholdTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Household>(
      where: where(Household.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
