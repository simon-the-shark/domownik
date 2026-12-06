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

import '../expenses/split_kind.dart' as _iackjh30;

/// A receipt line of an expense split per line. Amounts in grosze; amount is after discount.
abstract class ExpenseItem implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  ExpenseItem._({
    this.id,
    this.spaceId,
    required this.expenseId,
    required this.name,
    required this.amount,
    required this.discount,
    required this.split,
    required this.shareA,
    required this.shareB,
    required this.position,
  });

  factory ExpenseItem({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue expenseId,
    required String name,
    required int amount,
    required int discount,
    required _iackjh30.SplitKind split,
    required int shareA,
    required int shareB,
    required int position,
  }) = _ExpenseItemImpl;

  factory ExpenseItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return ExpenseItem(
      id: jsonSerialization['id'] == null ? null : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      expenseId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['expenseId']),
      name: jsonSerialization['name'] as String,
      amount: jsonSerialization['amount'] as int,
      discount: jsonSerialization['discount'] as int,
      split: _iackjh30.SplitKind.fromJson((jsonSerialization['split'] as String)),
      shareA: jsonSerialization['shareA'] as int,
      shareB: jsonSerialization['shareB'] as int,
      position: jsonSerialization['position'] as int,
    );
  }

  static final t = ExpenseItemTable();

  static const db = ExpenseItemRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  _isc.UuidValue expenseId;

  String name;

  int amount;

  int discount;

  _iackjh30.SplitKind split;

  int shareA;

  int shareB;

  int position;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [ExpenseItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ExpenseItem copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    _isc.UuidValue? expenseId,
    String? name,
    int? amount,
    int? discount,
    _iackjh30.SplitKind? split,
    int? shareA,
    int? shareB,
    int? position,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ExpenseItem',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'expenseId': expenseId.toJson(),
      'name': name,
      'amount': amount,
      'discount': discount,
      'split': split.toJson(),
      'shareA': shareA,
      'shareB': shareB,
      'position': position,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ExpenseItem',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'expenseId': expenseId.toJson(),
      'name': name,
      'amount': amount,
      'discount': discount,
      'split': split.toJson(),
      'shareA': shareA,
      'shareB': shareB,
      'position': position,
    };
  }

  static ExpenseItemInclude include() {
    return ExpenseItemInclude._();
  }

  static ExpenseItemIncludeList includeList({
    _isd.WhereExpressionBuilder<ExpenseItemTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ExpenseItemTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseItemTable>? orderByList,
    ExpenseItemInclude? include,
  }) {
    return ExpenseItemIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ExpenseItem.t),
      orderByList: orderByList?.call(ExpenseItem.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExpenseItemImpl extends ExpenseItem {
  _ExpenseItemImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue expenseId,
    required String name,
    required int amount,
    required int discount,
    required _iackjh30.SplitKind split,
    required int shareA,
    required int shareB,
    required int position,
  }) : super._(
         id: id,
         spaceId: spaceId,
         expenseId: expenseId,
         name: name,
         amount: amount,
         discount: discount,
         split: split,
         shareA: shareA,
         shareB: shareB,
         position: position,
       );

  /// Returns a shallow copy of this [ExpenseItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ExpenseItem copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _isc.UuidValue? expenseId,
    String? name,
    int? amount,
    int? discount,
    _iackjh30.SplitKind? split,
    int? shareA,
    int? shareB,
    int? position,
  }) {
    return ExpenseItem(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      expenseId: expenseId ?? this.expenseId,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      discount: discount ?? this.discount,
      split: split ?? this.split,
      shareA: shareA ?? this.shareA,
      shareB: shareB ?? this.shareB,
      position: position ?? this.position,
    );
  }
}

class ExpenseItemUpdateTable extends _isd.UpdateTable<ExpenseItemTable> {
  ExpenseItemUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(table.spaceId, value);

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> expenseId(_isc.UuidValue value) =>
      _isd.ColumnValue(table.expenseId, value);

  _isd.ColumnValue<String, String> name(String value) => _isd.ColumnValue(table.name, value);

