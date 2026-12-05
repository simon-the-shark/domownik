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

/// A purchase of a diabetes supply and how long it lasts.
abstract class MedicinePurchase implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  MedicinePurchase._({
    this.id,
    this.spaceId,
    required this.medicineId,
    required this.purchasedOn,
    this.quantity,
    required this.coverageDays,
    this.units,
    this.purchasedBy,
  });

  factory MedicinePurchase({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue medicineId,
    required DateTime purchasedOn,
    String? quantity,
    required int coverageDays,
    int? units,
    _isc.UuidValue? purchasedBy,
  }) = _MedicinePurchaseImpl;

  factory MedicinePurchase.fromJson(Map<String, dynamic> jsonSerialization) {
    return MedicinePurchase(
      id: jsonSerialization['id'] == null ? null : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      medicineId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['medicineId']),
      purchasedOn: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['purchasedOn']),
      quantity: jsonSerialization['quantity'] as String?,
      coverageDays: jsonSerialization['coverageDays'] as int,
      units: jsonSerialization['units'] as int?,
      purchasedBy: jsonSerialization['purchasedBy'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['purchasedBy']),
    );
  }

  static final t = MedicinePurchaseTable();

  static const db = MedicinePurchaseRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  _isc.UuidValue medicineId;

  DateTime purchasedOn;

  String? quantity;

  int coverageDays;

  /// Units bought, added to Medicine.stock.
  int? units;

  _isc.UuidValue? purchasedBy;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [MedicinePurchase]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MedicinePurchase copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    _isc.UuidValue? medicineId,
    DateTime? purchasedOn,
    String? quantity,
    int? coverageDays,
    int? units,
    _isc.UuidValue? purchasedBy = const _isc.$UndefinedUuidValue(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MedicinePurchase',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'medicineId': medicineId.toJson(),
      'purchasedOn': purchasedOn.toJson(),
      if (quantity != null) 'quantity': quantity,
      'coverageDays': coverageDays,
      if (units != null) 'units': units,
      if (purchasedBy != null) 'purchasedBy': purchasedBy?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MedicinePurchase',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'medicineId': medicineId.toJson(),
      'purchasedOn': purchasedOn.toJson(),
      if (quantity != null) 'quantity': quantity,
      'coverageDays': coverageDays,
      if (units != null) 'units': units,
      if (purchasedBy != null) 'purchasedBy': purchasedBy?.toJson(),
    };
  }

  static MedicinePurchaseInclude include() {
    return MedicinePurchaseInclude._();
  }

  static MedicinePurchaseIncludeList includeList({
    _isd.WhereExpressionBuilder<MedicinePurchaseTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<MedicinePurchaseTable>? orderBy,
    _isd.OrderByListBuilder<MedicinePurchaseTable>? orderByList,
    MedicinePurchaseInclude? include,
  }) {
    return MedicinePurchaseIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MedicinePurchase.t),
      orderByList: orderByList?.call(MedicinePurchase.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MedicinePurchaseImpl extends MedicinePurchase {
  _MedicinePurchaseImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue medicineId,
    required DateTime purchasedOn,
    String? quantity,
    required int coverageDays,
    int? units,
    _isc.UuidValue? purchasedBy,
  }) : super._(
         id: id,
         spaceId: spaceId,
         medicineId: medicineId,
         purchasedOn: purchasedOn,
         quantity: quantity,
         coverageDays: coverageDays,
         units: units,
         purchasedBy: purchasedBy,
       );

  /// Returns a shallow copy of this [MedicinePurchase]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MedicinePurchase copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _isc.UuidValue? medicineId,
    DateTime? purchasedOn,
    Object? quantity = _Undefined,
    int? coverageDays,
    Object? units = _Undefined,
    _isc.UuidValue? purchasedBy = const _isc.$UndefinedUuidValue(),
  }) {
    return MedicinePurchase(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      medicineId: medicineId ?? this.medicineId,
      purchasedOn: purchasedOn ?? this.purchasedOn,
      quantity: quantity is String? ? quantity : this.quantity,
      coverageDays: coverageDays ?? this.coverageDays,
      units: units is int? ? units : this.units,
      purchasedBy: purchasedBy is _isc.UndefinedSentinel ? this.purchasedBy : purchasedBy,
    );
  }
}

