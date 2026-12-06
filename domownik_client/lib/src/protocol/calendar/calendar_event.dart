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

/// An event in the household calendar ("Dom"); memberId null means both of you.
abstract class CalendarEvent implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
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
    this.googleCalendarId,
    this.recurrence,
    this.recurringEventId,
    this.originalStartsAt,
    bool? cancelled,
    bool? busyOnly,
    this.updatedAt,
    this.googleSyncedAt,
    this.deletedAt,
    this.conflictNote,
    required this.createdAt,
  }) : cancelled = cancelled ?? false,
       busyOnly = busyOnly ?? false;

  factory CalendarEvent({
    _isc.UuidValue? id,
    int? spaceId,
    required String title,
    required DateTime startsAt,
    DateTime? endsAt,
    required bool allDay,
    String? place,
    String? notes,
    _isc.UuidValue? memberId,
    String? googleEventId,
    String? googleCalendarId,
    String? recurrence,
    String? recurringEventId,
    DateTime? originalStartsAt,
    bool? cancelled,
    bool? busyOnly,
    DateTime? updatedAt,
    DateTime? googleSyncedAt,
    DateTime? deletedAt,
    String? conflictNote,
    required DateTime createdAt,
  }) = _CalendarEventImpl;

  factory CalendarEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return CalendarEvent(
      id: jsonSerialization['id'] == null ? null : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      title: jsonSerialization['title'] as String,
      startsAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['startsAt']),
      endsAt: jsonSerialization['endsAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['endsAt']),
      allDay: _isc.BoolJsonExtension.fromJson(jsonSerialization['allDay']),
      place: jsonSerialization['place'] as String?,
      notes: jsonSerialization['notes'] as String?,
      memberId: jsonSerialization['memberId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['memberId']),
      googleEventId: jsonSerialization['googleEventId'] as String?,
      googleCalendarId: jsonSerialization['googleCalendarId'] as String?,
      recurrence: jsonSerialization['recurrence'] as String?,
      recurringEventId: jsonSerialization['recurringEventId'] as String?,
      originalStartsAt: jsonSerialization['originalStartsAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['originalStartsAt']),
      cancelled: jsonSerialization['cancelled'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['cancelled']),
      busyOnly: jsonSerialization['busyOnly'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['busyOnly']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
      googleSyncedAt: jsonSerialization['googleSyncedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['googleSyncedAt']),
      deletedAt: jsonSerialization['deletedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['deletedAt']),
      conflictNote: jsonSerialization['conflictNote'] as String?,
      createdAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = CalendarEventTable();

  static const db = CalendarEventRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String title;

  DateTime startsAt;

  DateTime? endsAt;

  bool allDay;

  String? place;

  String? notes;

  _isc.UuidValue? memberId;

  /// Set once the event is mirrored to Google Calendar.
  String? googleEventId;

  /// The Google calendar the event lives in: the household "Dom" calendar or a member's primary one.
  String? googleCalendarId;

  /// RFC 5545 recurrence lines of a series ("RRULE:FREQ=WEEKLY;BYDAY=MO"), one per line.
  String? recurrence;

  /// For a changed or cancelled occurrence: the Google id of its series.
  String? recurringEventId;

  /// For a changed or cancelled occurrence: when it was planned in the series.
  DateTime? originalStartsAt;

  /// A cancelled occurrence of a series; hides that one day.
  bool cancelled;

  /// The other person's private event: shown as "zajęty" without details.
  bool busyOnly;

  /// Last local edit; newer than googleSyncedAt means the change still has to go to Google.
  DateTime? updatedAt;

  DateTime? googleSyncedAt;

  /// Deleted in the app, waiting to be removed from Google (then the row goes away).
  DateTime? deletedAt;

  /// What Google overwrote when both of you changed the event at once, shown once in the app.
  String? conflictNote;

  DateTime createdAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [CalendarEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CalendarEvent copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? title,
    DateTime? startsAt,
    DateTime? endsAt = const _isc.$UndefinedDateTime(),
    bool? allDay,
    String? place,
    String? notes,
    _isc.UuidValue? memberId = const _isc.$UndefinedUuidValue(),
    String? googleEventId,
    String? googleCalendarId,
    String? recurrence,
    String? recurringEventId,
    DateTime? originalStartsAt = const _isc.$UndefinedDateTime(),
    bool? cancelled,
    bool? busyOnly,
    DateTime? updatedAt = const _isc.$UndefinedDateTime(),
    DateTime? googleSyncedAt = const _isc.$UndefinedDateTime(),
    DateTime? deletedAt = const _isc.$UndefinedDateTime(),
    String? conflictNote,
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
      if (googleCalendarId != null) 'googleCalendarId': googleCalendarId,
      if (recurrence != null) 'recurrence': recurrence,
      if (recurringEventId != null) 'recurringEventId': recurringEventId,
      if (originalStartsAt != null) 'originalStartsAt': originalStartsAt?.toJson(),
      'cancelled': cancelled,
      'busyOnly': busyOnly,
      if (updatedAt != null) 'updatedAt': updatedAt?.toJson(),
      if (googleSyncedAt != null) 'googleSyncedAt': googleSyncedAt?.toJson(),
      if (deletedAt != null) 'deletedAt': deletedAt?.toJson(),
      if (conflictNote != null) 'conflictNote': conflictNote,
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
      if (googleCalendarId != null) 'googleCalendarId': googleCalendarId,
      if (recurrence != null) 'recurrence': recurrence,
      if (recurringEventId != null) 'recurringEventId': recurringEventId,
      if (originalStartsAt != null) 'originalStartsAt': originalStartsAt?.toJson(),
      'cancelled': cancelled,
      'busyOnly': busyOnly,
      if (updatedAt != null) 'updatedAt': updatedAt?.toJson(),
      if (googleSyncedAt != null) 'googleSyncedAt': googleSyncedAt?.toJson(),
      if (deletedAt != null) 'deletedAt': deletedAt?.toJson(),
      if (conflictNote != null) 'conflictNote': conflictNote,
      'createdAt': createdAt.toJson(),
    };
  }

  static CalendarEventInclude include() {
    return CalendarEventInclude._();
  }

  static CalendarEventIncludeList includeList({
    _isd.WhereExpressionBuilder<CalendarEventTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<CalendarEventTable>? orderBy,
    _isd.OrderByListBuilder<CalendarEventTable>? orderByList,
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
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CalendarEventImpl extends CalendarEvent {
  _CalendarEventImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String title,
    required DateTime startsAt,
    DateTime? endsAt,
    required bool allDay,
    String? place,
    String? notes,
    _isc.UuidValue? memberId,
    String? googleEventId,
    String? googleCalendarId,
    String? recurrence,
    String? recurringEventId,
    DateTime? originalStartsAt,
    bool? cancelled,
    bool? busyOnly,
    DateTime? updatedAt,
    DateTime? googleSyncedAt,
    DateTime? deletedAt,
    String? conflictNote,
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
         googleCalendarId: googleCalendarId,
         recurrence: recurrence,
         recurringEventId: recurringEventId,
         originalStartsAt: originalStartsAt,
         cancelled: cancelled,
         busyOnly: busyOnly,
         updatedAt: updatedAt,
         googleSyncedAt: googleSyncedAt,
         deletedAt: deletedAt,
         conflictNote: conflictNote,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [CalendarEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CalendarEvent copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? title,
    DateTime? startsAt,
    DateTime? endsAt = const _isc.$UndefinedDateTime(),
    bool? allDay,
    Object? place = _Undefined,
    Object? notes = _Undefined,
    _isc.UuidValue? memberId = const _isc.$UndefinedUuidValue(),
    Object? googleEventId = _Undefined,
    Object? googleCalendarId = _Undefined,
    Object? recurrence = _Undefined,
    Object? recurringEventId = _Undefined,
    DateTime? originalStartsAt = const _isc.$UndefinedDateTime(),
    bool? cancelled,
    bool? busyOnly,
    DateTime? updatedAt = const _isc.$UndefinedDateTime(),
    DateTime? googleSyncedAt = const _isc.$UndefinedDateTime(),
    DateTime? deletedAt = const _isc.$UndefinedDateTime(),
    Object? conflictNote = _Undefined,
    DateTime? createdAt,
  }) {
    return CalendarEvent(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      title: title ?? this.title,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt is _isc.UndefinedSentinel ? this.endsAt : endsAt,
      allDay: allDay ?? this.allDay,
      place: place is String? ? place : this.place,
      notes: notes is String? ? notes : this.notes,
      memberId: memberId is _isc.UndefinedSentinel ? this.memberId : memberId,
      googleEventId: googleEventId is String? ? googleEventId : this.googleEventId,
      googleCalendarId: googleCalendarId is String? ? googleCalendarId : this.googleCalendarId,
      recurrence: recurrence is String? ? recurrence : this.recurrence,
      recurringEventId: recurringEventId is String? ? recurringEventId : this.recurringEventId,
      originalStartsAt: originalStartsAt is _isc.UndefinedSentinel ? this.originalStartsAt : originalStartsAt,
      cancelled: cancelled ?? this.cancelled,
      busyOnly: busyOnly ?? this.busyOnly,
      updatedAt: updatedAt is _isc.UndefinedSentinel ? this.updatedAt : updatedAt,
      googleSyncedAt: googleSyncedAt is _isc.UndefinedSentinel ? this.googleSyncedAt : googleSyncedAt,
      deletedAt: deletedAt is _isc.UndefinedSentinel ? this.deletedAt : deletedAt,
      conflictNote: conflictNote is String? ? conflictNote : this.conflictNote,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class CalendarEventUpdateTable extends _isd.UpdateTable<CalendarEventTable> {
  CalendarEventUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(table.spaceId, value);

  _isd.ColumnValue<String, String> title(String value) => _isd.ColumnValue(table.title, value);

  _isd.ColumnValue<DateTime, DateTime> startsAt(DateTime value) => _isd.ColumnValue(table.startsAt, value);

  _isd.ColumnValue<DateTime, DateTime> endsAt(DateTime? value) => _isd.ColumnValue(table.endsAt, value);

  _isd.ColumnValue<bool, bool> allDay(bool value) => _isd.ColumnValue(table.allDay, value);

  _isd.ColumnValue<String, String> place(String? value) => _isd.ColumnValue(table.place, value);

  _isd.ColumnValue<String, String> notes(String? value) => _isd.ColumnValue(table.notes, value);

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> memberId(_isc.UuidValue? value) =>
      _isd.ColumnValue(table.memberId, value);

  _isd.ColumnValue<String, String> googleEventId(String? value) => _isd.ColumnValue(table.googleEventId, value);

  _isd.ColumnValue<String, String> googleCalendarId(String? value) => _isd.ColumnValue(table.googleCalendarId, value);

  _isd.ColumnValue<String, String> recurrence(String? value) => _isd.ColumnValue(table.recurrence, value);

  _isd.ColumnValue<String, String> recurringEventId(String? value) => _isd.ColumnValue(table.recurringEventId, value);

  _isd.ColumnValue<DateTime, DateTime> originalStartsAt(DateTime? value) =>
      _isd.ColumnValue(table.originalStartsAt, value);

  _isd.ColumnValue<bool, bool> cancelled(bool value) => _isd.ColumnValue(table.cancelled, value);

  _isd.ColumnValue<bool, bool> busyOnly(bool value) => _isd.ColumnValue(table.busyOnly, value);

  _isd.ColumnValue<DateTime, DateTime> updatedAt(DateTime? value) => _isd.ColumnValue(table.updatedAt, value);

  _isd.ColumnValue<DateTime, DateTime> googleSyncedAt(DateTime? value) => _isd.ColumnValue(table.googleSyncedAt, value);

  _isd.ColumnValue<DateTime, DateTime> deletedAt(DateTime? value) => _isd.ColumnValue(table.deletedAt, value);

  _isd.ColumnValue<String, String> conflictNote(String? value) => _isd.ColumnValue(table.conflictNote, value);

  _isd.ColumnValue<DateTime, DateTime> createdAt(DateTime value) => _isd.ColumnValue(table.createdAt, value);
}

class CalendarEventTable extends _isd.Table<_isc.UuidValue?> {
  CalendarEventTable({super.tableRelation}) : super(tableName: 'calendar_event') {
    updateTable = CalendarEventUpdateTable(this);
    spaceId = _isd.ColumnInt('spaceId', this);
    title = _isd.ColumnString('title', this);
    startsAt = _isd.ColumnDateTime('startsAt', this);
    endsAt = _isd.ColumnDateTime('endsAt', this);
    allDay = _isd.ColumnBool('allDay', this);
    place = _isd.ColumnString('place', this);
    notes = _isd.ColumnString('notes', this);
    memberId = _isd.ColumnUuid('memberId', this);
    googleEventId = _isd.ColumnString('googleEventId', this);
    googleCalendarId = _isd.ColumnString('googleCalendarId', this);
    recurrence = _isd.ColumnString('recurrence', this);
    recurringEventId = _isd.ColumnString('recurringEventId', this);
    originalStartsAt = _isd.ColumnDateTime('originalStartsAt', this);
    cancelled = _isd.ColumnBool('cancelled', this, hasDefault: true);
    busyOnly = _isd.ColumnBool('busyOnly', this, hasDefault: true);
    updatedAt = _isd.ColumnDateTime('updatedAt', this);
    googleSyncedAt = _isd.ColumnDateTime('googleSyncedAt', this);
    deletedAt = _isd.ColumnDateTime('deletedAt', this);
    conflictNote = _isd.ColumnString('conflictNote', this);
    createdAt = _isd.ColumnDateTime('createdAt', this);
  }

  late final CalendarEventUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString title;

  late final _isd.ColumnDateTime startsAt;

  late final _isd.ColumnDateTime endsAt;

  late final _isd.ColumnBool allDay;

  late final _isd.ColumnString place;

  late final _isd.ColumnString notes;

  late final _isd.ColumnUuid memberId;

  /// Set once the event is mirrored to Google Calendar.
  late final _isd.ColumnString googleEventId;

  /// The Google calendar the event lives in: the household "Dom" calendar or a member's primary one.
  late final _isd.ColumnString googleCalendarId;

  /// RFC 5545 recurrence lines of a series ("RRULE:FREQ=WEEKLY;BYDAY=MO"), one per line.
  late final _isd.ColumnString recurrence;

  /// For a changed or cancelled occurrence: the Google id of its series.
  late final _isd.ColumnString recurringEventId;

  /// For a changed or cancelled occurrence: when it was planned in the series.
  late final _isd.ColumnDateTime originalStartsAt;

  /// A cancelled occurrence of a series; hides that one day.
  late final _isd.ColumnBool cancelled;

  /// The other person's private event: shown as "zajęty" without details.
  late final _isd.ColumnBool busyOnly;

  /// Last local edit; newer than googleSyncedAt means the change still has to go to Google.
  late final _isd.ColumnDateTime updatedAt;

  late final _isd.ColumnDateTime googleSyncedAt;

  /// Deleted in the app, waiting to be removed from Google (then the row goes away).
  late final _isd.ColumnDateTime deletedAt;

  /// What Google overwrote when both of you changed the event at once, shown once in the app.
  late final _isd.ColumnString conflictNote;

  late final _isd.ColumnDateTime createdAt;

  @override
  List<_isd.Column> get columns => [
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
    googleCalendarId,
    recurrence,
    recurringEventId,
    originalStartsAt,
    cancelled,
    busyOnly,
    updatedAt,
    googleSyncedAt,
    deletedAt,
    conflictNote,
    createdAt,
  ];
}

class CalendarEventInclude extends _isd.IncludeObject {
  CalendarEventInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => CalendarEvent.t;
}

class CalendarEventIncludeList extends _isd.IncludeList {
  CalendarEventIncludeList._({
    _isd.WhereExpressionBuilder<CalendarEventTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CalendarEvent.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => CalendarEvent.t;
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
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<CalendarEventTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<CalendarEventTable>? orderBy,
    _isd.OrderByListBuilder<CalendarEventTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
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
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<CalendarEventTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<CalendarEventTable>? orderBy,
    _isd.OrderByListBuilder<CalendarEventTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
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
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<CalendarEventTable>? where,
    int? offset,
    _isd.OrderByBuilder<CalendarEventTable>? orderBy,
    _isd.OrderByListBuilder<CalendarEventTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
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
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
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
    _isd.DatabaseSession session,
    List<CalendarEvent> rows, {
    _isd.Transaction? transaction,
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
    _isd.DatabaseSession session,
    CalendarEvent row, {
    _isd.Transaction? transaction,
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
    _isd.DatabaseSession session,
    List<CalendarEvent> rows, {
    required _isd.ColumnSelections<CalendarEventTable> conflictColumns,
    _isd.ColumnSelections<CalendarEventTable>? updateColumns,
    _isd.WhereExpressionBuilder<CalendarEventTable>? updateWhere,
    _isd.Transaction? transaction,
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
    _isd.DatabaseSession session,
    CalendarEvent row, {
    required _isd.ColumnSelections<CalendarEventTable> conflictColumns,
    _isd.ColumnSelections<CalendarEventTable>? updateColumns,
    _isd.WhereExpressionBuilder<CalendarEventTable>? updateWhere,
    _isd.Transaction? transaction,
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
    _isd.DatabaseSession session,
    List<CalendarEvent> rows, {
    _isd.ColumnSelections<CalendarEventTable>? columns,
    _isd.Transaction? transaction,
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
    _isd.DatabaseSession session,
    CalendarEvent row, {
    _isd.ColumnSelections<CalendarEventTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<CalendarEvent>(row, columns: columns?.call(CalendarEvent.t), transaction: transaction);
  }

  /// Updates a single [CalendarEvent] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CalendarEvent?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<CalendarEventUpdateTable> columnValues,
    _isd.Transaction? transaction,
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
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<CalendarEventUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<CalendarEventTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<CalendarEventTable>? orderBy,
    _isd.OrderByListBuilder<CalendarEventTable>? orderByList,
    _isd.Transaction? transaction,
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
    _isd.DatabaseSession session,
    List<CalendarEvent> rows, {
    _isd.OrderByBuilder<CalendarEventTable>? orderBy,
    _isd.OrderByListBuilder<CalendarEventTable>? orderByList,
    _isd.Transaction? transaction,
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
    _isd.DatabaseSession session,
    CalendarEvent row, {
    _isd.Transaction? transaction,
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
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<CalendarEventTable> where,
    _isd.OrderByBuilder<CalendarEventTable>? orderBy,
    _isd.OrderByListBuilder<CalendarEventTable>? orderByList,
    _isd.Transaction? transaction,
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
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<CalendarEventTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<CalendarEvent>(where: where?.call(CalendarEvent.t), limit: limit, transaction: transaction);
  }

  /// Acquires row-level locks on [CalendarEvent] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<CalendarEventTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CalendarEvent>(
      where: where(CalendarEvent.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
