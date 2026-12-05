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

/// An event in the household calendar ("Dom"); memberId null means both of you.
abstract class CalendarEvent implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  CalendarEvent._({
    this.id,
    this.spaceId,
    required this.title,
    required this.startsAt,
    this.endsAt,
    required this.allDay,
    this.place,
    this.notes,
    this.memberId,
    this.googleEventId,
    required this.createdAt,
  });

  factory CalendarEvent({
    _is.UuidValue? id,
    int? spaceId,
    required String title,
    required DateTime startsAt,
    DateTime? endsAt,
    required bool allDay,
    String? place,
    String? notes,
    _is.UuidValue? memberId,
    String? googleEventId,
    required DateTime createdAt,
  }) = _CalendarEventImpl;

  factory CalendarEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return CalendarEvent(
      id: jsonSerialization['id'] == null ? null : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      title: jsonSerialization['title'] as String,
      startsAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['startsAt']),
      endsAt: jsonSerialization['endsAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['endsAt']),
      allDay: _is.BoolJsonExtension.fromJson(jsonSerialization['allDay']),
      place: jsonSerialization['place'] as String?,
      notes: jsonSerialization['notes'] as String?,
      memberId: jsonSerialization['memberId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['memberId']),
      googleEventId: jsonSerialization['googleEventId'] as String?,
      createdAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = CalendarEventTable();

  static const db = CalendarEventRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String title;

  DateTime startsAt;

  DateTime? endsAt;

  bool allDay;

  String? place;

  String? notes;

  _is.UuidValue? memberId;

  /// Set once the event is mirrored to Google Calendar.
  String? googleEventId;

  DateTime createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [CalendarEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  CalendarEvent copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    String? title,
    DateTime? startsAt,
    DateTime? endsAt = const _is.$UndefinedDateTime(),
    bool? allDay,
    String? place,
    String? notes,
    _is.UuidValue? memberId = const _is.$UndefinedUuidValue(),
    String? googleEventId,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CalendarEvent',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'title': title,
      'startsAt': startsAt.toJson(),
      if (endsAt != null) 'endsAt': endsAt?.toJson(),
      'allDay': allDay,
      if (place != null) 'place': place,
      if (notes != null) 'notes': notes,
      if (memberId != null) 'memberId': memberId?.toJson(),
      if (googleEventId != null) 'googleEventId': googleEventId,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CalendarEvent',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'title': title,
      'startsAt': startsAt.toJson(),
      if (endsAt != null) 'endsAt': endsAt?.toJson(),
      'allDay': allDay,
      if (place != null) 'place': place,
      if (notes != null) 'notes': notes,
      if (memberId != null) 'memberId': memberId?.toJson(),
      if (googleEventId != null) 'googleEventId': googleEventId,
      'createdAt': createdAt.toJson(),
    };
  }

  static CalendarEventInclude include() {
    return CalendarEventInclude._();
  }

  static CalendarEventIncludeList includeList({
    _is.WhereExpressionBuilder<CalendarEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CalendarEventTable>? orderBy,
    _is.OrderByListBuilder<CalendarEventTable>? orderByList,
    CalendarEventInclude? include,
  }) {
    return CalendarEventIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CalendarEvent.t),
      orderByList: orderByList?.call(CalendarEvent.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CalendarEventImpl extends CalendarEvent {
  _CalendarEventImpl({
    _is.UuidValue? id,
    int? spaceId,
    required String title,
    required DateTime startsAt,
    DateTime? endsAt,
    required bool allDay,
    String? place,
    String? notes,
    _is.UuidValue? memberId,
    String? googleEventId,
    required DateTime createdAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         title: title,
         startsAt: startsAt,
         endsAt: endsAt,
         allDay: allDay,
         place: place,
         notes: notes,
         memberId: memberId,
         googleEventId: googleEventId,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [CalendarEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  CalendarEvent copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? title,
    DateTime? startsAt,
    DateTime? endsAt = const _is.$UndefinedDateTime(),
    bool? allDay,
    Object? place = _Undefined,
    Object? notes = _Undefined,
    _is.UuidValue? memberId = const _is.$UndefinedUuidValue(),
    Object? googleEventId = _Undefined,
    DateTime? createdAt,
  }) {
    return CalendarEvent(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      title: title ?? this.title,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt is _is.UndefinedSentinel ? this.endsAt : endsAt,
      allDay: allDay ?? this.allDay,
      place: place is String? ? place : this.place,
      notes: notes is String? ? notes : this.notes,
      memberId: memberId is _is.UndefinedSentinel ? this.memberId : memberId,
      googleEventId: googleEventId is String? ? googleEventId : this.googleEventId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class CalendarEventUpdateTable extends _is.UpdateTable<CalendarEventTable> {
  CalendarEventUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(table.spaceId, value);

  _is.ColumnValue<String, String> title(String value) => _is.ColumnValue(table.title, value);

  _is.ColumnValue<DateTime, DateTime> startsAt(DateTime value) => _is.ColumnValue(table.startsAt, value);

  _is.ColumnValue<DateTime, DateTime> endsAt(DateTime? value) => _is.ColumnValue(table.endsAt, value);

  _is.ColumnValue<bool, bool> allDay(bool value) => _is.ColumnValue(table.allDay, value);

  _is.ColumnValue<String, String> place(String? value) => _is.ColumnValue(table.place, value);

  _is.ColumnValue<String, String> notes(String? value) => _is.ColumnValue(table.notes, value);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> memberId(_is.UuidValue? value) =>
      _is.ColumnValue(table.memberId, value);

  _is.ColumnValue<String, String> googleEventId(String? value) => _is.ColumnValue(table.googleEventId, value);

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) => _is.ColumnValue(table.createdAt, value);
}

class CalendarEventTable extends _is.Table<_is.UuidValue?> {
  CalendarEventTable({super.tableRelation}) : super(tableName: 'calendar_event') {
    updateTable = CalendarEventUpdateTable(this);
    spaceId = _is.ColumnInt('spaceId', this);
    title = _is.ColumnString('title', this);
    startsAt = _is.ColumnDateTime('startsAt', this);
    endsAt = _is.ColumnDateTime('endsAt', this);
    allDay = _is.ColumnBool('allDay', this);
    place = _is.ColumnString('place', this);
    notes = _is.ColumnString('notes', this);
    memberId = _is.ColumnUuid('memberId', this);
    googleEventId = _is.ColumnString('googleEventId', this);
    createdAt = _is.ColumnDateTime('createdAt', this);
  }

  late final CalendarEventUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  late final _is.ColumnString title;

  late final _is.ColumnDateTime startsAt;

  late final _is.ColumnDateTime endsAt;

  late final _is.ColumnBool allDay;

  late final _is.ColumnString place;

  late final _is.ColumnString notes;

  late final _is.ColumnUuid memberId;

  /// Set once the event is mirrored to Google Calendar.
  late final _is.ColumnString googleEventId;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    spaceId,
    title,
    startsAt,
    endsAt,
    allDay,
    place,
    notes,
    memberId,
    googleEventId,
    createdAt,
  ];
}

class CalendarEventInclude extends _is.IncludeObject {
  CalendarEventInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => CalendarEvent.t;
}

class CalendarEventIncludeList extends _is.IncludeList {
  CalendarEventIncludeList._({
    _is.WhereExpressionBuilder<CalendarEventTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CalendarEvent.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => CalendarEvent.t;
}

class CalendarEventRepository {
  const CalendarEventRepository._();

  /// Returns a list of [CalendarEvent]s matching the given query parameters.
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
  Future<List<CalendarEvent>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CalendarEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CalendarEventTable>? orderBy,
    _is.OrderByListBuilder<CalendarEventTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CalendarEvent>(
      where: where?.call(CalendarEvent.t),
      orderBy: orderBy?.call(CalendarEvent.t),
      orderByList: orderByList?.call(CalendarEvent.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [CalendarEvent]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `CalendarEvent.t`.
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
  _ida.Stream<List<CalendarEvent>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CalendarEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CalendarEventTable>? orderBy,
    _is.OrderByListBuilder<CalendarEventTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<CalendarEvent>(
      where: where?.call(CalendarEvent.t),
      orderBy: orderBy?.call(CalendarEvent.t),
      orderByList: orderByList?.call(CalendarEvent.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [CalendarEvent] matching the given query parameters.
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
  Future<CalendarEvent?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CalendarEventTable>? where,
    int? offset,
    _is.OrderByBuilder<CalendarEventTable>? orderBy,
    _is.OrderByListBuilder<CalendarEventTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CalendarEvent>(
      where: where?.call(CalendarEvent.t),
      orderBy: orderBy?.call(CalendarEvent.t),
      orderByList: orderByList?.call(CalendarEvent.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CalendarEvent] by its [id] or null if no such row exists.
  Future<CalendarEvent?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CalendarEvent>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CalendarEvent]s in the list and returns the inserted rows.
  ///
  /// The returned [CalendarEvent]s will have their `id` fields set.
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
  Future<List<CalendarEvent>> insert(
    _is.DatabaseSession session,
    List<CalendarEvent> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<CalendarEvent>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [CalendarEvent] and returns the inserted row.
  ///
  /// The returned [CalendarEvent] will have its `id` field set.
  Future<CalendarEvent> insertRow(
    _is.DatabaseSession session,
    CalendarEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<CalendarEvent>(row, transaction: transaction);
  }

  /// Upserts all [CalendarEvent]s in the list and returns the resulting rows.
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
  /// The returned [CalendarEvent]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CalendarEvent>> upsert(
    _is.DatabaseSession session,
    List<CalendarEvent> rows, {
    required _is.ColumnSelections<CalendarEventTable> conflictColumns,
    _is.ColumnSelections<CalendarEventTable>? updateColumns,
    _is.WhereExpressionBuilder<CalendarEventTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<CalendarEvent>(
      rows,
      conflictColumns: conflictColumns(CalendarEvent.t),
      updateColumns: updateColumns?.call(CalendarEvent.t),
      updateWhere: updateWhere?.call(CalendarEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [CalendarEvent] and returns the resulting row.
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
  /// The returned [CalendarEvent] will have its `id` field set.
  Future<CalendarEvent?> upsertRow(
    _is.DatabaseSession session,
    CalendarEvent row, {
    required _is.ColumnSelections<CalendarEventTable> conflictColumns,
    _is.ColumnSelections<CalendarEventTable>? updateColumns,
    _is.WhereExpressionBuilder<CalendarEventTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<CalendarEvent>(
      row,
      conflictColumns: conflictColumns(CalendarEvent.t),
      updateColumns: updateColumns?.call(CalendarEvent.t),
      updateWhere: updateWhere?.call(CalendarEvent.t),
      transaction: transaction,
    );
  }

  /// Updates all [CalendarEvent]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CalendarEvent>> update(
    _is.DatabaseSession session,
    List<CalendarEvent> rows, {
    _is.ColumnSelections<CalendarEventTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<CalendarEvent>(
      rows,
      columns: columns?.call(CalendarEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [CalendarEvent]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CalendarEvent> updateRow(
    _is.DatabaseSession session,
    CalendarEvent row, {
    _is.ColumnSelections<CalendarEventTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<CalendarEvent>(row, columns: columns?.call(CalendarEvent.t), transaction: transaction);
  }

  /// Updates a single [CalendarEvent] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CalendarEvent?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<CalendarEventUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<CalendarEvent>(
      id,
      columnValues: columnValues(CalendarEvent.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CalendarEvent]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CalendarEvent>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<CalendarEventUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<CalendarEventTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CalendarEventTable>? orderBy,
    _is.OrderByListBuilder<CalendarEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<CalendarEvent>(
      columnValues: columnValues(CalendarEvent.t.updateTable),
      where: where(CalendarEvent.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CalendarEvent.t),
      orderByList: orderByList?.call(CalendarEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [CalendarEvent]s in the list and returns the deleted rows.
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
  Future<List<CalendarEvent>> delete(
    _is.DatabaseSession session,
    List<CalendarEvent> rows, {
    _is.OrderByBuilder<CalendarEventTable>? orderBy,
    _is.OrderByListBuilder<CalendarEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<CalendarEvent>(
      rows,
      orderBy: orderBy?.call(CalendarEvent.t),
      orderByList: orderByList?.call(CalendarEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [CalendarEvent].
  Future<CalendarEvent> deleteRow(
    _is.DatabaseSession session,
    CalendarEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CalendarEvent>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CalendarEvent>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CalendarEventTable> where,
    _is.OrderByBuilder<CalendarEventTable>? orderBy,
    _is.OrderByListBuilder<CalendarEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<CalendarEvent>(
      where: where(CalendarEvent.t),
      orderBy: orderBy?.call(CalendarEvent.t),
      orderByList: orderByList?.call(CalendarEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CalendarEventTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<CalendarEvent>(where: where?.call(CalendarEvent.t), limit: limit, transaction: transaction);
  }

  /// Acquires row-level locks on [CalendarEvent] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CalendarEventTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CalendarEvent>(
      where: where(CalendarEvent.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
