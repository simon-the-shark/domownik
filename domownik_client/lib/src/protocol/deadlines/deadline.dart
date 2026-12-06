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

import '../deadlines/deadline_repeat.dart' as _ifsfxres;
import '../deadlines/deadline_type.dart' as _izrwwps4;

/// A deadline in the safe: an all-day event in the "Dom" calendar.
abstract class Deadline implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  Deadline._({
    this.id,
    this.spaceId,
    required this.title,
    required this.type,
    required this.dueOn,
    this.memberId,
    required this.repeat,
    this.notes,
    this.doneAt,
    this.googleEventId,
    this.updatedAt,
    this.googleSyncedAt,
    this.deletedInGoogleAt,
    required this.createdAt,
  });

  factory Deadline({
    _isc.UuidValue? id,
    int? spaceId,
    required String title,
    required _izrwwps4.DeadlineType type,
    required DateTime dueOn,
    _isc.UuidValue? memberId,
    required _ifsfxres.DeadlineRepeat repeat,
    String? notes,
    DateTime? doneAt,
    String? googleEventId,
    DateTime? updatedAt,
    DateTime? googleSyncedAt,
    DateTime? deletedInGoogleAt,
    required DateTime createdAt,
  }) = _DeadlineImpl;

  factory Deadline.fromJson(Map<String, dynamic> jsonSerialization) {
    return Deadline(
      id: jsonSerialization['id'] == null ? null : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      title: jsonSerialization['title'] as String,
      type: _izrwwps4.DeadlineType.fromJson((jsonSerialization['type'] as String)),
      dueOn: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['dueOn']),
      memberId: jsonSerialization['memberId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['memberId']),
      repeat: _ifsfxres.DeadlineRepeat.fromJson((jsonSerialization['repeat'] as String)),
      notes: jsonSerialization['notes'] as String?,
      doneAt: jsonSerialization['doneAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['doneAt']),
      googleEventId: jsonSerialization['googleEventId'] as String?,
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
      googleSyncedAt: jsonSerialization['googleSyncedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['googleSyncedAt']),
      deletedInGoogleAt: jsonSerialization['deletedInGoogleAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['deletedInGoogleAt']),
      createdAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = DeadlineTable();

  static const db = DeadlineRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String title;

  _izrwwps4.DeadlineType type;

  DateTime dueOn;

  _isc.UuidValue? memberId;

  _ifsfxres.DeadlineRepeat repeat;

  String? notes;

  DateTime? doneAt;

  /// The all-day event in the "Dom" Google calendar.
  String? googleEventId;

  /// Last local edit; newer than googleSyncedAt means the change still has to go to Google.
  DateTime? updatedAt;

  DateTime? googleSyncedAt;

  /// The event was deleted in Google: the deadline waits for confirmation instead of disappearing.
  DateTime? deletedInGoogleAt;

  DateTime createdAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [Deadline]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Deadline copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? title,
    _izrwwps4.DeadlineType? type,
    DateTime? dueOn,
    _isc.UuidValue? memberId = const _isc.$UndefinedUuidValue(),
    _ifsfxres.DeadlineRepeat? repeat,
    String? notes,
    DateTime? doneAt = const _isc.$UndefinedDateTime(),
    String? googleEventId,
    DateTime? updatedAt = const _isc.$UndefinedDateTime(),
    DateTime? googleSyncedAt = const _isc.$UndefinedDateTime(),
    DateTime? deletedInGoogleAt = const _isc.$UndefinedDateTime(),
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Deadline',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'title': title,
      'type': type.toJson(),
      'dueOn': dueOn.toJson(),
      if (memberId != null) 'memberId': memberId?.toJson(),
      'repeat': repeat.toJson(),
      if (notes != null) 'notes': notes,
      if (doneAt != null) 'doneAt': doneAt?.toJson(),
      if (googleEventId != null) 'googleEventId': googleEventId,
      if (updatedAt != null) 'updatedAt': updatedAt?.toJson(),
      if (googleSyncedAt != null) 'googleSyncedAt': googleSyncedAt?.toJson(),
      if (deletedInGoogleAt != null) 'deletedInGoogleAt': deletedInGoogleAt?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Deadline',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'title': title,
      'type': type.toJson(),
      'dueOn': dueOn.toJson(),
      if (memberId != null) 'memberId': memberId?.toJson(),
      'repeat': repeat.toJson(),
      if (notes != null) 'notes': notes,
      if (doneAt != null) 'doneAt': doneAt?.toJson(),
      if (googleEventId != null) 'googleEventId': googleEventId,
      if (updatedAt != null) 'updatedAt': updatedAt?.toJson(),
      if (googleSyncedAt != null) 'googleSyncedAt': googleSyncedAt?.toJson(),
      if (deletedInGoogleAt != null) 'deletedInGoogleAt': deletedInGoogleAt?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  static DeadlineInclude include() {
    return DeadlineInclude._();
  }

  static DeadlineIncludeList includeList({
    _isd.WhereExpressionBuilder<DeadlineTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<DeadlineTable>? orderBy,
    _isd.OrderByListBuilder<DeadlineTable>? orderByList,
    DeadlineInclude? include,
  }) {
    return DeadlineIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Deadline.t),
      orderByList: orderByList?.call(Deadline.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DeadlineImpl extends Deadline {
  _DeadlineImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String title,
    required _izrwwps4.DeadlineType type,
    required DateTime dueOn,
    _isc.UuidValue? memberId,
    required _ifsfxres.DeadlineRepeat repeat,
    String? notes,
    DateTime? doneAt,
    String? googleEventId,
    DateTime? updatedAt,
    DateTime? googleSyncedAt,
    DateTime? deletedInGoogleAt,
    required DateTime createdAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         title: title,
         type: type,
         dueOn: dueOn,
         memberId: memberId,
         repeat: repeat,
         notes: notes,
         doneAt: doneAt,
         googleEventId: googleEventId,
         updatedAt: updatedAt,
         googleSyncedAt: googleSyncedAt,
         deletedInGoogleAt: deletedInGoogleAt,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Deadline]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Deadline copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? title,
    _izrwwps4.DeadlineType? type,
    DateTime? dueOn,
    _isc.UuidValue? memberId = const _isc.$UndefinedUuidValue(),
    _ifsfxres.DeadlineRepeat? repeat,
    Object? notes = _Undefined,
    DateTime? doneAt = const _isc.$UndefinedDateTime(),
    Object? googleEventId = _Undefined,
    DateTime? updatedAt = const _isc.$UndefinedDateTime(),
    DateTime? googleSyncedAt = const _isc.$UndefinedDateTime(),
    DateTime? deletedInGoogleAt = const _isc.$UndefinedDateTime(),
    DateTime? createdAt,
  }) {
    return Deadline(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      title: title ?? this.title,
      type: type ?? this.type,
      dueOn: dueOn ?? this.dueOn,
      memberId: memberId is _isc.UndefinedSentinel ? this.memberId : memberId,
      repeat: repeat ?? this.repeat,
      notes: notes is String? ? notes : this.notes,
      doneAt: doneAt is _isc.UndefinedSentinel ? this.doneAt : doneAt,
      googleEventId: googleEventId is String? ? googleEventId : this.googleEventId,
      updatedAt: updatedAt is _isc.UndefinedSentinel ? this.updatedAt : updatedAt,
      googleSyncedAt: googleSyncedAt is _isc.UndefinedSentinel ? this.googleSyncedAt : googleSyncedAt,
      deletedInGoogleAt: deletedInGoogleAt is _isc.UndefinedSentinel ? this.deletedInGoogleAt : deletedInGoogleAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class DeadlineUpdateTable extends _isd.UpdateTable<DeadlineTable> {
  DeadlineUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(table.spaceId, value);

  _isd.ColumnValue<String, String> title(String value) => _isd.ColumnValue(table.title, value);

  _isd.ColumnValue<_izrwwps4.DeadlineType, _izrwwps4.DeadlineType> type(_izrwwps4.DeadlineType value) =>
      _isd.ColumnValue(table.type, value);

  _isd.ColumnValue<DateTime, DateTime> dueOn(DateTime value) => _isd.ColumnValue(table.dueOn, value);

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> memberId(_isc.UuidValue? value) =>
      _isd.ColumnValue(table.memberId, value);

  _isd.ColumnValue<_ifsfxres.DeadlineRepeat, _ifsfxres.DeadlineRepeat> repeat(_ifsfxres.DeadlineRepeat value) =>
      _isd.ColumnValue(table.repeat, value);

  _isd.ColumnValue<String, String> notes(String? value) => _isd.ColumnValue(table.notes, value);

  _isd.ColumnValue<DateTime, DateTime> doneAt(DateTime? value) => _isd.ColumnValue(table.doneAt, value);

  _isd.ColumnValue<String, String> googleEventId(String? value) => _isd.ColumnValue(table.googleEventId, value);

  _isd.ColumnValue<DateTime, DateTime> updatedAt(DateTime? value) => _isd.ColumnValue(table.updatedAt, value);

  _isd.ColumnValue<DateTime, DateTime> googleSyncedAt(DateTime? value) => _isd.ColumnValue(table.googleSyncedAt, value);

  _isd.ColumnValue<DateTime, DateTime> deletedInGoogleAt(DateTime? value) =>
      _isd.ColumnValue(table.deletedInGoogleAt, value);

  _isd.ColumnValue<DateTime, DateTime> createdAt(DateTime value) => _isd.ColumnValue(table.createdAt, value);
}

class DeadlineTable extends _isd.Table<_isc.UuidValue?> {
  DeadlineTable({super.tableRelation}) : super(tableName: 'deadline') {
    updateTable = DeadlineUpdateTable(this);
    spaceId = _isd.ColumnInt('spaceId', this);
    title = _isd.ColumnString('title', this);
    type = _isd.ColumnEnum('type', this, _isd.EnumSerialization.byName);
    dueOn = _isd.ColumnDateTime('dueOn', this);
    memberId = _isd.ColumnUuid('memberId', this);
    repeat = _isd.ColumnEnum('repeat', this, _isd.EnumSerialization.byName);
    notes = _isd.ColumnString('notes', this);
    doneAt = _isd.ColumnDateTime('doneAt', this);
    googleEventId = _isd.ColumnString('googleEventId', this);
    updatedAt = _isd.ColumnDateTime('updatedAt', this);
    googleSyncedAt = _isd.ColumnDateTime('googleSyncedAt', this);
    deletedInGoogleAt = _isd.ColumnDateTime('deletedInGoogleAt', this);
    createdAt = _isd.ColumnDateTime('createdAt', this);
  }

  late final DeadlineUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString title;

  late final _isd.ColumnEnum<_izrwwps4.DeadlineType> type;

  late final _isd.ColumnDateTime dueOn;

  late final _isd.ColumnUuid memberId;

  late final _isd.ColumnEnum<_ifsfxres.DeadlineRepeat> repeat;

  late final _isd.ColumnString notes;

  late final _isd.ColumnDateTime doneAt;

  /// The all-day event in the "Dom" Google calendar.
  late final _isd.ColumnString googleEventId;

  /// Last local edit; newer than googleSyncedAt means the change still has to go to Google.
  late final _isd.ColumnDateTime updatedAt;

  late final _isd.ColumnDateTime googleSyncedAt;

  /// The event was deleted in Google: the deadline waits for confirmation instead of disappearing.
  late final _isd.ColumnDateTime deletedInGoogleAt;

  late final _isd.ColumnDateTime createdAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    title,
    type,
    dueOn,
    memberId,
    repeat,
    notes,
    doneAt,
    googleEventId,
    updatedAt,
    googleSyncedAt,
    deletedInGoogleAt,
    createdAt,
  ];
}

class DeadlineInclude extends _isd.IncludeObject {
  DeadlineInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Deadline.t;
}

class DeadlineIncludeList extends _isd.IncludeList {
  DeadlineIncludeList._({
    _isd.WhereExpressionBuilder<DeadlineTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Deadline.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Deadline.t;
}

class DeadlineRepository {
  const DeadlineRepository._();

  /// Returns a list of [Deadline]s matching the given query parameters.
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
  Future<List<Deadline>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<DeadlineTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<DeadlineTable>? orderBy,
    _isd.OrderByListBuilder<DeadlineTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Deadline>(
      where: where?.call(Deadline.t),
      orderBy: orderBy?.call(Deadline.t),
      orderByList: orderByList?.call(Deadline.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Deadline]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Deadline.t`.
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
  _ida.Stream<List<Deadline>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<DeadlineTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<DeadlineTable>? orderBy,
    _isd.OrderByListBuilder<DeadlineTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Deadline>(
      where: where?.call(Deadline.t),
      orderBy: orderBy?.call(Deadline.t),
      orderByList: orderByList?.call(Deadline.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Deadline] matching the given query parameters.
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
  Future<Deadline?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<DeadlineTable>? where,
    int? offset,
    _isd.OrderByBuilder<DeadlineTable>? orderBy,
    _isd.OrderByListBuilder<DeadlineTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Deadline>(
      where: where?.call(Deadline.t),
      orderBy: orderBy?.call(Deadline.t),
      orderByList: orderByList?.call(Deadline.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Deadline] by its [id] or null if no such row exists.
  Future<Deadline?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Deadline>(id, transaction: transaction, lockMode: lockMode, lockBehavior: lockBehavior);
  }

  /// Inserts all [Deadline]s in the list and returns the inserted rows.
  ///
  /// The returned [Deadline]s will have their `id` fields set.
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
  Future<List<Deadline>> insert(
    _isd.DatabaseSession session,
    List<Deadline> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Deadline>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Deadline] and returns the inserted row.
  ///
  /// The returned [Deadline] will have its `id` field set.
  Future<Deadline> insertRow(_isd.DatabaseSession session, Deadline row, {_isd.Transaction? transaction}) async {
    return session.db.insertRow<Deadline>(row, transaction: transaction);
  }

  /// Upserts all [Deadline]s in the list and returns the resulting rows.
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
  /// The returned [Deadline]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Deadline>> upsert(
    _isd.DatabaseSession session,
    List<Deadline> rows, {
    required _isd.ColumnSelections<DeadlineTable> conflictColumns,
    _isd.ColumnSelections<DeadlineTable>? updateColumns,
    _isd.WhereExpressionBuilder<DeadlineTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Deadline>(
      rows,
      conflictColumns: conflictColumns(Deadline.t),
      updateColumns: updateColumns?.call(Deadline.t),
      updateWhere: updateWhere?.call(Deadline.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Deadline] and returns the resulting row.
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
  /// The returned [Deadline] will have its `id` field set.
  Future<Deadline?> upsertRow(
    _isd.DatabaseSession session,
    Deadline row, {
    required _isd.ColumnSelections<DeadlineTable> conflictColumns,
    _isd.ColumnSelections<DeadlineTable>? updateColumns,
    _isd.WhereExpressionBuilder<DeadlineTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Deadline>(
      row,
      conflictColumns: conflictColumns(Deadline.t),
      updateColumns: updateColumns?.call(Deadline.t),
      updateWhere: updateWhere?.call(Deadline.t),
      transaction: transaction,
    );
  }

  /// Updates all [Deadline]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Deadline>> update(
    _isd.DatabaseSession session,
    List<Deadline> rows, {
    _isd.ColumnSelections<DeadlineTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Deadline>(
      rows,
      columns: columns?.call(Deadline.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Deadline]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Deadline> updateRow(
    _isd.DatabaseSession session,
    Deadline row, {
    _isd.ColumnSelections<DeadlineTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<Deadline>(row, columns: columns?.call(Deadline.t), transaction: transaction);
  }

  /// Updates a single [Deadline] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Deadline?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<DeadlineUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<Deadline>(
      id,
      columnValues: columnValues(Deadline.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Deadline]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Deadline>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<DeadlineUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<DeadlineTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<DeadlineTable>? orderBy,
    _isd.OrderByListBuilder<DeadlineTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Deadline>(
      columnValues: columnValues(Deadline.t.updateTable),
      where: where(Deadline.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Deadline.t),
      orderByList: orderByList?.call(Deadline.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Deadline]s in the list and returns the deleted rows.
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
  Future<List<Deadline>> delete(
    _isd.DatabaseSession session,
    List<Deadline> rows, {
    _isd.OrderByBuilder<DeadlineTable>? orderBy,
    _isd.OrderByListBuilder<DeadlineTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Deadline>(
      rows,
      orderBy: orderBy?.call(Deadline.t),
      orderByList: orderByList?.call(Deadline.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Deadline].
  Future<Deadline> deleteRow(_isd.DatabaseSession session, Deadline row, {_isd.Transaction? transaction}) async {
    return session.db.deleteRow<Deadline>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Deadline>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<DeadlineTable> where,
    _isd.OrderByBuilder<DeadlineTable>? orderBy,
    _isd.OrderByListBuilder<DeadlineTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Deadline>(
      where: where(Deadline.t),
      orderBy: orderBy?.call(Deadline.t),
      orderByList: orderByList?.call(Deadline.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<DeadlineTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<Deadline>(where: where?.call(Deadline.t), limit: limit, transaction: transaction);
  }

  /// Acquires row-level locks on [Deadline] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<DeadlineTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Deadline>(
      where: where(Deadline.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
