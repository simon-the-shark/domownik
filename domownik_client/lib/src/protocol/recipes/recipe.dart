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

abstract class Recipe implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  Recipe._({
    this.id,
    this.spaceId,
    required this.title,
    required this.servings,
    this.totalMinutes,
    this.source,
    this.sourceUrl,
    required this.tags,
    this.notes,
    required this.favorite,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Recipe({
    _isc.UuidValue? id,
    int? spaceId,
    required String title,
    required int servings,
    int? totalMinutes,
    String? source,
    String? sourceUrl,
    required String tags,
    String? notes,
    required bool favorite,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _RecipeImpl;

  factory Recipe.fromJson(Map<String, dynamic> jsonSerialization) {
    return Recipe(
      id: jsonSerialization['id'] == null ? null : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      title: jsonSerialization['title'] as String,
      servings: jsonSerialization['servings'] as int,
      totalMinutes: jsonSerialization['totalMinutes'] as int?,
      source: jsonSerialization['source'] as String?,
      sourceUrl: jsonSerialization['sourceUrl'] as String?,
      tags: jsonSerialization['tags'] as String,
      notes: jsonSerialization['notes'] as String?,
      favorite: _isc.BoolJsonExtension.fromJson(jsonSerialization['favorite']),
      createdAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = RecipeTable();

  static const db = RecipeRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String title;

  int servings;

  int? totalMinutes;

  /// Where it came from: a website name, "Cookidoo", "od mamy".
  String? source;

  String? sourceUrl;

  /// Comma-separated tags (obiad, szybkie, Thermomix).
  String tags;

  String? notes;

  bool favorite;

  DateTime createdAt;

  DateTime updatedAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [Recipe]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Recipe copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? title,
    int? servings,
    int? totalMinutes,
    String? source,
    String? sourceUrl,
    String? tags,
    String? notes,
    bool? favorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Recipe',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'title': title,
      'servings': servings,
      if (totalMinutes != null) 'totalMinutes': totalMinutes,
      if (source != null) 'source': source,
      if (sourceUrl != null) 'sourceUrl': sourceUrl,
      'tags': tags,
      if (notes != null) 'notes': notes,
      'favorite': favorite,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Recipe',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'title': title,
      'servings': servings,
      if (totalMinutes != null) 'totalMinutes': totalMinutes,
      if (source != null) 'source': source,
      if (sourceUrl != null) 'sourceUrl': sourceUrl,
      'tags': tags,
      if (notes != null) 'notes': notes,
      'favorite': favorite,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static RecipeInclude include() {
    return RecipeInclude._();
  }

  static RecipeIncludeList includeList({
    _isd.WhereExpressionBuilder<RecipeTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<RecipeTable>? orderBy,
    _isd.OrderByListBuilder<RecipeTable>? orderByList,
    RecipeInclude? include,
  }) {
    return RecipeIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Recipe.t),
      orderByList: orderByList?.call(Recipe.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RecipeImpl extends Recipe {
  _RecipeImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String title,
    required int servings,
    int? totalMinutes,
    String? source,
    String? sourceUrl,
    required String tags,
    String? notes,
    required bool favorite,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         title: title,
         servings: servings,
         totalMinutes: totalMinutes,
         source: source,
         sourceUrl: sourceUrl,
         tags: tags,
         notes: notes,
         favorite: favorite,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Recipe]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Recipe copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? title,
    int? servings,
    Object? totalMinutes = _Undefined,
    Object? source = _Undefined,
    Object? sourceUrl = _Undefined,
    String? tags,
    Object? notes = _Undefined,
    bool? favorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Recipe(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      title: title ?? this.title,
      servings: servings ?? this.servings,
      totalMinutes: totalMinutes is int? ? totalMinutes : this.totalMinutes,
      source: source is String? ? source : this.source,
      sourceUrl: sourceUrl is String? ? sourceUrl : this.sourceUrl,
      tags: tags ?? this.tags,
      notes: notes is String? ? notes : this.notes,
      favorite: favorite ?? this.favorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class RecipeUpdateTable extends _isd.UpdateTable<RecipeTable> {
  RecipeUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(table.spaceId, value);

  _isd.ColumnValue<String, String> title(String value) => _isd.ColumnValue(table.title, value);

  _isd.ColumnValue<int, int> servings(int value) => _isd.ColumnValue(table.servings, value);

  _isd.ColumnValue<int, int> totalMinutes(int? value) => _isd.ColumnValue(table.totalMinutes, value);

  _isd.ColumnValue<String, String> source(String? value) => _isd.ColumnValue(table.source, value);

  _isd.ColumnValue<String, String> sourceUrl(String? value) => _isd.ColumnValue(table.sourceUrl, value);

  _isd.ColumnValue<String, String> tags(String value) => _isd.ColumnValue(table.tags, value);

  _isd.ColumnValue<String, String> notes(String? value) => _isd.ColumnValue(table.notes, value);

  _isd.ColumnValue<bool, bool> favorite(bool value) => _isd.ColumnValue(table.favorite, value);

  _isd.ColumnValue<DateTime, DateTime> createdAt(DateTime value) => _isd.ColumnValue(table.createdAt, value);

  _isd.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) => _isd.ColumnValue(table.updatedAt, value);
}

class RecipeTable extends _isd.Table<_isc.UuidValue?> {
  RecipeTable({super.tableRelation}) : super(tableName: 'recipe') {
    updateTable = RecipeUpdateTable(this);
    spaceId = _isd.ColumnInt('spaceId', this);
    title = _isd.ColumnString('title', this);
    servings = _isd.ColumnInt('servings', this);
    totalMinutes = _isd.ColumnInt('totalMinutes', this);
    source = _isd.ColumnString('source', this);
    sourceUrl = _isd.ColumnString('sourceUrl', this);
    tags = _isd.ColumnString('tags', this);
    notes = _isd.ColumnString('notes', this);
    favorite = _isd.ColumnBool('favorite', this);
    createdAt = _isd.ColumnDateTime('createdAt', this);
    updatedAt = _isd.ColumnDateTime('updatedAt', this);
  }

  late final RecipeUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString title;

  late final _isd.ColumnInt servings;

  late final _isd.ColumnInt totalMinutes;

  /// Where it came from: a website name, "Cookidoo", "od mamy".
  late final _isd.ColumnString source;

  late final _isd.ColumnString sourceUrl;

  /// Comma-separated tags (obiad, szybkie, Thermomix).
  late final _isd.ColumnString tags;

  late final _isd.ColumnString notes;

  late final _isd.ColumnBool favorite;

  late final _isd.ColumnDateTime createdAt;

  late final _isd.ColumnDateTime updatedAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    title,
    servings,
    totalMinutes,
    source,
    sourceUrl,
    tags,
    notes,
    favorite,
    createdAt,
    updatedAt,
  ];
}

class RecipeInclude extends _isd.IncludeObject {
  RecipeInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Recipe.t;
}

class RecipeIncludeList extends _isd.IncludeList {
  RecipeIncludeList._({
    _isd.WhereExpressionBuilder<RecipeTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Recipe.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Recipe.t;
}

class RecipeRepository {
  const RecipeRepository._();

  /// Returns a list of [Recipe]s matching the given query parameters.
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
  Future<List<Recipe>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<RecipeTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<RecipeTable>? orderBy,
    _isd.OrderByListBuilder<RecipeTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Recipe>(
      where: where?.call(Recipe.t),
      orderBy: orderBy?.call(Recipe.t),
      orderByList: orderByList?.call(Recipe.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Recipe]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Recipe.t`.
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
  _ida.Stream<List<Recipe>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<RecipeTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<RecipeTable>? orderBy,
    _isd.OrderByListBuilder<RecipeTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Recipe>(
      where: where?.call(Recipe.t),
      orderBy: orderBy?.call(Recipe.t),
      orderByList: orderByList?.call(Recipe.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Recipe] matching the given query parameters.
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
  Future<Recipe?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<RecipeTable>? where,
    int? offset,
    _isd.OrderByBuilder<RecipeTable>? orderBy,
    _isd.OrderByListBuilder<RecipeTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Recipe>(
      where: where?.call(Recipe.t),
      orderBy: orderBy?.call(Recipe.t),
      orderByList: orderByList?.call(Recipe.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Recipe] by its [id] or null if no such row exists.
  Future<Recipe?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Recipe>(id, transaction: transaction, lockMode: lockMode, lockBehavior: lockBehavior);
  }

  /// Inserts all [Recipe]s in the list and returns the inserted rows.
  ///
  /// The returned [Recipe]s will have their `id` fields set.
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
  Future<List<Recipe>> insert(
    _isd.DatabaseSession session,
    List<Recipe> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Recipe>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Recipe] and returns the inserted row.
  ///
  /// The returned [Recipe] will have its `id` field set.
  Future<Recipe> insertRow(_isd.DatabaseSession session, Recipe row, {_isd.Transaction? transaction}) async {
    return session.db.insertRow<Recipe>(row, transaction: transaction);
  }

  /// Upserts all [Recipe]s in the list and returns the resulting rows.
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
  /// The returned [Recipe]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Recipe>> upsert(
    _isd.DatabaseSession session,
    List<Recipe> rows, {
    required _isd.ColumnSelections<RecipeTable> conflictColumns,
    _isd.ColumnSelections<RecipeTable>? updateColumns,
    _isd.WhereExpressionBuilder<RecipeTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Recipe>(
      rows,
      conflictColumns: conflictColumns(Recipe.t),
      updateColumns: updateColumns?.call(Recipe.t),
      updateWhere: updateWhere?.call(Recipe.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Recipe] and returns the resulting row.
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
  /// The returned [Recipe] will have its `id` field set.
  Future<Recipe?> upsertRow(
    _isd.DatabaseSession session,
    Recipe row, {
    required _isd.ColumnSelections<RecipeTable> conflictColumns,
    _isd.ColumnSelections<RecipeTable>? updateColumns,
    _isd.WhereExpressionBuilder<RecipeTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Recipe>(
      row,
      conflictColumns: conflictColumns(Recipe.t),
      updateColumns: updateColumns?.call(Recipe.t),
      updateWhere: updateWhere?.call(Recipe.t),
      transaction: transaction,
    );
  }

  /// Updates all [Recipe]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Recipe>> update(
    _isd.DatabaseSession session,
    List<Recipe> rows, {
    _isd.ColumnSelections<RecipeTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Recipe>(
      rows,
      columns: columns?.call(Recipe.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Recipe]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Recipe> updateRow(
    _isd.DatabaseSession session,
    Recipe row, {
    _isd.ColumnSelections<RecipeTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<Recipe>(row, columns: columns?.call(Recipe.t), transaction: transaction);
  }

  /// Updates a single [Recipe] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Recipe?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<RecipeUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<Recipe>(
      id,
      columnValues: columnValues(Recipe.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Recipe]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Recipe>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<RecipeUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<RecipeTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<RecipeTable>? orderBy,
    _isd.OrderByListBuilder<RecipeTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Recipe>(
      columnValues: columnValues(Recipe.t.updateTable),
      where: where(Recipe.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Recipe.t),
      orderByList: orderByList?.call(Recipe.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Recipe]s in the list and returns the deleted rows.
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
  Future<List<Recipe>> delete(
    _isd.DatabaseSession session,
    List<Recipe> rows, {
    _isd.OrderByBuilder<RecipeTable>? orderBy,
    _isd.OrderByListBuilder<RecipeTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Recipe>(
      rows,
      orderBy: orderBy?.call(Recipe.t),
      orderByList: orderByList?.call(Recipe.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Recipe].
  Future<Recipe> deleteRow(_isd.DatabaseSession session, Recipe row, {_isd.Transaction? transaction}) async {
    return session.db.deleteRow<Recipe>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Recipe>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<RecipeTable> where,
    _isd.OrderByBuilder<RecipeTable>? orderBy,
    _isd.OrderByListBuilder<RecipeTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Recipe>(
      where: where(Recipe.t),
      orderBy: orderBy?.call(Recipe.t),
      orderByList: orderByList?.call(Recipe.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<RecipeTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<Recipe>(where: where?.call(Recipe.t), limit: limit, transaction: transaction);
  }

  /// Acquires row-level locks on [Recipe] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<RecipeTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Recipe>(
      where: where(Recipe.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