class MedicinePurchaseUpdateTable extends _isd.UpdateTable<MedicinePurchaseTable> {
  MedicinePurchaseUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(table.spaceId, value);

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> medicineId(_isc.UuidValue value) =>
      _isd.ColumnValue(table.medicineId, value);

  _isd.ColumnValue<DateTime, DateTime> purchasedOn(DateTime value) => _isd.ColumnValue(table.purchasedOn, value);

  _isd.ColumnValue<String, String> quantity(String? value) => _isd.ColumnValue(table.quantity, value);

  _isd.ColumnValue<int, int> coverageDays(int value) => _isd.ColumnValue(table.coverageDays, value);

  _isd.ColumnValue<int, int> units(int? value) => _isd.ColumnValue(table.units, value);

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> purchasedBy(_isc.UuidValue? value) =>
      _isd.ColumnValue(table.purchasedBy, value);
}

class MedicinePurchaseTable extends _isd.Table<_isc.UuidValue?> {
  MedicinePurchaseTable({super.tableRelation}) : super(tableName: 'medicine_purchase') {
    updateTable = MedicinePurchaseUpdateTable(this);
    spaceId = _isd.ColumnInt('spaceId', this);
    medicineId = _isd.ColumnUuid('medicineId', this);
    purchasedOn = _isd.ColumnDateTime('purchasedOn', this);
    quantity = _isd.ColumnString('quantity', this);
    coverageDays = _isd.ColumnInt('coverageDays', this);
    units = _isd.ColumnInt('units', this);
    purchasedBy = _isd.ColumnUuid('purchasedBy', this);
  }

  late final MedicinePurchaseUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnUuid medicineId;

  late final _isd.ColumnDateTime purchasedOn;

  late final _isd.ColumnString quantity;

  late final _isd.ColumnInt coverageDays;

  /// Units bought, added to Medicine.stock.
  late final _isd.ColumnInt units;

  late final _isd.ColumnUuid purchasedBy;

  @override
  List<_isd.Column> get columns => [id, spaceId, medicineId, purchasedOn, quantity, coverageDays, units, purchasedBy];
}

class MedicinePurchaseInclude extends _isd.IncludeObject {
  MedicinePurchaseInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => MedicinePurchase.t;
}

