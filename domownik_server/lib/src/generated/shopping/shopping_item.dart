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

import '../shopping/shop_section.dart' as _i745mrpy;
import '../shopping/shopping_source.dart' as _i5bkzu4x;

/// A position on the one shared shopping list.
abstract class ShoppingItem implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  ShoppingItem._({
    this.id,
    this.spaceId,
    required this.name,
    this.quantity,
    this.unit,
    required this.section,
    required this.source,
    this.sourceLabel,
    this.addedBy,
    this.checkedBy,
    this.checkedAt,
    this.cookidooId,
    required this.createdAt,
  });

  factory ShoppingItem({
    _is.UuidValue? id,
    int? spaceId,
    required String name,
    double? quantity,
    String? unit,
    required _i745mrpy.ShopSection section,
    required _i5bkzu4x.ShoppingSource source,
    String? sourceLabel,
    _is.UuidValue? addedBy,
    _is.UuidValue? checkedBy,
    DateTime? checkedAt,
    String? cookidooId,
    required DateTime createdAt,
  }) = _ShoppingItemImpl;

  factory ShoppingItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return ShoppingItem(
      id: jsonSerialization['id'] == null ? null : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      quantity: (jsonSerialization['quantity'] as num?)?.toDouble(),
      unit: jsonSerialization['unit'] as String?,
      section: _i745mrpy.ShopSection.fromJson((jsonSerialization['section'] as String)),
      source: _i5bkzu4x.ShoppingSource.fromJson((jsonSerialization['source'] as String)),
      sourceLabel: jsonSerialization['sourceLabel'] as String?,
      addedBy: jsonSerialization['addedBy'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['addedBy']),
      checkedBy: jsonSerialization['checkedBy'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['checkedBy']),
      checkedAt: jsonSerialization['checkedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['checkedAt']),
      cookidooId: jsonSerialization['cookidooId'] as String?,
      createdAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = ShoppingItemTable();

  static const db = ShoppingItemRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  double? quantity;

  String? unit;

  _i745mrpy.ShopSection section;

  _i5bkzu4x.ShoppingSource source;

  /// Recipe title, "Cookidoo" recipe or medicine name the item came from.
  String? sourceLabel;

  _is.UuidValue? addedBy;

  _is.UuidValue? checkedBy;

  DateTime? checkedAt;

  /// Id of the matching Cookidoo item: an ingredient (source cookidoo) or an additional item (source manual).
  String? cookidooId;

  DateTime createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [ShoppingItem]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ShoppingItem copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    double? quantity,
    String? unit,
    _i745mrpy.ShopSection? section,
    _i5bkzu4x.ShoppingSource? source,
    String? sourceLabel,
    _is.UuidValue? addedBy = const _is.$UndefinedUuidValue(),
    _is.UuidValue? checkedBy = const _is.$UndefinedUuidValue(),
    DateTime? checkedAt = const _is.$UndefinedDateTime(),
    String? cookidooId,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ShoppingItem',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (quantity != null) 'quantity': quantity,
      if (unit != null) 'unit': unit,
      'section': section.toJson(),
      'source': source.toJson(),
      if (sourceLabel != null) 'sourceLabel': sourceLabel,
      if (addedBy != null) 'addedBy': addedBy?.toJson(),
      if (checkedBy != null) 'checkedBy': checkedBy?.toJson(),
      if (checkedAt != null) 'checkedAt': checkedAt?.toJson(),
      if (cookidooId != null) 'cookidooId': cookidooId,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ShoppingItem',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (quantity != null) 'quantity': quantity,
      if (unit != null) 'unit': unit,
      'section': section.toJson(),
      'source': source.toJson(),
      if (sourceLabel != null) 'sourceLabel': sourceLabel,
      if (addedBy != null) 'addedBy': addedBy?.toJson(),
      if (checkedBy != null) 'checkedBy': checkedBy?.toJson(),
      if (checkedAt != null) 'checkedAt': checkedAt?.toJson(),
      if (cookidooId != null) 'cookidooId': cookidooId,
      'createdAt': createdAt.toJson(),
    };
  }

  static ShoppingItemInclude include() {
    return ShoppingItemInclude._();
  }

  static ShoppingItemIncludeList includeList({
    _is.WhereExpressionBuilder<ShoppingItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ShoppingItemTable>? orderBy,
    _is.OrderByListBuilder<ShoppingItemTable>? orderByList,
    ShoppingItemInclude? include,
  }) {
    return ShoppingItemIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ShoppingItem.t),
      orderByList: orderByList?.call(ShoppingItem.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ShoppingItemImpl extends ShoppingItem {
  _ShoppingItemImpl({
    _is.UuidValue? id,
    int? spaceId,
    required String name,
    double? quantity,
    String? unit,
    required _i745mrpy.ShopSection section,
    required _i5bkzu4x.ShoppingSource source,
    String? sourceLabel,
    _is.UuidValue? addedBy,
    _is.UuidValue? checkedBy,
    DateTime? checkedAt,
    String? cookidooId,
    required DateTime createdAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         quantity: quantity,
         unit: unit,
         section: section,
         source: source,
         sourceLabel: sourceLabel,
         addedBy: addedBy,
         checkedBy: checkedBy,
         checkedAt: checkedAt,
         cookidooId: cookidooId,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ShoppingItem]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ShoppingItem copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    Object? quantity = _Undefined,
    Object? unit = _Undefined,
    _i745mrpy.ShopSection? section,
    _i5bkzu4x.ShoppingSource? source,
    Object? sourceLabel = _Undefined,
    _is.UuidValue? addedBy = const _is.$UndefinedUuidValue(),
    _is.UuidValue? checkedBy = const _is.$UndefinedUuidValue(),
    DateTime? checkedAt = const _is.$UndefinedDateTime(),
    Object? cookidooId = _Undefined,
    DateTime? createdAt,
  }) {
    return ShoppingItem(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      quantity: quantity is double? ? quantity : this.quantity,
      unit: unit is String? ? unit : this.unit,
      section: section ?? this.section,
      source: source ?? this.source,
      sourceLabel: sourceLabel is String? ? sourceLabel : this.sourceLabel,
      addedBy: addedBy is _is.UndefinedSentinel ? this.addedBy : addedBy,
      checkedBy: checkedBy is _is.UndefinedSentinel ? this.checkedBy : checkedBy,
      checkedAt: checkedAt is _is.UndefinedSentinel ? this.checkedAt : checkedAt,
      cookidooId: cookidooId is String? ? cookidooId : this.cookidooId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class ShoppingItemUpdateTable extends _is.UpdateTable<ShoppingItemTable> {
  ShoppingItemUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(table.spaceId, value);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(table.name, value);

  _is.ColumnValue<double, double> quantity(double? value) => _is.ColumnValue(table.quantity, value);

  _is.ColumnValue<String, String> unit(String? value) => _is.ColumnValue(table.unit, value);

  _is.ColumnValue<_i745mrpy.ShopSection, _i745mrpy.ShopSection> section(_i745mrpy.ShopSection value) =>
      _is.ColumnValue(table.section, value);

  _is.ColumnValue<_i5bkzu4x.ShoppingSource, _i5bkzu4x.ShoppingSource> source(_i5bkzu4x.ShoppingSource value) =>
      _is.ColumnValue(table.source, value);

  _is.ColumnValue<String, String> sourceLabel(String? value) => _is.ColumnValue(table.sourceLabel, value);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> addedBy(_is.UuidValue? value) => _is.ColumnValue(table.addedBy, value);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> checkedBy(_is.UuidValue? value) =>
      _is.ColumnValue(table.checkedBy, value);

  _is.ColumnValue<DateTime, DateTime> checkedAt(DateTime? value) => _is.ColumnValue(table.checkedAt, value);

  _is.ColumnValue<String, String> cookidooId(String? value) => _is.ColumnValue(table.cookidooId, value);

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) => _is.ColumnValue(table.createdAt, value);
}

class ShoppingItemTable extends _is.Table<_is.UuidValue?> {
  ShoppingItemTable({super.tableRelation}) : super(tableName: 'shopping_item') {
    updateTable = ShoppingItemUpdateTable(this);
    spaceId = _is.ColumnInt('spaceId', this);
    name = _is.ColumnString('name', this);
    quantity = _is.ColumnDouble('quantity', this);
    unit = _is.ColumnString('unit', this);
    section = _is.ColumnEnum('section', this, _is.EnumSerialization.byName);
    source = _is.ColumnEnum('source', this, _is.EnumSerialization.byName);
    sourceLabel = _is.ColumnString('sourceLabel', this);
    addedBy = _is.ColumnUuid('addedBy', this);
    checkedBy = _is.ColumnUuid('checkedBy', this);
    checkedAt = _is.ColumnDateTime('checkedAt', this);
    cookidooId = _is.ColumnString('cookidooId', this);
    createdAt = _is.ColumnDateTime('createdAt', this);
  }

  late final ShoppingItemUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  late final _is.ColumnString name;

  late final _is.ColumnDouble quantity;

  late final _is.ColumnString unit;

  late final _is.ColumnEnum<_i745mrpy.ShopSection> section;

  late final _is.ColumnEnum<_i5bkzu4x.ShoppingSource> source;

  /// Recipe title, "Cookidoo" recipe or medicine name the item came from.
  late final _is.ColumnString sourceLabel;

  late final _is.ColumnUuid addedBy;

  late final _is.ColumnUuid checkedBy;

  late final _is.ColumnDateTime checkedAt;

  /// Id of the matching Cookidoo item: an ingredient (source cookidoo) or an additional item (source manual).
  late final _is.ColumnString cookidooId;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    spaceId,
    name,
    quantity,
    unit,
    section,
    source,
    sourceLabel,
    addedBy,
    checkedBy,
    checkedAt,
    cookidooId,
    createdAt,
  ];
}

class ShoppingItemInclude extends _is.IncludeObject {
  ShoppingItemInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => ShoppingItem.t;
}

class ShoppingItemIncludeList extends _is.IncludeList {
  ShoppingItemIncludeList._({
    _is.WhereExpressionBuilder<ShoppingItemTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ShoppingItem.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => ShoppingItem.t;
}

class ShoppingItemRepository {
  const ShoppingItemRepository._();

  /// Returns a list of [ShoppingItem]s matching the given query parameters.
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
  Future<List<ShoppingItem>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ShoppingItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ShoppingItemTable>? orderBy,
    _is.OrderByListBuilder<ShoppingItemTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ShoppingItem>(
      where: where?.call(ShoppingItem.t),
      orderBy: orderBy?.call(ShoppingItem.t),
      orderByList: orderByList?.call(ShoppingItem.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ShoppingItem]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ShoppingItem.t`.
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
  _ida.Stream<List<ShoppingItem>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ShoppingItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ShoppingItemTable>? orderBy,
    _is.OrderByListBuilder<ShoppingItemTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ShoppingItem>(
      where: where?.call(ShoppingItem.t),
      orderBy: orderBy?.call(ShoppingItem.t),
      orderByList: orderByList?.call(ShoppingItem.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ShoppingItem] matching the given query parameters.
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
  Future<ShoppingItem?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ShoppingItemTable>? where,
    int? offset,
    _is.OrderByBuilder<ShoppingItemTable>? orderBy,
    _is.OrderByListBuilder<ShoppingItemTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ShoppingItem>(
      where: where?.call(ShoppingItem.t),
      orderBy: orderBy?.call(ShoppingItem.t),
      orderByList: orderByList?.call(ShoppingItem.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ShoppingItem] by its [id] or null if no such row exists.
  Future<ShoppingItem?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ShoppingItem>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ShoppingItem]s in the list and returns the inserted rows.
  ///
  /// The returned [ShoppingItem]s will have their `id` fields set.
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
  Future<List<ShoppingItem>> insert(
    _is.DatabaseSession session,
    List<ShoppingItem> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ShoppingItem>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ShoppingItem] and returns the inserted row.
  ///
  /// The returned [ShoppingItem] will have its `id` field set.
  Future<ShoppingItem> insertRow(_is.DatabaseSession session, ShoppingItem row, {_is.Transaction? transaction}) async {
    return session.db.insertRow<ShoppingItem>(row, transaction: transaction);
  }

  /// Upserts all [ShoppingItem]s in the list and returns the resulting rows.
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
  /// The returned [ShoppingItem]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ShoppingItem>> upsert(
    _is.DatabaseSession session,
    List<ShoppingItem> rows, {
    required _is.ColumnSelections<ShoppingItemTable> conflictColumns,
    _is.ColumnSelections<ShoppingItemTable>? updateColumns,
    _is.WhereExpressionBuilder<ShoppingItemTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ShoppingItem>(
      rows,
      conflictColumns: conflictColumns(ShoppingItem.t),
      updateColumns: updateColumns?.call(ShoppingItem.t),
      updateWhere: updateWhere?.call(ShoppingItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ShoppingItem] and returns the resulting row.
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
  /// The returned [ShoppingItem] will have its `id` field set.
  Future<ShoppingItem?> upsertRow(
    _is.DatabaseSession session,
    ShoppingItem row, {
    required _is.ColumnSelections<ShoppingItemTable> conflictColumns,
    _is.ColumnSelections<ShoppingItemTable>? updateColumns,
    _is.WhereExpressionBuilder<ShoppingItemTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ShoppingItem>(
      row,
      conflictColumns: conflictColumns(ShoppingItem.t),
      updateColumns: updateColumns?.call(ShoppingItem.t),
      updateWhere: updateWhere?.call(ShoppingItem.t),
      transaction: transaction,
    );
  }

  /// Updates all [ShoppingItem]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ShoppingItem>> update(
    _is.DatabaseSession session,
    List<ShoppingItem> rows, {
    _is.ColumnSelections<ShoppingItemTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ShoppingItem>(
      rows,
      columns: columns?.call(ShoppingItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ShoppingItem]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ShoppingItem> updateRow(
    _is.DatabaseSession session,
    ShoppingItem row, {
    _is.ColumnSelections<ShoppingItemTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ShoppingItem>(row, columns: columns?.call(ShoppingItem.t), transaction: transaction);
  }

  /// Updates a single [ShoppingItem] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ShoppingItem?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<ShoppingItemUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ShoppingItem>(
      id,
      columnValues: columnValues(ShoppingItem.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ShoppingItem]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ShoppingItem>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ShoppingItemUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ShoppingItemTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ShoppingItemTable>? orderBy,
    _is.OrderByListBuilder<ShoppingItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ShoppingItem>(
      columnValues: columnValues(ShoppingItem.t.updateTable),
      where: where(ShoppingItem.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ShoppingItem.t),
      orderByList: orderByList?.call(ShoppingItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ShoppingItem]s in the list and returns the deleted rows.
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
  Future<List<ShoppingItem>> delete(
    _is.DatabaseSession session,
    List<ShoppingItem> rows, {
    _is.OrderByBuilder<ShoppingItemTable>? orderBy,
    _is.OrderByListBuilder<ShoppingItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ShoppingItem>(
      rows,
      orderBy: orderBy?.call(ShoppingItem.t),
      orderByList: orderByList?.call(ShoppingItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ShoppingItem].
  Future<ShoppingItem> deleteRow(_is.DatabaseSession session, ShoppingItem row, {_is.Transaction? transaction}) async {
    return session.db.deleteRow<ShoppingItem>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ShoppingItem>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ShoppingItemTable> where,
    _is.OrderByBuilder<ShoppingItemTable>? orderBy,
    _is.OrderByListBuilder<ShoppingItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ShoppingItem>(
      where: where(ShoppingItem.t),
      orderBy: orderBy?.call(ShoppingItem.t),
      orderByList: orderByList?.call(ShoppingItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ShoppingItemTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ShoppingItem>(where: where?.call(ShoppingItem.t), limit: limit, transaction: transaction);
  }

  /// Acquires row-level locks on [ShoppingItem] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ShoppingItemTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ShoppingItem>(
      where: where(ShoppingItem.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
