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

/// Rent, utilities, subscriptions: an expense created every month on dayOfMonth.
abstract class RecurringCharge implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  RecurringCharge._({
    this.id,
    this.spaceId,
    required this.title,
    required this.amount,
    required this.dayOfMonth,
    required this.category,
    this.payerId,
    required this.split,
    this.customRatioA,
    required this.variable,
    required this.active,
    this.lastCreatedMonth,
    required this.createdAt,
  });

  factory RecurringCharge({
    _isc.UuidValue? id,
    int? spaceId,
    required String title,
    required int amount,
    required int dayOfMonth,
    required _i74gqg2v.ExpenseCategory category,
    _isc.UuidValue? payerId,
    required _iackjh30.SplitKind split,
    int? customRatioA,
    required bool variable,
    required bool active,
    String? lastCreatedMonth,
    required DateTime createdAt,
  }) = _RecurringChargeImpl;

  factory RecurringCharge.fromJson(Map<String, dynamic> jsonSerialization) {
    return RecurringCharge(
      id: jsonSerialization['id'] == null ? null : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      title: jsonSerialization['title'] as String,
      amount: jsonSerialization['amount'] as int,
      dayOfMonth: jsonSerialization['dayOfMonth'] as int,
      category: _i74gqg2v.ExpenseCategory.fromJson((jsonSerialization['category'] as String)),
      payerId: jsonSerialization['payerId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['payerId']),
      split: _iackjh30.SplitKind.fromJson((jsonSerialization['split'] as String)),
      customRatioA: jsonSerialization['customRatioA'] as int?,
      variable: _isc.BoolJsonExtension.fromJson(jsonSerialization['variable']),
      active: _isc.BoolJsonExtension.fromJson(jsonSerialization['active']),
      lastCreatedMonth: jsonSerialization['lastCreatedMonth'] as String?,
      createdAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = RecurringChargeTable();

  static const db = RecurringChargeRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String title;

  int amount;

  int dayOfMonth;

  _i74gqg2v.ExpenseCategory category;

  _isc.UuidValue? payerId;

  _iackjh30.SplitKind split;

  /// Person A's share in basis points for SplitKind.custom.
  int? customRatioA;

  /// The amount changes every month (electricity): ask for the real one.
  bool variable;

  bool active;

  /// Last month (YYYY-MM) for which an expense was created.
  String? lastCreatedMonth;

  DateTime createdAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [RecurringCharge]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RecurringCharge copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? title,
    int? amount,
    int? dayOfMonth,
    _i74gqg2v.ExpenseCategory? category,
    _isc.UuidValue? payerId = const _isc.$UndefinedUuidValue(),
    _iackjh30.SplitKind? split,
    int? customRatioA,
    bool? variable,
    bool? active,
    String? lastCreatedMonth,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RecurringCharge',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'title': title,
      'amount': amount,
      'dayOfMonth': dayOfMonth,
      'category': category.toJson(),
      if (payerId != null) 'payerId': payerId?.toJson(),
      'split': split.toJson(),
      if (customRatioA != null) 'customRatioA': customRatioA,
      'variable': variable,
      'active': active,
      if (lastCreatedMonth != null) 'lastCreatedMonth': lastCreatedMonth,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RecurringCharge',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'title': title,
      'amount': amount,
      'dayOfMonth': dayOfMonth,
      'category': category.toJson(),
      if (payerId != null) 'payerId': payerId?.toJson(),
      'split': split.toJson(),
      if (customRatioA != null) 'customRatioA': customRatioA,
      'variable': variable,
      'active': active,
      if (lastCreatedMonth != null) 'lastCreatedMonth': lastCreatedMonth,
      'createdAt': createdAt.toJson(),
    };
  }

  static RecurringChargeInclude include() {
    return RecurringChargeInclude._();
  }

  static RecurringChargeIncludeList includeList({
    _isd.WhereExpressionBuilder<RecurringChargeTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<RecurringChargeTable>? orderBy,
    _isd.OrderByListBuilder<RecurringChargeTable>? orderByList,
    RecurringChargeInclude? include,
  }) {
    return RecurringChargeIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RecurringCharge.t),
      orderByList: orderByList?.call(RecurringCharge.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RecurringChargeImpl extends RecurringCharge {
  _RecurringChargeImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String title,
    required int amount,
    required int dayOfMonth,
    required _i74gqg2v.ExpenseCategory category,
    _isc.UuidValue? payerId,
    required _iackjh30.SplitKind split,
    int? customRatioA,
    required bool variable,
    required bool active,
    String? lastCreatedMonth,
    required DateTime createdAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         title: title,
         amount: amount,
         dayOfMonth: dayOfMonth,
         category: category,
         payerId: payerId,
         split: split,
         customRatioA: customRatioA,
         variable: variable,
         active: active,
         lastCreatedMonth: lastCreatedMonth,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [RecurringCharge]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RecurringCharge copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? title,
    int? amount,
    int? dayOfMonth,
    _i74gqg2v.ExpenseCategory? category,
    _isc.UuidValue? payerId = const _isc.$UndefinedUuidValue(),
    _iackjh30.SplitKind? split,
    Object? customRatioA = _Undefined,
    bool? variable,
    bool? active,
    Object? lastCreatedMonth = _Undefined,
    DateTime? createdAt,
  }) {
    return RecurringCharge(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      category: category ?? this.category,
      payerId: payerId is _isc.UndefinedSentinel ? this.payerId : payerId,
      split: split ?? this.split,
      customRatioA: customRatioA is int? ? customRatioA : this.customRatioA,
      variable: variable ?? this.variable,
      active: active ?? this.active,
      lastCreatedMonth: lastCreatedMonth is String? ? lastCreatedMonth : this.lastCreatedMonth,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class RecurringChargeUpdateTable extends _isd.UpdateTable<RecurringChargeTable> {
  RecurringChargeUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(table.spaceId, value);

  _isd.ColumnValue<String, String> title(String value) => _isd.ColumnValue(table.title, value);

  _isd.ColumnValue<int, int> amount(int value) => _isd.ColumnValue(table.amount, value);

  _isd.ColumnValue<int, int> dayOfMonth(int value) => _isd.ColumnValue(table.dayOfMonth, value);

  _isd.ColumnValue<_i74gqg2v.ExpenseCategory, _i74gqg2v.ExpenseCategory> category(_i74gqg2v.ExpenseCategory value) =>
      _isd.ColumnValue(table.category, value);

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> payerId(_isc.UuidValue? value) =>
      _isd.ColumnValue(table.payerId, value);

  _isd.ColumnValue<_iackjh30.SplitKind, _iackjh30.SplitKind> split(_iackjh30.SplitKind value) =>
      _isd.ColumnValue(table.split, value);

  _isd.ColumnValue<int, int> customRatioA(int? value) => _isd.ColumnValue(table.customRatioA, value);

  _isd.ColumnValue<bool, bool> variable(bool value) => _isd.ColumnValue(table.variable, value);

  _isd.ColumnValue<bool, bool> active(bool value) => _isd.ColumnValue(table.active, value);

  _isd.ColumnValue<String, String> lastCreatedMonth(String? value) => _isd.ColumnValue(table.lastCreatedMonth, value);

  _isd.ColumnValue<DateTime, DateTime> createdAt(DateTime value) => _isd.ColumnValue(table.createdAt, value);
}

class RecurringChargeTable extends _isd.Table<_isc.UuidValue?> {
  RecurringChargeTable({super.tableRelation}) : super(tableName: 'recurring_charge') {
    updateTable = RecurringChargeUpdateTable(this);
    spaceId = _isd.ColumnInt('spaceId', this);
    title = _isd.ColumnString('title', this);
    amount = _isd.ColumnInt('amount', this);
    dayOfMonth = _isd.ColumnInt('dayOfMonth', this);
    category = _isd.ColumnEnum('category', this, _isd.EnumSerialization.byName);
    payerId = _isd.ColumnUuid('payerId', this);
    split = _isd.ColumnEnum('split', this, _isd.EnumSerialization.byName);
    customRatioA = _isd.ColumnInt('customRatioA', this);
    variable = _isd.ColumnBool('variable', this);
    active = _isd.ColumnBool('active', this);
    lastCreatedMonth = _isd.ColumnString('lastCreatedMonth', this);
    createdAt = _isd.ColumnDateTime('createdAt', this);
  }

  late final RecurringChargeUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString title;

  late final _isd.ColumnInt amount;

  late final _isd.ColumnInt dayOfMonth;

  late final _isd.ColumnEnum<_i74gqg2v.ExpenseCategory> category;

  late final _isd.ColumnUuid payerId;

  late final _isd.ColumnEnum<_iackjh30.SplitKind> split;

  /// Person A's share in basis points for SplitKind.custom.
  late final _isd.ColumnInt customRatioA;

  /// The amount changes every month (electricity): ask for the real one.
  late final _isd.ColumnBool variable;

  late final _isd.ColumnBool active;

  /// Last month (YYYY-MM) for which an expense was created.
  late final _isd.ColumnString lastCreatedMonth;

  late final _isd.ColumnDateTime createdAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    title,
    amount,
    dayOfMonth,
    category,
    payerId,
    split,
    customRatioA,
    variable,
    active,
    lastCreatedMonth,
    createdAt,
  ];
}

class RecurringChargeInclude extends _isd.IncludeObject {
  RecurringChargeInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => RecurringCharge.t;
}

class RecurringChargeIncludeList extends _isd.IncludeList {
  RecurringChargeIncludeList._({
    _isd.WhereExpressionBuilder<RecurringChargeTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RecurringCharge.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => RecurringCharge.t;
}

class RecurringChargeRepository {
  const RecurringChargeRepository._();

  /// Returns a list of [RecurringCharge]s matching the given query parameters.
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
  Future<List<RecurringCharge>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<RecurringChargeTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<RecurringChargeTable>? orderBy,
    _isd.OrderByListBuilder<RecurringChargeTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RecurringCharge>(
      where: where?.call(RecurringCharge.t),
      orderBy: orderBy?.call(RecurringCharge.t),
      orderByList: orderByList?.call(RecurringCharge.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [RecurringCharge]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `RecurringCharge.t`.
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
  _ida.Stream<List<RecurringCharge>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<RecurringChargeTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<RecurringChargeTable>? orderBy,
    _isd.OrderByListBuilder<RecurringChargeTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<RecurringCharge>(
      where: where?.call(RecurringCharge.t),
      orderBy: orderBy?.call(RecurringCharge.t),
      orderByList: orderByList?.call(RecurringCharge.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [RecurringCharge] matching the given query parameters.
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
  Future<RecurringCharge?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<RecurringChargeTable>? where,
    int? offset,
    _isd.OrderByBuilder<RecurringChargeTable>? orderBy,
    _isd.OrderByListBuilder<RecurringChargeTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RecurringCharge>(
      where: where?.call(RecurringCharge.t),
      orderBy: orderBy?.call(RecurringCharge.t),
      orderByList: orderByList?.call(RecurringCharge.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RecurringCharge] by its [id] or null if no such row exists.
  Future<RecurringCharge?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RecurringCharge>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RecurringCharge]s in the list and returns the inserted rows.
  ///
  /// The returned [RecurringCharge]s will have their `id` fields set.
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
  Future<List<RecurringCharge>> insert(
    _isd.DatabaseSession session,
    List<RecurringCharge> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RecurringCharge>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RecurringCharge] and returns the inserted row.
  ///
  /// The returned [RecurringCharge] will have its `id` field set.
  Future<RecurringCharge> insertRow(
    _isd.DatabaseSession session,
    RecurringCharge row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<RecurringCharge>(row, transaction: transaction);
  }

  /// Upserts all [RecurringCharge]s in the list and returns the resulting rows.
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
  /// The returned [RecurringCharge]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RecurringCharge>> upsert(
    _isd.DatabaseSession session,
    List<RecurringCharge> rows, {
    required _isd.ColumnSelections<RecurringChargeTable> conflictColumns,
    _isd.ColumnSelections<RecurringChargeTable>? updateColumns,
    _isd.WhereExpressionBuilder<RecurringChargeTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RecurringCharge>(
      rows,
      conflictColumns: conflictColumns(RecurringCharge.t),
      updateColumns: updateColumns?.call(RecurringCharge.t),
      updateWhere: updateWhere?.call(RecurringCharge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RecurringCharge] and returns the resulting row.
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
  /// The returned [RecurringCharge] will have its `id` field set.
  Future<RecurringCharge?> upsertRow(
    _isd.DatabaseSession session,
    RecurringCharge row, {
    required _isd.ColumnSelections<RecurringChargeTable> conflictColumns,
    _isd.ColumnSelections<RecurringChargeTable>? updateColumns,
    _isd.WhereExpressionBuilder<RecurringChargeTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RecurringCharge>(
      row,
      conflictColumns: conflictColumns(RecurringCharge.t),
      updateColumns: updateColumns?.call(RecurringCharge.t),
      updateWhere: updateWhere?.call(RecurringCharge.t),
      transaction: transaction,
    );
  }

  /// Updates all [RecurringCharge]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RecurringCharge>> update(
    _isd.DatabaseSession session,
    List<RecurringCharge> rows, {
    _isd.ColumnSelections<RecurringChargeTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RecurringCharge>(
      rows,
      columns: columns?.call(RecurringCharge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RecurringCharge]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RecurringCharge> updateRow(
    _isd.DatabaseSession session,
    RecurringCharge row, {
    _isd.ColumnSelections<RecurringChargeTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<RecurringCharge>(
      row,
      columns: columns?.call(RecurringCharge.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RecurringCharge] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RecurringCharge?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<RecurringChargeUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<RecurringCharge>(
      id,
      columnValues: columnValues(RecurringCharge.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RecurringCharge]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RecurringCharge>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<RecurringChargeUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<RecurringChargeTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<RecurringChargeTable>? orderBy,
    _isd.OrderByListBuilder<RecurringChargeTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RecurringCharge>(
      columnValues: columnValues(RecurringCharge.t.updateTable),
      where: where(RecurringCharge.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RecurringCharge.t),
      orderByList: orderByList?.call(RecurringCharge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RecurringCharge]s in the list and returns the deleted rows.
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
  Future<List<RecurringCharge>> delete(
    _isd.DatabaseSession session,
    List<RecurringCharge> rows, {
    _isd.OrderByBuilder<RecurringChargeTable>? orderBy,
    _isd.OrderByListBuilder<RecurringChargeTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RecurringCharge>(
      rows,
      orderBy: orderBy?.call(RecurringCharge.t),
      orderByList: orderByList?.call(RecurringCharge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RecurringCharge].
  Future<RecurringCharge> deleteRow(
    _isd.DatabaseSession session,
    RecurringCharge row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RecurringCharge>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RecurringCharge>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<RecurringChargeTable> where,
    _isd.OrderByBuilder<RecurringChargeTable>? orderBy,
    _isd.OrderByListBuilder<RecurringChargeTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RecurringCharge>(
      where: where(RecurringCharge.t),
      orderBy: orderBy?.call(RecurringCharge.t),
      orderByList: orderByList?.call(RecurringCharge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<RecurringChargeTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<RecurringCharge>(
      where: where?.call(RecurringCharge.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RecurringCharge] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<RecurringChargeTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RecurringCharge>(
      where: where(RecurringCharge.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
