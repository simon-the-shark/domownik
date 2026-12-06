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

import 'package:domownik_server/src/generated/protocol.dart' as _itkf5ts8;
import 'package:serverpod/serverpod.dart' as _is;

/// The household e-mail address. Server only: the address is the IMAP mailbox's plus alias with [code].
abstract class HouseholdMailbox implements _is.TableRow<int?>, _is.ProtocolSerialization {
  HouseholdMailbox._({
    this.id,
    required this.spaceUuid,
    required this.code,
    required this.ownerUserId,
    required this.trustedSenders,
    required this.createdAt,
  });

  factory HouseholdMailbox({
    int? id,
    required _is.UuidValue spaceUuid,
    required String code,
    required _is.UuidValue ownerUserId,
    required List<String> trustedSenders,
    required DateTime createdAt,
  }) = _HouseholdMailboxImpl;

  factory HouseholdMailbox.fromJson(Map<String, dynamic> jsonSerialization) {
    return HouseholdMailbox(
      id: jsonSerialization['id'] as int?,
      spaceUuid: _is.UuidValueJsonExtension.fromJson(jsonSerialization['spaceUuid']),
      code: jsonSerialization['code'] as String,
      ownerUserId: _is.UuidValueJsonExtension.fromJson(jsonSerialization['ownerUserId']),
      trustedSenders: _itkf5ts8.Protocol().deserialize<List<String>>(jsonSerialization['trustedSenders']),
      createdAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = HouseholdMailboxTable();

  static const db = HouseholdMailboxRepository._();

  @override
  int? id;

  _is.UuidValue spaceUuid;

  /// Lowercase alias, the part after "+" in the address.
  String code;

  /// Member whose identity the server uses to write delivered messages into the household space.
  _is.UuidValue ownerUserId;

  /// Addresses allowed to send besides your own accounts (automatic forwarding from suppliers).
  List<String> trustedSenders;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [HouseholdMailbox]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  HouseholdMailbox copyWith({
    int? id,
    _is.UuidValue? spaceUuid,
    String? code,
    _is.UuidValue? ownerUserId,
    List<String>? trustedSenders,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HouseholdMailbox',
      if (id != null) 'id': id,
      'spaceUuid': spaceUuid.toJson(),
      'code': code,
      'ownerUserId': ownerUserId.toJson(),
      'trustedSenders': trustedSenders.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'HouseholdMailbox',
      if (id != null) 'id': id,
      'spaceUuid': spaceUuid.toJson(),
      'code': code,
      'ownerUserId': ownerUserId.toJson(),
      'trustedSenders': trustedSenders.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  static HouseholdMailboxInclude include() {
    return HouseholdMailboxInclude._();
  }

  static HouseholdMailboxIncludeList includeList({
    _is.WhereExpressionBuilder<HouseholdMailboxTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HouseholdMailboxTable>? orderBy,
    _is.OrderByListBuilder<HouseholdMailboxTable>? orderByList,
    HouseholdMailboxInclude? include,
  }) {
    return HouseholdMailboxIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HouseholdMailbox.t),
      orderByList: orderByList?.call(HouseholdMailbox.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _HouseholdMailboxImpl extends HouseholdMailbox {
  _HouseholdMailboxImpl({
    int? id,
    required _is.UuidValue spaceUuid,
    required String code,
    required _is.UuidValue ownerUserId,
    required List<String> trustedSenders,
    required DateTime createdAt,
  }) : super._(
         id: id,
         spaceUuid: spaceUuid,
         code: code,
         ownerUserId: ownerUserId,
         trustedSenders: trustedSenders,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [HouseholdMailbox]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  HouseholdMailbox copyWith({
    Object? id = _Undefined,
    _is.UuidValue? spaceUuid,
    String? code,
    _is.UuidValue? ownerUserId,
    List<String>? trustedSenders,
    DateTime? createdAt,
  }) {
    return HouseholdMailbox(
      id: id is int? ? id : this.id,
      spaceUuid: spaceUuid ?? this.spaceUuid,
      code: code ?? this.code,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      trustedSenders: trustedSenders ?? this.trustedSenders.map((e0) => e0).toList(),
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class HouseholdMailboxUpdateTable extends _is.UpdateTable<HouseholdMailboxTable> {
  HouseholdMailboxUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> spaceUuid(_is.UuidValue value) =>
      _is.ColumnValue(table.spaceUuid, value);

  _is.ColumnValue<String, String> code(String value) => _is.ColumnValue(table.code, value);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> ownerUserId(_is.UuidValue value) =>
      _is.ColumnValue(table.ownerUserId, value);

  _is.ColumnValue<List<String>, List<String>> trustedSenders(List<String> value) =>
      _is.ColumnValue(table.trustedSenders, value);

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) => _is.ColumnValue(table.createdAt, value);
}

class HouseholdMailboxTable extends _is.Table<int?> {
  HouseholdMailboxTable({super.tableRelation}) : super(tableName: 'household_mailbox') {
    updateTable = HouseholdMailboxUpdateTable(this);
    spaceUuid = _is.ColumnUuid('spaceUuid', this);
    code = _is.ColumnString('code', this);
    ownerUserId = _is.ColumnUuid('ownerUserId', this);
    trustedSenders = _is.ColumnSerializable<List<String>>('trustedSenders', this);
    createdAt = _is.ColumnDateTime('createdAt', this);
  }

  late final HouseholdMailboxUpdateTable updateTable;

  late final _is.ColumnUuid spaceUuid;

  /// Lowercase alias, the part after "+" in the address.
  late final _is.ColumnString code;

  /// Member whose identity the server uses to write delivered messages into the household space.
  late final _is.ColumnUuid ownerUserId;

  /// Addresses allowed to send besides your own accounts (automatic forwarding from suppliers).
  late final _is.ColumnSerializable<List<String>> trustedSenders;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [id, spaceUuid, code, ownerUserId, trustedSenders, createdAt];
}

class HouseholdMailboxInclude extends _is.IncludeObject {
  HouseholdMailboxInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => HouseholdMailbox.t;
}

class HouseholdMailboxIncludeList extends _is.IncludeList {
  HouseholdMailboxIncludeList._({
    _is.WhereExpressionBuilder<HouseholdMailboxTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(HouseholdMailbox.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => HouseholdMailbox.t;
}

class HouseholdMailboxRepository {
  const HouseholdMailboxRepository._();

  /// Returns a list of [HouseholdMailbox]s matching the given query parameters.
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
  Future<List<HouseholdMailbox>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HouseholdMailboxTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HouseholdMailboxTable>? orderBy,
    _is.OrderByListBuilder<HouseholdMailboxTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<HouseholdMailbox>(
      where: where?.call(HouseholdMailbox.t),
      orderBy: orderBy?.call(HouseholdMailbox.t),
      orderByList: orderByList?.call(HouseholdMailbox.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [HouseholdMailbox]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `HouseholdMailbox.t`.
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
  _ida.Stream<List<HouseholdMailbox>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HouseholdMailboxTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HouseholdMailboxTable>? orderBy,
    _is.OrderByListBuilder<HouseholdMailboxTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<HouseholdMailbox>(
      where: where?.call(HouseholdMailbox.t),
      orderBy: orderBy?.call(HouseholdMailbox.t),
      orderByList: orderByList?.call(HouseholdMailbox.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [HouseholdMailbox] matching the given query parameters.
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
  Future<HouseholdMailbox?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HouseholdMailboxTable>? where,
    int? offset,
    _is.OrderByBuilder<HouseholdMailboxTable>? orderBy,
    _is.OrderByListBuilder<HouseholdMailboxTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<HouseholdMailbox>(
      where: where?.call(HouseholdMailbox.t),
      orderBy: orderBy?.call(HouseholdMailbox.t),
      orderByList: orderByList?.call(HouseholdMailbox.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [HouseholdMailbox] by its [id] or null if no such row exists.
  Future<HouseholdMailbox?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<HouseholdMailbox>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [HouseholdMailbox]s in the list and returns the inserted rows.
  ///
  /// The returned [HouseholdMailbox]s will have their `id` fields set.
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
  Future<List<HouseholdMailbox>> insert(
    _is.DatabaseSession session,
    List<HouseholdMailbox> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<HouseholdMailbox>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [HouseholdMailbox] and returns the inserted row.
  ///
  /// The returned [HouseholdMailbox] will have its `id` field set.
  Future<HouseholdMailbox> insertRow(
    _is.DatabaseSession session,
    HouseholdMailbox row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<HouseholdMailbox>(row, transaction: transaction);
  }

  /// Upserts all [HouseholdMailbox]s in the list and returns the resulting rows.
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
  /// The returned [HouseholdMailbox]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HouseholdMailbox>> upsert(
    _is.DatabaseSession session,
    List<HouseholdMailbox> rows, {
    required _is.ColumnSelections<HouseholdMailboxTable> conflictColumns,
    _is.ColumnSelections<HouseholdMailboxTable>? updateColumns,
    _is.WhereExpressionBuilder<HouseholdMailboxTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<HouseholdMailbox>(
      rows,
      conflictColumns: conflictColumns(HouseholdMailbox.t),
      updateColumns: updateColumns?.call(HouseholdMailbox.t),
      updateWhere: updateWhere?.call(HouseholdMailbox.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [HouseholdMailbox] and returns the resulting row.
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
  /// The returned [HouseholdMailbox] will have its `id` field set.
  Future<HouseholdMailbox?> upsertRow(
    _is.DatabaseSession session,
    HouseholdMailbox row, {
    required _is.ColumnSelections<HouseholdMailboxTable> conflictColumns,
    _is.ColumnSelections<HouseholdMailboxTable>? updateColumns,
    _is.WhereExpressionBuilder<HouseholdMailboxTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<HouseholdMailbox>(
      row,
      conflictColumns: conflictColumns(HouseholdMailbox.t),
      updateColumns: updateColumns?.call(HouseholdMailbox.t),
      updateWhere: updateWhere?.call(HouseholdMailbox.t),
      transaction: transaction,
    );
  }

  /// Updates all [HouseholdMailbox]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HouseholdMailbox>> update(
    _is.DatabaseSession session,
    List<HouseholdMailbox> rows, {
    _is.ColumnSelections<HouseholdMailboxTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<HouseholdMailbox>(
      rows,
      columns: columns?.call(HouseholdMailbox.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [HouseholdMailbox]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<HouseholdMailbox> updateRow(
    _is.DatabaseSession session,
    HouseholdMailbox row, {
    _is.ColumnSelections<HouseholdMailboxTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<HouseholdMailbox>(
      row,
      columns: columns?.call(HouseholdMailbox.t),
      transaction: transaction,
    );
  }

  /// Updates a single [HouseholdMailbox] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<HouseholdMailbox?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<HouseholdMailboxUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<HouseholdMailbox>(
      id,
      columnValues: columnValues(HouseholdMailbox.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [HouseholdMailbox]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HouseholdMailbox>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<HouseholdMailboxUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<HouseholdMailboxTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HouseholdMailboxTable>? orderBy,
    _is.OrderByListBuilder<HouseholdMailboxTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<HouseholdMailbox>(
      columnValues: columnValues(HouseholdMailbox.t.updateTable),
      where: where(HouseholdMailbox.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HouseholdMailbox.t),
      orderByList: orderByList?.call(HouseholdMailbox.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [HouseholdMailbox]s in the list and returns the deleted rows.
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
  Future<List<HouseholdMailbox>> delete(
    _is.DatabaseSession session,
    List<HouseholdMailbox> rows, {
    _is.OrderByBuilder<HouseholdMailboxTable>? orderBy,
    _is.OrderByListBuilder<HouseholdMailboxTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<HouseholdMailbox>(
      rows,
      orderBy: orderBy?.call(HouseholdMailbox.t),
      orderByList: orderByList?.call(HouseholdMailbox.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [HouseholdMailbox].
  Future<HouseholdMailbox> deleteRow(
    _is.DatabaseSession session,
    HouseholdMailbox row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<HouseholdMailbox>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HouseholdMailbox>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<HouseholdMailboxTable> where,
    _is.OrderByBuilder<HouseholdMailboxTable>? orderBy,
    _is.OrderByListBuilder<HouseholdMailboxTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<HouseholdMailbox>(
      where: where(HouseholdMailbox.t),
      orderBy: orderBy?.call(HouseholdMailbox.t),
      orderByList: orderByList?.call(HouseholdMailbox.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HouseholdMailboxTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<HouseholdMailbox>(
      where: where?.call(HouseholdMailbox.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [HouseholdMailbox] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<HouseholdMailboxTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<HouseholdMailbox>(
      where: where(HouseholdMailbox.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