  _isd.ColumnValue<int, int> amount(int value) => _isd.ColumnValue(table.amount, value);

  _isd.ColumnValue<int, int> discount(int value) => _isd.ColumnValue(table.discount, value);

  _isd.ColumnValue<_iackjh30.SplitKind, _iackjh30.SplitKind> split(_iackjh30.SplitKind value) =>
      _isd.ColumnValue(table.split, value);

  _isd.ColumnValue<int, int> shareA(int value) => _isd.ColumnValue(table.shareA, value);

  _isd.ColumnValue<int, int> shareB(int value) => _isd.ColumnValue(table.shareB, value);

  _isd.ColumnValue<int, int> position(int value) => _isd.ColumnValue(table.position, value);
}

class ExpenseItemTable extends _isd.Table<_isc.UuidValue?> {
  ExpenseItemTable({super.tableRelation}) : super(tableName: 'expense_item') {
    updateTable = ExpenseItemUpdateTable(this);
    spaceId = _isd.ColumnInt('spaceId', this);
    expenseId = _isd.ColumnUuid('expenseId', this);
    name = _isd.ColumnString('name', this);
    amount = _isd.ColumnInt('amount', this);
    discount = _isd.ColumnInt('discount', this);
    split = _isd.ColumnEnum('split', this, _isd.EnumSerialization.byName);
    shareA = _isd.ColumnInt('shareA', this);
    shareB = _isd.ColumnInt('shareB', this);
    position = _isd.ColumnInt('position', this);
  }

  late final ExpenseItemUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnUuid expenseId;

  late final _isd.ColumnString name;

  late final _isd.ColumnInt amount;

  late final _isd.ColumnInt discount;

  late final _isd.ColumnEnum<_iackjh30.SplitKind> split;

  late final _isd.ColumnInt shareA;

  late final _isd.ColumnInt shareB;

  late final _isd.ColumnInt position;

  @override
  List<_isd.Column> get columns => [id, spaceId, expenseId, name, amount, discount, split, shareA, shareB, position];
}

class ExpenseItemInclude extends _isd.IncludeObject {
  ExpenseItemInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => ExpenseItem.t;
}

