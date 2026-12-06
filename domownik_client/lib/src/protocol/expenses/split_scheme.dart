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

import '../expenses/expense_category.dart' as _i74gqg2v;
import '../expenses/split_kind.dart' as _iackjh30;

/// A saved way of splitting, e.g. "Rossmann: kosmetyki osobno".
abstract class SplitScheme implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  SplitScheme._({
    this.id,
    this.spaceId,
    required this.name,
    this.store,
    required this.split,
    this.customRatioA,
    this.category,
    this.itemRules,
    required this.createdAt,
  });

  factory SplitScheme({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    String? store,
    required _iackjh30.SplitKind split,
    int? customRatioA,
    _i74gqg2v.ExpenseCategory? category,
    String? itemRules,
    required DateTime createdAt,
  }) = _SplitSchemeImpl;

  factory SplitScheme.fromJson(Map<String, dynamic> jsonSerialization) {
    return SplitScheme(
      id: jsonSerialization['id'] == null ? null : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      store: jsonSerialization['store'] as String?,
      split: _iackjh30.SplitKind.fromJson((jsonSerialization['split'] as String)),
      customRatioA: jsonSerialization['customRatioA'] as int?,
      category: jsonSerialization['category'] == null
          ? null
          : _i74gqg2v.ExpenseCategory.fromJson((jsonSerialization['category'] as String)),
      itemRules: jsonSerialization['itemRules'] as String?,
      createdAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = SplitSchemeTable();

  static const db = SplitSchemeRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  String? store;

  _iackjh30.SplitKind split;

  /// Person A's share in basis points for SplitKind.custom.
  int? customRatioA;

  _i74gqg2v.ExpenseCategory? category;

  /// Receipt lines not split by the household ratio: one "keyword<TAB>split" per line (split by its enum name).
  String? itemRules;

  DateTime createdAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [SplitScheme]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SplitScheme copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    String? store,
    _iackjh30.SplitKind? split,
    int? customRatioA,
    _i74gqg2v.ExpenseCategory? category,
    String? itemRules,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SplitScheme',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (store != null) 'store': store,
      'split': split.toJson(),
      if (customRatioA != null) 'customRatioA': customRatioA,
      if (category != null) 'category': category?.toJson(),
      if (itemRules != null) 'itemRules': itemRules,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SplitScheme',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (store != null) 'store': store,
      'split': split.toJson(),
      if (customRatioA != null) 'customRatioA': customRatioA,
      if (category != null) 'category': category?.toJson(),
      if (itemRules != null) 'itemRules': itemRules,
      'createdAt': createdAt.toJson(),
    };
  }

  static SplitSchemeInclude include() {
    return SplitSchemeInclude._();
  }

  static SplitSchemeIncludeList includeList({
    _isd.WhereExpressionBuilder<SplitSchemeTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<SplitSchemeTable>? orderBy,
    _isd.OrderByListBuilder<SplitSchemeTable>? orderByList,
    SplitSchemeInclude? include,
  }) {
    return SplitSchemeIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SplitScheme.t),
      orderByList: orderByList?.call(SplitScheme.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SplitSchemeImpl extends SplitScheme {
  _SplitSchemeImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    String? store,
    required _iackjh30.SplitKind split,
    int? customRatioA,
    _i74gqg2v.ExpenseCategory? category,
    String? itemRules,
    required DateTime createdAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         store: store,
         split: split,
         customRatioA: customRatioA,
         category: category,
         itemRules: itemRules,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [SplitScheme]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SplitScheme copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    Object? store = _Undefined,
    _iackjh30.SplitKind? split,
    Object? customRatioA = _Undefined,
    Object? category = _Undefined,
    Object? itemRules = _Undefined,
    DateTime? createdAt,
  }) {
    return SplitScheme(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      store: store is String? ? store : this.store,
      split: split ?? this.split,
      customRatioA: customRatioA is int? ? customRatioA : this.customRatioA,
      category: category is _i74gqg2v.ExpenseCategory? ? category : this.category,
      itemRules: itemRules is String? ? itemRules : this.itemRules,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class SplitSchemeUpdateTable extends _isd.UpdateTable<SplitSchemeTable> {
  SplitSchemeUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(table.spaceId, value);

  _isd.ColumnValue<String, String> name(String value) => _isd.ColumnValue(table.name, value);

  _isd.ColumnValue<String, String> store(String? value) => _isd.ColumnValue(table.store, value);

  _isd.ColumnValue<_iackjh30.SplitKind, _iackjh30.SplitKind> split(_iackjh30.SplitKind value) =>
      _isd.ColumnValue(table.split, value);

  _isd.ColumnValue<int, int> customRatioA(int? value) => _isd.ColumnValue(table.customRatioA, value);

  _isd.ColumnValue<_i74gqg2v.ExpenseCategory, _i74gqg2v.ExpenseCategory> category(_i74gqg2v.ExpenseCategory? value) =>
      _isd.ColumnValue(table.category, value);

  _isd.ColumnValue<String, String> itemRules(String? value) => _isd.ColumnValue(table.itemRules, value);

  _isd.ColumnValue<DateTime, DateTime> createdAt(DateTime value) => _isd.ColumnValue(table.createdAt, value);
}

class SplitSchemeTable extends _isd.Table<_isc.UuidValue?> {
  SplitSchemeTable({super.tableRelation}) : super(tableName: 'split_scheme') {
    updateTable = SplitSchemeUpdateTable(this);
    spaceId = _isd.ColumnInt('spaceId', this);
    name = _isd.ColumnString('name', this);
    store = _isd.ColumnString('store', this);
    split = _isd.ColumnEnum('split', this, _isd.EnumSerialization.byName);
    customRatioA = _isd.ColumnInt('customRatioA', this);
    category = _isd.ColumnEnum('category', this, _isd.EnumSerialization.byName);
    itemRules = _isd.ColumnString('itemRules', this);
    createdAt = _isd.ColumnDateTime('createdAt', this);
  }

  late final SplitSchemeUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString name;

  late final _isd.ColumnString store;

  late final _isd.ColumnEnum<_iackjh30.SplitKind> split;

  /// Person A's share in basis points for SplitKind.custom.
  late final _isd.ColumnInt customRatioA;

  late final _isd.ColumnEnum<_i74gqg2v.ExpenseCategory> category;

  /// Receipt lines not split by the household ratio: one "keyword<TAB>split" per line (split by its enum name).
  late final _isd.ColumnString itemRules;

  late final _isd.ColumnDateTime createdAt;

  @override
  List<_isd.Column> get columns => [id, spaceId, name, store, split, customRatioA, category, itemRules, createdAt];
}

class SplitSchemeInclude extends _isd.IncludeObject {
  SplitSchemeInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => SplitScheme.t;
}

class SplitSchemeIncludeList extends _isd.IncludeList {
  SplitSchemeIncludeList._({
    _isd.WhereExpressionBuilder<SplitSchemeTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SplitScheme.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => SplitScheme.t;
}

class SplitSchemeRepository {
  const SplitSchemeRepository._();

  /// Returns a list of [SplitScheme]s matching the given query parameters.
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
  Future<List<SplitScheme>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<SplitSchemeTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<SplitSchemeTable>? orderBy,
    _isd.OrderByListBuilder<SplitSchemeTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<SplitScheme>(
      where: where?.call(SplitScheme.t),
      orderBy: orderBy?.call(SplitScheme.t),
      orderByList: orderByList?.call(SplitScheme.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [SplitScheme]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `SplitScheme.t`.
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
  _ida.Stream<List<SplitScheme>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<SplitSchemeTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<SplitSchemeTable>? orderBy,
    _isd.OrderByListBuilder<SplitSchemeTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<SplitScheme>(
      where: where?.call(SplitScheme.t),
      orderBy: orderBy?.call(SplitScheme.t),
      orderByList: orderByList?.call(SplitScheme.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [SplitScheme] matching the given query parameters.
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
  Future<SplitScheme?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<SplitSchemeTable>? where,
    int? offset,
    _isd.OrderByBuilder<SplitSchemeTable>? orderBy,
    _isd.OrderByListBuilder<SplitSchemeTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<SplitScheme>(
      where: where?.call(SplitScheme.t),
      orderBy: orderBy?.call(SplitScheme.t),
      orderByList: orderByList?.call(SplitScheme.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [SplitScheme] by its [id] or null if no such row exists.
  Future<SplitScheme?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<SplitScheme>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [SplitScheme]s in the list and returns the inserted rows.
  ///
  /// The returned [SplitScheme]s will have their `id` fields set.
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
  Future<List<SplitScheme>> insert(
    _isd.DatabaseSession session,
    List<SplitScheme> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<SplitScheme>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [SplitScheme] and returns the inserted row.
  ///
  /// The returned [SplitScheme] will have its `id` field set.
  Future<SplitScheme> insertRow(_isd.DatabaseSession session, SplitScheme row, {_isd.Transaction? transaction}) async {
    return session.db.insertRow<SplitScheme>(row, transaction: transaction);
  }

  /// Upserts all [SplitScheme]s in the list and returns the resulting rows.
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
  /// The returned [SplitScheme]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SplitScheme>> upsert(
    _isd.DatabaseSession session,
    List<SplitScheme> rows, {
    required _isd.ColumnSelections<SplitSchemeTable> conflictColumns,
    _isd.ColumnSelections<SplitSchemeTable>? updateColumns,
    _isd.WhereExpressionBuilder<SplitSchemeTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<SplitScheme>(
      rows,
      conflictColumns: conflictColumns(SplitScheme.t),
      updateColumns: updateColumns?.call(SplitScheme.t),
      updateWhere: updateWhere?.call(SplitScheme.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [SplitScheme] and returns the resulting row.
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
  /// The returned [SplitScheme] will have its `id` field set.
  Future<SplitScheme?> upsertRow(
    _isd.DatabaseSession session,
    SplitScheme row, {
    required _isd.ColumnSelections<SplitSchemeTable> conflictColumns,
    _isd.ColumnSelections<SplitSchemeTable>? updateColumns,
    _isd.WhereExpressionBuilder<SplitSchemeTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<SplitScheme>(
      row,
      conflictColumns: conflictColumns(SplitScheme.t),
      updateColumns: updateColumns?.call(SplitScheme.t),
      updateWhere: updateWhere?.call(SplitScheme.t),
      transaction: transaction,
    );
  }

  /// Updates all [SplitScheme]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SplitScheme>> update(
    _isd.DatabaseSession session,
    List<SplitScheme> rows, {
    _isd.ColumnSelections<SplitSchemeTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<SplitScheme>(
      rows,
      columns: columns?.call(SplitScheme.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [SplitScheme]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SplitScheme> updateRow(
    _isd.DatabaseSession session,
    SplitScheme row, {
    _isd.ColumnSelections<SplitSchemeTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<SplitScheme>(row, columns: columns?.call(SplitScheme.t), transaction: transaction);
  }

  /// Updates a single [SplitScheme] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SplitScheme?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<SplitSchemeUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<SplitScheme>(
      id,
      columnValues: columnValues(SplitScheme.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SplitScheme]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SplitScheme>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<SplitSchemeUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<SplitSchemeTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<SplitSchemeTable>? orderBy,
    _isd.OrderByListBuilder<SplitSchemeTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<SplitScheme>(
      columnValues: columnValues(SplitScheme.t.updateTable),
      where: where(SplitScheme.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SplitScheme.t),
      orderByList: orderByList?.call(SplitScheme.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [SplitScheme]s in the list and returns the deleted rows.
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
  Future<List<SplitScheme>> delete(
    _isd.DatabaseSession session,
    List<SplitScheme> rows, {
    _isd.OrderByBuilder<SplitSchemeTable>? orderBy,
    _isd.OrderByListBuilder<SplitSchemeTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<SplitScheme>(
      rows,
      orderBy: orderBy?.call(SplitScheme.t),
      orderByList: orderByList?.call(SplitScheme.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [SplitScheme].
  Future<SplitScheme> deleteRow(_isd.DatabaseSession session, SplitScheme row, {_isd.Transaction? transaction}) async {
    return session.db.deleteRow<SplitScheme>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SplitScheme>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<SplitSchemeTable> where,
    _isd.OrderByBuilder<SplitSchemeTable>? orderBy,
    _isd.OrderByListBuilder<SplitSchemeTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<SplitScheme>(
      where: where(SplitScheme.t),
      orderBy: orderBy?.call(SplitScheme.t),
      orderByList: orderByList?.call(SplitScheme.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<SplitSchemeTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<SplitScheme>(where: where?.call(SplitScheme.t), limit: limit, transaction: transaction);
  }

  /// Acquires row-level locks on [SplitScheme] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<SplitSchemeTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<SplitScheme>(
      where: where(SplitScheme.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
