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

/// The household's Cookidoo login (one per household). Server only. The password is never stored: only the tokens
/// Vorwerk issues. When they stop working, someone signs in again from the settings.
abstract class CookidooAccount implements _is.TableRow<int?>, _is.ProtocolSerialization {
  CookidooAccount._({
    this.id,
    required this.spaceUuid,
    required this.email,
    required this.locale,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    bool? pushAdditional,
    this.lastError,
    required this.updatedAt,
  }) : pushAdditional = pushAdditional ?? false;

  factory CookidooAccount({
    int? id,
    required _is.UuidValue spaceUuid,
    required String email,
    required String locale,
    required String accessToken,
    required String refreshToken,
    required DateTime expiresAt,
    bool? pushAdditional,
    String? lastError,
    required DateTime updatedAt,
  }) = _CookidooAccountImpl;

  factory CookidooAccount.fromJson(Map<String, dynamic> jsonSerialization) {
    return CookidooAccount(
      id: jsonSerialization['id'] as int?,
      spaceUuid: _is.UuidValueJsonExtension.fromJson(jsonSerialization['spaceUuid']),
      email: jsonSerialization['email'] as String,
      locale: jsonSerialization['locale'] as String,
      accessToken: jsonSerialization['accessToken'] as String,
      refreshToken: jsonSerialization['refreshToken'] as String,
      expiresAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['expiresAt']),
      pushAdditional: jsonSerialization['pushAdditional'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['pushAdditional']),
      lastError: jsonSerialization['lastError'] as String?,
      updatedAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = CookidooAccountTable();

  static const db = CookidooAccountRepository._();

  @override
  int? id;

  _is.UuidValue spaceUuid;

  String email;

  /// Cookidoo localization, e.g. "pl-PL".
  String locale;

  String accessToken;

  String refreshToken;

  DateTime expiresAt;

  /// Also send manual items to Cookidoo's "dodatkowe zakupy" (off by default).
  bool pushAdditional;

  String? lastError;

  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [CookidooAccount]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  CookidooAccount copyWith({
    int? id,
    _is.UuidValue? spaceUuid,
    String? email,
    String? locale,
    String? accessToken,
    String? refreshToken,
    DateTime? expiresAt,
    bool? pushAdditional,
    String? lastError,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CookidooAccount',
      if (id != null) 'id': id,
      'spaceUuid': spaceUuid.toJson(),
      'email': email,
      'locale': locale,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'expiresAt': expiresAt.toJson(),
      'pushAdditional': pushAdditional,
      if (lastError != null) 'lastError': lastError,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CookidooAccount',
      if (id != null) 'id': id,
      'spaceUuid': spaceUuid.toJson(),
      'email': email,
      'locale': locale,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'expiresAt': expiresAt.toJson(),
      'pushAdditional': pushAdditional,
      if (lastError != null) 'lastError': lastError,
      'updatedAt': updatedAt.toJson(),
    };
  }

  static CookidooAccountInclude include() {
    return CookidooAccountInclude._();
  }

  static CookidooAccountIncludeList includeList({
    _is.WhereExpressionBuilder<CookidooAccountTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CookidooAccountTable>? orderBy,
    _is.OrderByListBuilder<CookidooAccountTable>? orderByList,
    CookidooAccountInclude? include,
  }) {
    return CookidooAccountIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CookidooAccount.t),
      orderByList: orderByList?.call(CookidooAccount.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CookidooAccountImpl extends CookidooAccount {
  _CookidooAccountImpl({
    int? id,
    required _is.UuidValue spaceUuid,
    required String email,
    required String locale,
    required String accessToken,
    required String refreshToken,
    required DateTime expiresAt,
    bool? pushAdditional,
    String? lastError,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         spaceUuid: spaceUuid,
         email: email,
         locale: locale,
         accessToken: accessToken,
         refreshToken: refreshToken,
         expiresAt: expiresAt,
         pushAdditional: pushAdditional,
         lastError: lastError,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [CookidooAccount]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  CookidooAccount copyWith({
    Object? id = _Undefined,
    _is.UuidValue? spaceUuid,
    String? email,
    String? locale,
    String? accessToken,
    String? refreshToken,
    DateTime? expiresAt,
    bool? pushAdditional,
    Object? lastError = _Undefined,
    DateTime? updatedAt,
  }) {
    return CookidooAccount(
      id: id is int? ? id : this.id,
      spaceUuid: spaceUuid ?? this.spaceUuid,
      email: email ?? this.email,
      locale: locale ?? this.locale,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      expiresAt: expiresAt ?? this.expiresAt,
      pushAdditional: pushAdditional ?? this.pushAdditional,
      lastError: lastError is String? ? lastError : this.lastError,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class CookidooAccountUpdateTable extends _is.UpdateTable<CookidooAccountTable> {
  CookidooAccountUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> spaceUuid(_is.UuidValue value) =>
      _is.ColumnValue(table.spaceUuid, value);

  _is.ColumnValue<String, String> email(String value) => _is.ColumnValue(table.email, value);

  _is.ColumnValue<String, String> locale(String value) => _is.ColumnValue(table.locale, value);

  _is.ColumnValue<String, String> accessToken(String value) => _is.ColumnValue(table.accessToken, value);

  _is.ColumnValue<String, String> refreshToken(String value) => _is.ColumnValue(table.refreshToken, value);

  _is.ColumnValue<DateTime, DateTime> expiresAt(DateTime value) => _is.ColumnValue(table.expiresAt, value);

  _is.ColumnValue<bool, bool> pushAdditional(bool value) => _is.ColumnValue(table.pushAdditional, value);

  _is.ColumnValue<String, String> lastError(String? value) => _is.ColumnValue(table.lastError, value);

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) => _is.ColumnValue(table.updatedAt, value);
}

class CookidooAccountTable extends _is.Table<int?> {
  CookidooAccountTable({super.tableRelation}) : super(tableName: 'cookidoo_account') {
    updateTable = CookidooAccountUpdateTable(this);
    spaceUuid = _is.ColumnUuid('spaceUuid', this);
    email = _is.ColumnString('email', this);
    locale = _is.ColumnString('locale', this);
    accessToken = _is.ColumnString('accessToken', this);
    refreshToken = _is.ColumnString('refreshToken', this);
    expiresAt = _is.ColumnDateTime('expiresAt', this);
    pushAdditional = _is.ColumnBool('pushAdditional', this, hasDefault: true);
    lastError = _is.ColumnString('lastError', this);
    updatedAt = _is.ColumnDateTime('updatedAt', this);
  }

  late final CookidooAccountUpdateTable updateTable;

  late final _is.ColumnUuid spaceUuid;

  late final _is.ColumnString email;

  /// Cookidoo localization, e.g. "pl-PL".
  late final _is.ColumnString locale;

  late final _is.ColumnString accessToken;

  late final _is.ColumnString refreshToken;

  late final _is.ColumnDateTime expiresAt;

  /// Also send manual items to Cookidoo's "dodatkowe zakupy" (off by default).
  late final _is.ColumnBool pushAdditional;

  late final _is.ColumnString lastError;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    spaceUuid,
    email,
    locale,
    accessToken,
    refreshToken,
    expiresAt,
    pushAdditional,
    lastError,
    updatedAt,
  ];
}

class CookidooAccountInclude extends _is.IncludeObject {
  CookidooAccountInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => CookidooAccount.t;
}

class CookidooAccountIncludeList extends _is.IncludeList {
  CookidooAccountIncludeList._({
    _is.WhereExpressionBuilder<CookidooAccountTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CookidooAccount.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => CookidooAccount.t;
}

class CookidooAccountRepository {
  const CookidooAccountRepository._();

  /// Returns a list of [CookidooAccount]s matching the given query parameters.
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
  Future<List<CookidooAccount>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CookidooAccountTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CookidooAccountTable>? orderBy,
    _is.OrderByListBuilder<CookidooAccountTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CookidooAccount>(
      where: where?.call(CookidooAccount.t),
      orderBy: orderBy?.call(CookidooAccount.t),
      orderByList: orderByList?.call(CookidooAccount.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [CookidooAccount]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `CookidooAccount.t`.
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
  _ida.Stream<List<CookidooAccount>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CookidooAccountTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CookidooAccountTable>? orderBy,
    _is.OrderByListBuilder<CookidooAccountTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<CookidooAccount>(
      where: where?.call(CookidooAccount.t),
      orderBy: orderBy?.call(CookidooAccount.t),
      orderByList: orderByList?.call(CookidooAccount.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [CookidooAccount] matching the given query parameters.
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
  Future<CookidooAccount?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CookidooAccountTable>? where,
    int? offset,
    _is.OrderByBuilder<CookidooAccountTable>? orderBy,
    _is.OrderByListBuilder<CookidooAccountTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CookidooAccount>(
      where: where?.call(CookidooAccount.t),
      orderBy: orderBy?.call(CookidooAccount.t),
      orderByList: orderByList?.call(CookidooAccount.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CookidooAccount] by its [id] or null if no such row exists.
  Future<CookidooAccount?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CookidooAccount>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CookidooAccount]s in the list and returns the inserted rows.
  ///
  /// The returned [CookidooAccount]s will have their `id` fields set.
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
  Future<List<CookidooAccount>> insert(
    _is.DatabaseSession session,
    List<CookidooAccount> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<CookidooAccount>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [CookidooAccount] and returns the inserted row.
  ///
  /// The returned [CookidooAccount] will have its `id` field set.
  Future<CookidooAccount> insertRow(
    _is.DatabaseSession session,
    CookidooAccount row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<CookidooAccount>(row, transaction: transaction);
  }

  /// Upserts all [CookidooAccount]s in the list and returns the resulting rows.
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
  /// The returned [CookidooAccount]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CookidooAccount>> upsert(
    _is.DatabaseSession session,
    List<CookidooAccount> rows, {
    required _is.ColumnSelections<CookidooAccountTable> conflictColumns,
    _is.ColumnSelections<CookidooAccountTable>? updateColumns,
    _is.WhereExpressionBuilder<CookidooAccountTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<CookidooAccount>(
      rows,
      conflictColumns: conflictColumns(CookidooAccount.t),
      updateColumns: updateColumns?.call(CookidooAccount.t),
      updateWhere: updateWhere?.call(CookidooAccount.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [CookidooAccount] and returns the resulting row.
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
  /// The returned [CookidooAccount] will have its `id` field set.
  Future<CookidooAccount?> upsertRow(
    _is.DatabaseSession session,
    CookidooAccount row, {
    required _is.ColumnSelections<CookidooAccountTable> conflictColumns,
    _is.ColumnSelections<CookidooAccountTable>? updateColumns,
    _is.WhereExpressionBuilder<CookidooAccountTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<CookidooAccount>(
      row,
      conflictColumns: conflictColumns(CookidooAccount.t),
      updateColumns: updateColumns?.call(CookidooAccount.t),
      updateWhere: updateWhere?.call(CookidooAccount.t),
      transaction: transaction,
    );
  }

  /// Updates all [CookidooAccount]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CookidooAccount>> update(
    _is.DatabaseSession session,
    List<CookidooAccount> rows, {
    _is.ColumnSelections<CookidooAccountTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<CookidooAccount>(
      rows,
      columns: columns?.call(CookidooAccount.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [CookidooAccount]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CookidooAccount> updateRow(
    _is.DatabaseSession session,
    CookidooAccount row, {
    _is.ColumnSelections<CookidooAccountTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<CookidooAccount>(
      row,
      columns: columns?.call(CookidooAccount.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CookidooAccount] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CookidooAccount?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<CookidooAccountUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<CookidooAccount>(
      id,
      columnValues: columnValues(CookidooAccount.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CookidooAccount]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CookidooAccount>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<CookidooAccountUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<CookidooAccountTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CookidooAccountTable>? orderBy,
    _is.OrderByListBuilder<CookidooAccountTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<CookidooAccount>(
      columnValues: columnValues(CookidooAccount.t.updateTable),
      where: where(CookidooAccount.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CookidooAccount.t),
      orderByList: orderByList?.call(CookidooAccount.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [CookidooAccount]s in the list and returns the deleted rows.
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
  Future<List<CookidooAccount>> delete(
    _is.DatabaseSession session,
    List<CookidooAccount> rows, {
    _is.OrderByBuilder<CookidooAccountTable>? orderBy,
    _is.OrderByListBuilder<CookidooAccountTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<CookidooAccount>(
      rows,
      orderBy: orderBy?.call(CookidooAccount.t),
      orderByList: orderByList?.call(CookidooAccount.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [CookidooAccount].
  Future<CookidooAccount> deleteRow(
    _is.DatabaseSession session,
    CookidooAccount row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CookidooAccount>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CookidooAccount>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CookidooAccountTable> where,
    _is.OrderByBuilder<CookidooAccountTable>? orderBy,
    _is.OrderByListBuilder<CookidooAccountTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<CookidooAccount>(
      where: where(CookidooAccount.t),
      orderBy: orderBy?.call(CookidooAccount.t),
      orderByList: orderByList?.call(CookidooAccount.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CookidooAccountTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<CookidooAccount>(
      where: where?.call(CookidooAccount.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CookidooAccount] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CookidooAccountTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CookidooAccount>(
      where: where(CookidooAccount.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