class ExpenseItemIncludeList extends _isd.IncludeList {
  ExpenseItemIncludeList._({
    _isd.WhereExpressionBuilder<ExpenseItemTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ExpenseItem.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => ExpenseItem.t;
}

class ExpenseItemRepository {
  const ExpenseItemRepository._();

  /// Returns a list of [ExpenseItem]s matching the given query parameters.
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
  Future<List<ExpenseItem>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ExpenseItemTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ExpenseItemTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseItemTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ExpenseItem>(
      where: where?.call(ExpenseItem.t),
      orderBy: orderBy?.call(ExpenseItem.t),
      orderByList: orderByList?.call(ExpenseItem.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ExpenseItem]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ExpenseItem.t`.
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
  _ida.Stream<List<ExpenseItem>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ExpenseItemTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ExpenseItemTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseItemTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ExpenseItem>(
      where: where?.call(ExpenseItem.t),
      orderBy: orderBy?.call(ExpenseItem.t),
      orderByList: orderByList?.call(ExpenseItem.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ExpenseItem] matching the given query parameters.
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
  Future<ExpenseItem?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ExpenseItemTable>? where,
    int? offset,
    _isd.OrderByBuilder<ExpenseItemTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseItemTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ExpenseItem>(
      where: where?.call(ExpenseItem.t),
      orderBy: orderBy?.call(ExpenseItem.t),
      orderByList: orderByList?.call(ExpenseItem.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ExpenseItem] by its [id] or null if no such row exists.
  Future<ExpenseItem?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ExpenseItem>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ExpenseItem]s in the list and returns the inserted rows.
  ///
  /// The returned [ExpenseItem]s will have their `id` fields set.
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
  Future<List<ExpenseItem>> insert(
    _isd.DatabaseSession session,
    List<ExpenseItem> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ExpenseItem>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ExpenseItem] and returns the inserted row.
  ///
  /// The returned [ExpenseItem] will have its `id` field set.
  Future<ExpenseItem> insertRow(_isd.DatabaseSession session, ExpenseItem row, {_isd.Transaction? transaction}) async {
    return session.db.insertRow<ExpenseItem>(row, transaction: transaction);
  }

  /// Upserts all [ExpenseItem]s in the list and returns the resulting rows.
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
  /// The returned [ExpenseItem]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExpenseItem>> upsert(
    _isd.DatabaseSession session,
    List<ExpenseItem> rows, {
    required _isd.ColumnSelections<ExpenseItemTable> conflictColumns,
    _isd.ColumnSelections<ExpenseItemTable>? updateColumns,
    _isd.WhereExpressionBuilder<ExpenseItemTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ExpenseItem>(
      rows,
      conflictColumns: conflictColumns(ExpenseItem.t),
      updateColumns: updateColumns?.call(ExpenseItem.t),
      updateWhere: updateWhere?.call(ExpenseItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ExpenseItem] and returns the resulting row.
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
  /// The returned [ExpenseItem] will have its `id` field set.
  Future<ExpenseItem?> upsertRow(
    _isd.DatabaseSession session,
    ExpenseItem row, {
    required _isd.ColumnSelections<ExpenseItemTable> conflictColumns,
    _isd.ColumnSelections<ExpenseItemTable>? updateColumns,
    _isd.WhereExpressionBuilder<ExpenseItemTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ExpenseItem>(
      row,
      conflictColumns: conflictColumns(ExpenseItem.t),
      updateColumns: updateColumns?.call(ExpenseItem.t),
      updateWhere: updateWhere?.call(ExpenseItem.t),
      transaction: transaction,
    );
  }

  /// Updates all [ExpenseItem]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExpenseItem>> update(
    _isd.DatabaseSession session,
    List<ExpenseItem> rows, {
    _isd.ColumnSelections<ExpenseItemTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ExpenseItem>(
      rows,
      columns: columns?.call(ExpenseItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ExpenseItem]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ExpenseItem> updateRow(
    _isd.DatabaseSession session,
    ExpenseItem row, {
    _isd.ColumnSelections<ExpenseItemTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<ExpenseItem>(row, columns: columns?.call(ExpenseItem.t), transaction: transaction);
  }

  /// Updates a single [ExpenseItem] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ExpenseItem?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<ExpenseItemUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<ExpenseItem>(
      id,
      columnValues: columnValues(ExpenseItem.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ExpenseItem]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExpenseItem>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<ExpenseItemUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<ExpenseItemTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ExpenseItemTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseItemTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ExpenseItem>(
      columnValues: columnValues(ExpenseItem.t.updateTable),
      where: where(ExpenseItem.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ExpenseItem.t),
      orderByList: orderByList?.call(ExpenseItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ExpenseItem]s in the list and returns the deleted rows.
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
  Future<List<ExpenseItem>> delete(
    _isd.DatabaseSession session,
    List<ExpenseItem> rows, {
    _isd.OrderByBuilder<ExpenseItemTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseItemTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ExpenseItem>(
      rows,
      orderBy: orderBy?.call(ExpenseItem.t),
      orderByList: orderByList?.call(ExpenseItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ExpenseItem].
  Future<ExpenseItem> deleteRow(_isd.DatabaseSession session, ExpenseItem row, {_isd.Transaction? transaction}) async {
    return session.db.deleteRow<ExpenseItem>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExpenseItem>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<ExpenseItemTable> where,
    _isd.OrderByBuilder<ExpenseItemTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseItemTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ExpenseItem>(
      where: where(ExpenseItem.t),
      orderBy: orderBy?.call(ExpenseItem.t),
      orderByList: orderByList?.call(ExpenseItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ExpenseItemTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<ExpenseItem>(where: where?.call(ExpenseItem.t), limit: limit, transaction: transaction);
  }

  /// Acquires row-level locks on [ExpenseItem] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<ExpenseItemTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ExpenseItem>(
      where: where(ExpenseItem.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
