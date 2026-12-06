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

/// An expense: who paid and how it is split. Amounts in grosze (PLN); shares always add up to amount.
abstract class Expense implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  Expense._({
    this.id,
    this.spaceId,
    required this.title,
    this.store,
    required this.amount,
    this.originalAmount,
    required this.currency,
    required this.category,
    required this.spentOn,
    this.payerId,
    required this.split,
    required this.shareA,
    required this.shareB,
    this.notes,
    this.recurringChargeId,
    this.createdBy,
    required this.createdAt,
  });

  factory Expense({
    _isc.UuidValue? id,
    int? spaceId,
    required String title,
    String? store,
    required int amount,
    int? originalAmount,
    required String currency,
    required _i74gqg2v.ExpenseCategory category,
    required DateTime spentOn,
    _isc.UuidValue? payerId,
    required _iackjh30.SplitKind split,
    required int shareA,
    required int shareB,
    String? notes,
    _isc.UuidValue? recurringChargeId,
    _isc.UuidValue? createdBy,
    required DateTime createdAt,
  }) = _ExpenseImpl;

  factory Expense.fromJson(Map<String, dynamic> jsonSerialization) {
    return Expense(
      id: jsonSerialization['id'] == null ? null : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      title: jsonSerialization['title'] as String,
      store: jsonSerialization['store'] as String?,
      amount: jsonSerialization['amount'] as int,
      originalAmount: jsonSerialization['originalAmount'] as int?,
      currency: jsonSerialization['currency'] as String,
      category: _i74gqg2v.ExpenseCategory.fromJson((jsonSerialization['category'] as String)),
      spentOn: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['spentOn']),
      payerId: jsonSerialization['payerId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['payerId']),
      split: _iackjh30.SplitKind.fromJson((jsonSerialization['split'] as String)),
      shareA: jsonSerialization['shareA'] as int,
      shareB: jsonSerialization['shareB'] as int,
      notes: jsonSerialization['notes'] as String?,
      recurringChargeId: jsonSerialization['recurringChargeId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['recurringChargeId']),
      createdBy: jsonSerialization['createdBy'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['createdBy']),
      createdAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = ExpenseTable();

  static const db = ExpenseRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String title;

  String? store;

  int amount;

  /// Original amount and currency when not PLN (amount is then converted).
  int? originalAmount;

  String currency;

  _i74gqg2v.ExpenseCategory category;

  DateTime spentOn;

  /// Member who paid; null means the joint account (outside the balance).
  _isc.UuidValue? payerId;

  _iackjh30.SplitKind split;

  int shareA;

  int shareB;

  String? notes;

  _isc.UuidValue? recurringChargeId;

  _isc.UuidValue? createdBy;

  DateTime createdAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [Expense]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Expense copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? title,
    String? store,
    int? amount,
    int? originalAmount,
    String? currency,
    _i74gqg2v.ExpenseCategory? category,
    DateTime? spentOn,
    _isc.UuidValue? payerId = const _isc.$UndefinedUuidValue(),
    _iackjh30.SplitKind? split,
    int? shareA,
    int? shareB,
    String? notes,
    _isc.UuidValue? recurringChargeId = const _isc.$UndefinedUuidValue(),
    _isc.UuidValue? createdBy = const _isc.$UndefinedUuidValue(),
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Expense',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'title': title,
      if (store != null) 'store': store,
      'amount': amount,
      if (originalAmount != null) 'originalAmount': originalAmount,
      'currency': currency,
      'category': category.toJson(),
      'spentOn': spentOn.toJson(),
      if (payerId != null) 'payerId': payerId?.toJson(),
      'split': split.toJson(),
      'shareA': shareA,
      'shareB': shareB,
      if (notes != null) 'notes': notes,
      if (recurringChargeId != null) 'recurringChargeId': recurringChargeId?.toJson(),
      if (createdBy != null) 'createdBy': createdBy?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Expense',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'title': title,
      if (store != null) 'store': store,
      'amount': amount,
      if (originalAmount != null) 'originalAmount': originalAmount,
      'currency': currency,
      'category': category.toJson(),
      'spentOn': spentOn.toJson(),
      if (payerId != null) 'payerId': payerId?.toJson(),
      'split': split.toJson(),
      'shareA': shareA,
      'shareB': shareB,
      if (notes != null) 'notes': notes,
      if (recurringChargeId != null) 'recurringChargeId': recurringChargeId?.toJson(),
      if (createdBy != null) 'createdBy': createdBy?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  static ExpenseInclude include() {
    return ExpenseInclude._();
  }

  static ExpenseIncludeList includeList({
    _isd.WhereExpressionBuilder<ExpenseTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ExpenseTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseTable>? orderByList,
    ExpenseInclude? include,
  }) {
    return ExpenseIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Expense.t),
      orderByList: orderByList?.call(Expense.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExpenseImpl extends Expense {
  _ExpenseImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String title,
    String? store,
    required int amount,
    int? originalAmount,
    required String currency,
    required _i74gqg2v.ExpenseCategory category,
    required DateTime spentOn,
    _isc.UuidValue? payerId,
    required _iackjh30.SplitKind split,
    required int shareA,
    required int shareB,
    String? notes,
    _isc.UuidValue? recurringChargeId,
    _isc.UuidValue? createdBy,
    required DateTime createdAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         title: title,
         store: store,
         amount: amount,
         originalAmount: originalAmount,
         currency: currency,
         category: category,
         spentOn: spentOn,
         payerId: payerId,
         split: split,
         shareA: shareA,
         shareB: shareB,
         notes: notes,
         recurringChargeId: recurringChargeId,
         createdBy: createdBy,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Expense]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Expense copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? title,
    Object? store = _Undefined,
    int? amount,
    Object? originalAmount = _Undefined,
    String? currency,
    _i74gqg2v.ExpenseCategory? category,
    DateTime? spentOn,
    _isc.UuidValue? payerId = const _isc.$UndefinedUuidValue(),
    _iackjh30.SplitKind? split,
    int? shareA,
    int? shareB,
    Object? notes = _Undefined,
    _isc.UuidValue? recurringChargeId = const _isc.$UndefinedUuidValue(),
    _isc.UuidValue? createdBy = const _isc.$UndefinedUuidValue(),
    DateTime? createdAt,
  }) {
    return Expense(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      title: title ?? this.title,
      store: store is String? ? store : this.store,
      amount: amount ?? this.amount,
      originalAmount: originalAmount is int? ? originalAmount : this.originalAmount,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      spentOn: spentOn ?? this.spentOn,
      payerId: payerId is _isc.UndefinedSentinel ? this.payerId : payerId,
      split: split ?? this.split,
      shareA: shareA ?? this.shareA,
      shareB: shareB ?? this.shareB,
      notes: notes is String? ? notes : this.notes,
      recurringChargeId: recurringChargeId is _isc.UndefinedSentinel ? this.recurringChargeId : recurringChargeId,
      createdBy: createdBy is _isc.UndefinedSentinel ? this.createdBy : createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class ExpenseUpdateTable extends _isd.UpdateTable<ExpenseTable> {
  ExpenseUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(table.spaceId, value);

  _isd.ColumnValue<String, String> title(String value) => _isd.ColumnValue(table.title, value);

  _isd.ColumnValue<String, String> store(String? value) => _isd.ColumnValue(table.store, value);

  _isd.ColumnValue<int, int> amount(int value) => _isd.ColumnValue(table.amount, value);

  _isd.ColumnValue<int, int> originalAmount(int? value) => _isd.ColumnValue(table.originalAmount, value);

  _isd.ColumnValue<String, String> currency(String value) => _isd.ColumnValue(table.currency, value);

  _isd.ColumnValue<_i74gqg2v.ExpenseCategory, _i74gqg2v.ExpenseCategory> category(_i74gqg2v.ExpenseCategory value) =>
      _isd.ColumnValue(table.category, value);

  _isd.ColumnValue<DateTime, DateTime> spentOn(DateTime value) => _isd.ColumnValue(table.spentOn, value);

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> payerId(_isc.UuidValue? value) =>
      _isd.ColumnValue(table.payerId, value);

  _isd.ColumnValue<_iackjh30.SplitKind, _iackjh30.SplitKind> split(_iackjh30.SplitKind value) =>
      _isd.ColumnValue(table.split, value);

  _isd.ColumnValue<int, int> shareA(int value) => _isd.ColumnValue(table.shareA, value);

  _isd.ColumnValue<int, int> shareB(int value) => _isd.ColumnValue(table.shareB, value);

  _isd.ColumnValue<String, String> notes(String? value) => _isd.ColumnValue(table.notes, value);

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> recurringChargeId(_isc.UuidValue? value) =>
      _isd.ColumnValue(table.recurringChargeId, value);

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> createdBy(_isc.UuidValue? value) =>
      _isd.ColumnValue(table.createdBy, value);

  _isd.ColumnValue<DateTime, DateTime> createdAt(DateTime value) => _isd.ColumnValue(table.createdAt, value);
}

class ExpenseTable extends _isd.Table<_isc.UuidValue?> {
  ExpenseTable({super.tableRelation}) : super(tableName: 'expense') {
    updateTable = ExpenseUpdateTable(this);
    spaceId = _isd.ColumnInt('spaceId', this);
    title = _isd.ColumnString('title', this);
    store = _isd.ColumnString('store', this);
    amount = _isd.ColumnInt('amount', this);
    originalAmount = _isd.ColumnInt('originalAmount', this);
    currency = _isd.ColumnString('currency', this);
    category = _isd.ColumnEnum('category', this, _isd.EnumSerialization.byName);
    spentOn = _isd.ColumnDateTime('spentOn', this);
    payerId = _isd.ColumnUuid('payerId', this);
    split = _isd.ColumnEnum('split', this, _isd.EnumSerialization.byName);
    shareA = _isd.ColumnInt('shareA', this);
    shareB = _isd.ColumnInt('shareB', this);
    notes = _isd.ColumnString('notes', this);
    recurringChargeId = _isd.ColumnUuid('recurringChargeId', this);
    createdBy = _isd.ColumnUuid('createdBy', this);
    createdAt = _isd.ColumnDateTime('createdAt', this);
  }

  late final ExpenseUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString title;

  late final _isd.ColumnString store;

  late final _isd.ColumnInt amount;

  /// Original amount and currency when not PLN (amount is then converted).
  late final _isd.ColumnInt originalAmount;

  late final _isd.ColumnString currency;

  late final _isd.ColumnEnum<_i74gqg2v.ExpenseCategory> category;

  late final _isd.ColumnDateTime spentOn;

  /// Member who paid; null means the joint account (outside the balance).
  late final _isd.ColumnUuid payerId;

  late final _isd.ColumnEnum<_iackjh30.SplitKind> split;

  late final _isd.ColumnInt shareA;

  late final _isd.ColumnInt shareB;

  late final _isd.ColumnString notes;

  late final _isd.ColumnUuid recurringChargeId;

  late final _isd.ColumnUuid createdBy;

  late final _isd.ColumnDateTime createdAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    title,
    store,
    amount,
    originalAmount,
    currency,
    category,
    spentOn,
    payerId,
    split,
    shareA,
    shareB,
    notes,
    recurringChargeId,
    createdBy,
    createdAt,
  ];
}

class ExpenseInclude extends _isd.IncludeObject {
  ExpenseInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Expense.t;
}

class ExpenseIncludeList extends _isd.IncludeList {
  ExpenseIncludeList._({
    _isd.WhereExpressionBuilder<ExpenseTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Expense.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Expense.t;
}

class ExpenseRepository {
  const ExpenseRepository._();

  /// Returns a list of [Expense]s matching the given query parameters.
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
  Future<List<Expense>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ExpenseTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ExpenseTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Expense>(
      where: where?.call(Expense.t),
      orderBy: orderBy?.call(Expense.t),
      orderByList: orderByList?.call(Expense.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Expense]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Expense.t`.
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
  _ida.Stream<List<Expense>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ExpenseTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ExpenseTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Expense>(
      where: where?.call(Expense.t),
      orderBy: orderBy?.call(Expense.t),
      orderByList: orderByList?.call(Expense.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Expense] matching the given query parameters.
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
  Future<Expense?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ExpenseTable>? where,
    int? offset,
    _isd.OrderByBuilder<ExpenseTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Expense>(
      where: where?.call(Expense.t),
      orderBy: orderBy?.call(Expense.t),
      orderByList: orderByList?.call(Expense.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Expense] by its [id] or null if no such row exists.
  Future<Expense?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Expense>(id, transaction: transaction, lockMode: lockMode, lockBehavior: lockBehavior);
  }

  /// Inserts all [Expense]s in the list and returns the inserted rows.
  ///
  /// The returned [Expense]s will have their `id` fields set.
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
  Future<List<Expense>> insert(
    _isd.DatabaseSession session,
    List<Expense> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Expense>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Expense] and returns the inserted row.
  ///
  /// The returned [Expense] will have its `id` field set.
  Future<Expense> insertRow(_isd.DatabaseSession session, Expense row, {_isd.Transaction? transaction}) async {
    return session.db.insertRow<Expense>(row, transaction: transaction);
  }

  /// Upserts all [Expense]s in the list and returns the resulting rows.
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
  /// The returned [Expense]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Expense>> upsert(
    _isd.DatabaseSession session,
    List<Expense> rows, {
    required _isd.ColumnSelections<ExpenseTable> conflictColumns,
    _isd.ColumnSelections<ExpenseTable>? updateColumns,
    _isd.WhereExpressionBuilder<ExpenseTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Expense>(
      rows,
      conflictColumns: conflictColumns(Expense.t),
      updateColumns: updateColumns?.call(Expense.t),
      updateWhere: updateWhere?.call(Expense.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Expense] and returns the resulting row.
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
  /// The returned [Expense] will have its `id` field set.
  Future<Expense?> upsertRow(
    _isd.DatabaseSession session,
    Expense row, {
    required _isd.ColumnSelections<ExpenseTable> conflictColumns,
    _isd.ColumnSelections<ExpenseTable>? updateColumns,
    _isd.WhereExpressionBuilder<ExpenseTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Expense>(
      row,
      conflictColumns: conflictColumns(Expense.t),
      updateColumns: updateColumns?.call(Expense.t),
      updateWhere: updateWhere?.call(Expense.t),
      transaction: transaction,
    );
  }

  /// Updates all [Expense]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Expense>> update(
    _isd.DatabaseSession session,
    List<Expense> rows, {
    _isd.ColumnSelections<ExpenseTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Expense>(
      rows,
      columns: columns?.call(Expense.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Expense]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Expense> updateRow(
    _isd.DatabaseSession session,
    Expense row, {
    _isd.ColumnSelections<ExpenseTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<Expense>(row, columns: columns?.call(Expense.t), transaction: transaction);
  }

  /// Updates a single [Expense] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Expense?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<ExpenseUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<Expense>(
      id,
      columnValues: columnValues(Expense.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Expense]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Expense>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<ExpenseUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<ExpenseTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ExpenseTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Expense>(
      columnValues: columnValues(Expense.t.updateTable),
      where: where(Expense.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Expense.t),
      orderByList: orderByList?.call(Expense.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Expense]s in the list and returns the deleted rows.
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
  Future<List<Expense>> delete(
    _isd.DatabaseSession session,
    List<Expense> rows, {
    _isd.OrderByBuilder<ExpenseTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Expense>(
      rows,
      orderBy: orderBy?.call(Expense.t),
      orderByList: orderByList?.call(Expense.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Expense].
  Future<Expense> deleteRow(_isd.DatabaseSession session, Expense row, {_isd.Transaction? transaction}) async {
    return session.db.deleteRow<Expense>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Expense>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<ExpenseTable> where,
    _isd.OrderByBuilder<ExpenseTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Expense>(
      where: where(Expense.t),
      orderBy: orderBy?.call(Expense.t),
      orderByList: orderByList?.call(Expense.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ExpenseTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<Expense>(where: where?.call(Expense.t), limit: limit, transaction: transaction);
  }

  /// Acquires row-level locks on [Expense] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<ExpenseTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Expense>(
      where: where(Expense.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