class MedicinePurchaseIncludeList extends _isd.IncludeList {
  MedicinePurchaseIncludeList._({
    _isd.WhereExpressionBuilder<MedicinePurchaseTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(MedicinePurchase.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => MedicinePurchase.t;
}

class MedicinePurchaseRepository {
  const MedicinePurchaseRepository._();

  /// Returns a list of [MedicinePurchase]s matching the given query parameters.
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
  Future<List<MedicinePurchase>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<MedicinePurchaseTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<MedicinePurchaseTable>? orderBy,
    _isd.OrderByListBuilder<MedicinePurchaseTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<MedicinePurchase>(
      where: where?.call(MedicinePurchase.t),
      orderBy: orderBy?.call(MedicinePurchase.t),
      orderByList: orderByList?.call(MedicinePurchase.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [MedicinePurchase]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `MedicinePurchase.t`.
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
  _ida.Stream<List<MedicinePurchase>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<MedicinePurchaseTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<MedicinePurchaseTable>? orderBy,
    _isd.OrderByListBuilder<MedicinePurchaseTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<MedicinePurchase>(
      where: where?.call(MedicinePurchase.t),
      orderBy: orderBy?.call(MedicinePurchase.t),
      orderByList: orderByList?.call(MedicinePurchase.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [MedicinePurchase] matching the given query parameters.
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
  Future<MedicinePurchase?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<MedicinePurchaseTable>? where,
    int? offset,
    _isd.OrderByBuilder<MedicinePurchaseTable>? orderBy,
    _isd.OrderByListBuilder<MedicinePurchaseTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<MedicinePurchase>(
      where: where?.call(MedicinePurchase.t),
      orderBy: orderBy?.call(MedicinePurchase.t),
      orderByList: orderByList?.call(MedicinePurchase.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [MedicinePurchase] by its [id] or null if no such row exists.
  Future<MedicinePurchase?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<MedicinePurchase>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [MedicinePurchase]s in the list and returns the inserted rows.
  ///
  /// The returned [MedicinePurchase]s will have their `id` fields set.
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
  Future<List<MedicinePurchase>> insert(
    _isd.DatabaseSession session,
    List<MedicinePurchase> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<MedicinePurchase>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [MedicinePurchase] and returns the inserted row.
  ///
  /// The returned [MedicinePurchase] will have its `id` field set.
  Future<MedicinePurchase> insertRow(
    _isd.DatabaseSession session,
    MedicinePurchase row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<MedicinePurchase>(row, transaction: transaction);
  }

  /// Upserts all [MedicinePurchase]s in the list and returns the resulting rows.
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
  /// The returned [MedicinePurchase]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MedicinePurchase>> upsert(
    _isd.DatabaseSession session,
    List<MedicinePurchase> rows, {
    required _isd.ColumnSelections<MedicinePurchaseTable> conflictColumns,
    _isd.ColumnSelections<MedicinePurchaseTable>? updateColumns,
    _isd.WhereExpressionBuilder<MedicinePurchaseTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<MedicinePurchase>(
      rows,
      conflictColumns: conflictColumns(MedicinePurchase.t),
      updateColumns: updateColumns?.call(MedicinePurchase.t),
      updateWhere: updateWhere?.call(MedicinePurchase.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [MedicinePurchase] and returns the resulting row.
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
  /// The returned [MedicinePurchase] will have its `id` field set.
  Future<MedicinePurchase?> upsertRow(
    _isd.DatabaseSession session,
    MedicinePurchase row, {
    required _isd.ColumnSelections<MedicinePurchaseTable> conflictColumns,
    _isd.ColumnSelections<MedicinePurchaseTable>? updateColumns,
    _isd.WhereExpressionBuilder<MedicinePurchaseTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<MedicinePurchase>(
      row,
      conflictColumns: conflictColumns(MedicinePurchase.t),
      updateColumns: updateColumns?.call(MedicinePurchase.t),
      updateWhere: updateWhere?.call(MedicinePurchase.t),
      transaction: transaction,
    );
  }

  /// Updates all [MedicinePurchase]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MedicinePurchase>> update(
    _isd.DatabaseSession session,
    List<MedicinePurchase> rows, {
    _isd.ColumnSelections<MedicinePurchaseTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<MedicinePurchase>(
      rows,
      columns: columns?.call(MedicinePurchase.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [MedicinePurchase]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<MedicinePurchase> updateRow(
    _isd.DatabaseSession session,
    MedicinePurchase row, {
    _isd.ColumnSelections<MedicinePurchaseTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<MedicinePurchase>(
      row,
      columns: columns?.call(MedicinePurchase.t),
      transaction: transaction,
    );
  }

  /// Updates a single [MedicinePurchase] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<MedicinePurchase?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<MedicinePurchaseUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<MedicinePurchase>(
      id,
      columnValues: columnValues(MedicinePurchase.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [MedicinePurchase]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MedicinePurchase>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<MedicinePurchaseUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<MedicinePurchaseTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<MedicinePurchaseTable>? orderBy,
    _isd.OrderByListBuilder<MedicinePurchaseTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<MedicinePurchase>(
      columnValues: columnValues(MedicinePurchase.t.updateTable),
      where: where(MedicinePurchase.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MedicinePurchase.t),
      orderByList: orderByList?.call(MedicinePurchase.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [MedicinePurchase]s in the list and returns the deleted rows.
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
  Future<List<MedicinePurchase>> delete(
    _isd.DatabaseSession session,
    List<MedicinePurchase> rows, {
    _isd.OrderByBuilder<MedicinePurchaseTable>? orderBy,
    _isd.OrderByListBuilder<MedicinePurchaseTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<MedicinePurchase>(
      rows,
      orderBy: orderBy?.call(MedicinePurchase.t),
      orderByList: orderByList?.call(MedicinePurchase.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [MedicinePurchase].
  Future<MedicinePurchase> deleteRow(
    _isd.DatabaseSession session,
    MedicinePurchase row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<MedicinePurchase>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MedicinePurchase>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<MedicinePurchaseTable> where,
    _isd.OrderByBuilder<MedicinePurchaseTable>? orderBy,
    _isd.OrderByListBuilder<MedicinePurchaseTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<MedicinePurchase>(
      where: where(MedicinePurchase.t),
      orderBy: orderBy?.call(MedicinePurchase.t),
      orderByList: orderByList?.call(MedicinePurchase.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<MedicinePurchaseTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<MedicinePurchase>(
      where: where?.call(MedicinePurchase.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [MedicinePurchase] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<MedicinePurchaseTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<MedicinePurchase>(
      where: where(MedicinePurchase.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
