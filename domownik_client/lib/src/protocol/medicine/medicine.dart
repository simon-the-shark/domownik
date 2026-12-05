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

import '../medicine/medicine_kind.dart' as _is80df4p;

/// A medicine or a diabetes supply (insulin, sensors, strips…). Dosage is never suggested.
abstract class Medicine implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  Medicine._({
    this.id,
    this.spaceId,
    required this.name,
    required this.kind,
    this.substance,
    this.strength,
    this.expiresOn,
    this.quantity,
    this.location,
    this.memberId,
    this.notes,
    this.prescriptionExpiresOn,
    this.nextPurchaseOn,
    this.earliestPurchaseOn,
    this.stock,
    this.wearDays,
    this.inUseSince,
    required this.createdAt,
  });

  factory Medicine({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    required _is80df4p.MedicineKind kind,
    String? substance,
    String? strength,
    DateTime? expiresOn,
    String? quantity,
    String? location,
    _isc.UuidValue? memberId,
    String? notes,
    DateTime? prescriptionExpiresOn,
    DateTime? nextPurchaseOn,
    DateTime? earliestPurchaseOn,
    int? stock,
    int? wearDays,
    DateTime? inUseSince,
    required DateTime createdAt,
  }) = _MedicineImpl;

  factory Medicine.fromJson(Map<String, dynamic> jsonSerialization) {
    return Medicine(
      id: jsonSerialization['id'] == null ? null : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      kind: _is80df4p.MedicineKind.fromJson((jsonSerialization['kind'] as String)),
      substance: jsonSerialization['substance'] as String?,
      strength: jsonSerialization['strength'] as String?,
      expiresOn: jsonSerialization['expiresOn'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['expiresOn']),
      quantity: jsonSerialization['quantity'] as String?,
      location: jsonSerialization['location'] as String?,
      memberId: jsonSerialization['memberId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['memberId']),
      notes: jsonSerialization['notes'] as String?,
      prescriptionExpiresOn: jsonSerialization['prescriptionExpiresOn'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['prescriptionExpiresOn']),
      nextPurchaseOn: jsonSerialization['nextPurchaseOn'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['nextPurchaseOn']),
      earliestPurchaseOn: jsonSerialization['earliestPurchaseOn'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['earliestPurchaseOn']),
      stock: jsonSerialization['stock'] as int?,
      wearDays: jsonSerialization['wearDays'] as int?,
      inUseSince: jsonSerialization['inUseSince'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['inUseSince']),
      createdAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = MedicineTable();

  static const db = MedicineRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  _is80df4p.MedicineKind kind;

  String? substance;

  String? strength;

  DateTime? expiresOn;

  String? quantity;

  String? location;

  _isc.UuidValue? memberId;

  String? notes;

  /// Diabetes supplies: end of the prescription / order.
  DateTime? prescriptionExpiresOn;

  /// Diabetes supplies: when the current purchase runs out (last purchase + coverage).
  DateTime? nextPurchaseOn;

  /// Diabetes supplies: the order allows the next purchase only from this day.
  DateTime? earliestPurchaseOn;

  /// Diabetes supplies: units in stock (sensors, pens, boxes), lowered by "zużyte".
  int? stock;

  /// Diabetes supplies: how many days one unit lasts (a sensor: 14).
  int? wearDays;

  /// Diabetes supplies: when the unit in use was put on.
  DateTime? inUseSince;

  DateTime createdAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [Medicine]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Medicine copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    _is80df4p.MedicineKind? kind,
    String? substance,
    String? strength,
    DateTime? expiresOn = const _isc.$UndefinedDateTime(),
    String? quantity,
    String? location,
    _isc.UuidValue? memberId = const _isc.$UndefinedUuidValue(),
    String? notes,
    DateTime? prescriptionExpiresOn = const _isc.$UndefinedDateTime(),
    DateTime? nextPurchaseOn = const _isc.$UndefinedDateTime(),
    DateTime? earliestPurchaseOn = const _isc.$UndefinedDateTime(),
    int? stock,
    int? wearDays,
    DateTime? inUseSince = const _isc.$UndefinedDateTime(),
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Medicine',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'kind': kind.toJson(),
      if (substance != null) 'substance': substance,
      if (strength != null) 'strength': strength,
      if (expiresOn != null) 'expiresOn': expiresOn?.toJson(),
      if (quantity != null) 'quantity': quantity,
      if (location != null) 'location': location,
      if (memberId != null) 'memberId': memberId?.toJson(),
      if (notes != null) 'notes': notes,
      if (prescriptionExpiresOn != null) 'prescriptionExpiresOn': prescriptionExpiresOn?.toJson(),
      if (nextPurchaseOn != null) 'nextPurchaseOn': nextPurchaseOn?.toJson(),
      if (earliestPurchaseOn != null) 'earliestPurchaseOn': earliestPurchaseOn?.toJson(),
      if (stock != null) 'stock': stock,
      if (wearDays != null) 'wearDays': wearDays,
      if (inUseSince != null) 'inUseSince': inUseSince?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Medicine',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'kind': kind.toJson(),
      if (substance != null) 'substance': substance,
      if (strength != null) 'strength': strength,
      if (expiresOn != null) 'expiresOn': expiresOn?.toJson(),
      if (quantity != null) 'quantity': quantity,
      if (location != null) 'location': location,
      if (memberId != null) 'memberId': memberId?.toJson(),
      if (notes != null) 'notes': notes,
      if (prescriptionExpiresOn != null) 'prescriptionExpiresOn': prescriptionExpiresOn?.toJson(),
      if (nextPurchaseOn != null) 'nextPurchaseOn': nextPurchaseOn?.toJson(),
      if (earliestPurchaseOn != null) 'earliestPurchaseOn': earliestPurchaseOn?.toJson(),
      if (stock != null) 'stock': stock,
      if (wearDays != null) 'wearDays': wearDays,
      if (inUseSince != null) 'inUseSince': inUseSince?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  static MedicineInclude include() {
    return MedicineInclude._();
  }

  static MedicineIncludeList includeList({
    _isd.WhereExpressionBuilder<MedicineTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<MedicineTable>? orderBy,
    _isd.OrderByListBuilder<MedicineTable>? orderByList,
    MedicineInclude? include,
  }) {
    return MedicineIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Medicine.t),
      orderByList: orderByList?.call(Medicine.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MedicineImpl extends Medicine {
  _MedicineImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    required _is80df4p.MedicineKind kind,
    String? substance,
    String? strength,
    DateTime? expiresOn,
    String? quantity,
    String? location,
    _isc.UuidValue? memberId,
    String? notes,
    DateTime? prescriptionExpiresOn,
    DateTime? nextPurchaseOn,
    DateTime? earliestPurchaseOn,
    int? stock,
    int? wearDays,
    DateTime? inUseSince,
    required DateTime createdAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         kind: kind,
         substance: substance,
         strength: strength,
         expiresOn: expiresOn,
         quantity: quantity,
         location: location,
         memberId: memberId,
         notes: notes,
         prescriptionExpiresOn: prescriptionExpiresOn,
         nextPurchaseOn: nextPurchaseOn,
         earliestPurchaseOn: earliestPurchaseOn,
         stock: stock,
         wearDays: wearDays,
         inUseSince: inUseSince,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Medicine]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Medicine copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    _is80df4p.MedicineKind? kind,
    Object? substance = _Undefined,
    Object? strength = _Undefined,
    DateTime? expiresOn = const _isc.$UndefinedDateTime(),
    Object? quantity = _Undefined,
    Object? location = _Undefined,
    _isc.UuidValue? memberId = const _isc.$UndefinedUuidValue(),
    Object? notes = _Undefined,
    DateTime? prescriptionExpiresOn = const _isc.$UndefinedDateTime(),
    DateTime? nextPurchaseOn = const _isc.$UndefinedDateTime(),
    DateTime? earliestPurchaseOn = const _isc.$UndefinedDateTime(),
    Object? stock = _Undefined,
    Object? wearDays = _Undefined,
    DateTime? inUseSince = const _isc.$UndefinedDateTime(),
    DateTime? createdAt,
  }) {
    return Medicine(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      substance: substance is String? ? substance : this.substance,
      strength: strength is String? ? strength : this.strength,
      expiresOn: expiresOn is _isc.UndefinedSentinel ? this.expiresOn : expiresOn,
      quantity: quantity is String? ? quantity : this.quantity,
      location: location is String? ? location : this.location,
      memberId: memberId is _isc.UndefinedSentinel ? this.memberId : memberId,
      notes: notes is String? ? notes : this.notes,
      prescriptionExpiresOn: prescriptionExpiresOn is _isc.UndefinedSentinel
          ? this.prescriptionExpiresOn
          : prescriptionExpiresOn,
      nextPurchaseOn: nextPurchaseOn is _isc.UndefinedSentinel ? this.nextPurchaseOn : nextPurchaseOn,
      earliestPurchaseOn: earliestPurchaseOn is _isc.UndefinedSentinel ? this.earliestPurchaseOn : earliestPurchaseOn,
      stock: stock is int? ? stock : this.stock,
      wearDays: wearDays is int? ? wearDays : this.wearDays,
      inUseSince: inUseSince is _isc.UndefinedSentinel ? this.inUseSince : inUseSince,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class MedicineUpdateTable extends _isd.UpdateTable<MedicineTable> {
  MedicineUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(table.spaceId, value);

  _isd.ColumnValue<String, String> name(String value) => _isd.ColumnValue(table.name, value);

  _isd.ColumnValue<_is80df4p.MedicineKind, _is80df4p.MedicineKind> kind(_is80df4p.MedicineKind value) =>
      _isd.ColumnValue(table.kind, value);

  _isd.ColumnValue<String, String> substance(String? value) => _isd.ColumnValue(table.substance, value);

  _isd.ColumnValue<String, String> strength(String? value) => _isd.ColumnValue(table.strength, value);

  _isd.ColumnValue<DateTime, DateTime> expiresOn(DateTime? value) => _isd.ColumnValue(table.expiresOn, value);

  _isd.ColumnValue<String, String> quantity(String? value) => _isd.ColumnValue(table.quantity, value);

  _isd.ColumnValue<String, String> location(String? value) => _isd.ColumnValue(table.location, value);

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> memberId(_isc.UuidValue? value) =>
      _isd.ColumnValue(table.memberId, value);

  _isd.ColumnValue<String, String> notes(String? value) => _isd.ColumnValue(table.notes, value);

  _isd.ColumnValue<DateTime, DateTime> prescriptionExpiresOn(DateTime? value) =>
      _isd.ColumnValue(table.prescriptionExpiresOn, value);

  _isd.ColumnValue<DateTime, DateTime> nextPurchaseOn(DateTime? value) => _isd.ColumnValue(table.nextPurchaseOn, value);

  _isd.ColumnValue<DateTime, DateTime> earliestPurchaseOn(DateTime? value) =>
      _isd.ColumnValue(table.earliestPurchaseOn, value);

  _isd.ColumnValue<int, int> stock(int? value) => _isd.ColumnValue(table.stock, value);

  _isd.ColumnValue<int, int> wearDays(int? value) => _isd.ColumnValue(table.wearDays, value);

  _isd.ColumnValue<DateTime, DateTime> inUseSince(DateTime? value) => _isd.ColumnValue(table.inUseSince, value);

  _isd.ColumnValue<DateTime, DateTime> createdAt(DateTime value) => _isd.ColumnValue(table.createdAt, value);
}

class MedicineTable extends _isd.Table<_isc.UuidValue?> {
  MedicineTable({super.tableRelation}) : super(tableName: 'medicine') {
    updateTable = MedicineUpdateTable(this);
    spaceId = _isd.ColumnInt('spaceId', this);
    name = _isd.ColumnString('name', this);
    kind = _isd.ColumnEnum('kind', this, _isd.EnumSerialization.byName);
    substance = _isd.ColumnString('substance', this);
    strength = _isd.ColumnString('strength', this);
    expiresOn = _isd.ColumnDateTime('expiresOn', this);
    quantity = _isd.ColumnString('quantity', this);
    location = _isd.ColumnString('location', this);
    memberId = _isd.ColumnUuid('memberId', this);
    notes = _isd.ColumnString('notes', this);
    prescriptionExpiresOn = _isd.ColumnDateTime('prescriptionExpiresOn', this);
    nextPurchaseOn = _isd.ColumnDateTime('nextPurchaseOn', this);
    earliestPurchaseOn = _isd.ColumnDateTime('earliestPurchaseOn', this);
    stock = _isd.ColumnInt('stock', this);
    wearDays = _isd.ColumnInt('wearDays', this);
    inUseSince = _isd.ColumnDateTime('inUseSince', this);
    createdAt = _isd.ColumnDateTime('createdAt', this);
  }

  late final MedicineUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString name;

  late final _isd.ColumnEnum<_is80df4p.MedicineKind> kind;

  late final _isd.ColumnString substance;

  late final _isd.ColumnString strength;

  late final _isd.ColumnDateTime expiresOn;

  late final _isd.ColumnString quantity;

  late final _isd.ColumnString location;

  late final _isd.ColumnUuid memberId;

  late final _isd.ColumnString notes;

  /// Diabetes supplies: end of the prescription / order.
  late final _isd.ColumnDateTime prescriptionExpiresOn;

  /// Diabetes supplies: when the current purchase runs out (last purchase + coverage).
  late final _isd.ColumnDateTime nextPurchaseOn;

  /// Diabetes supplies: the order allows the next purchase only from this day.
  late final _isd.ColumnDateTime earliestPurchaseOn;

  /// Diabetes supplies: units in stock (sensors, pens, boxes), lowered by "zużyte".
  late final _isd.ColumnInt stock;

  /// Diabetes supplies: how many days one unit lasts (a sensor: 14).
  late final _isd.ColumnInt wearDays;

  /// Diabetes supplies: when the unit in use was put on.
  late final _isd.ColumnDateTime inUseSince;

  late final _isd.ColumnDateTime createdAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    name,
    kind,
    substance,
    strength,
    expiresOn,
    quantity,
    location,
    memberId,
    notes,
    prescriptionExpiresOn,
    nextPurchaseOn,
    earliestPurchaseOn,
    stock,
    wearDays,
    inUseSince,
    createdAt,
  ];
}

class MedicineInclude extends _isd.IncludeObject {
  MedicineInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Medicine.t;
}

class MedicineIncludeList extends _isd.IncludeList {
  MedicineIncludeList._({
    _isd.WhereExpressionBuilder<MedicineTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Medicine.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Medicine.t;
}

class MedicineRepository {
  const MedicineRepository._();

  /// Returns a list of [Medicine]s matching the given query parameters.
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
  Future<List<Medicine>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<MedicineTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<MedicineTable>? orderBy,
    _isd.OrderByListBuilder<MedicineTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Medicine>(
      where: where?.call(Medicine.t),
      orderBy: orderBy?.call(Medicine.t),
      orderByList: orderByList?.call(Medicine.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Medicine]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Medicine.t`.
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
  _ida.Stream<List<Medicine>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<MedicineTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<MedicineTable>? orderBy,
    _isd.OrderByListBuilder<MedicineTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Medicine>(
      where: where?.call(Medicine.t),
      orderBy: orderBy?.call(Medicine.t),
      orderByList: orderByList?.call(Medicine.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Medicine] matching the given query parameters.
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
  Future<Medicine?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<MedicineTable>? where,
    int? offset,
    _isd.OrderByBuilder<MedicineTable>? orderBy,
    _isd.OrderByListBuilder<MedicineTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Medicine>(
      where: where?.call(Medicine.t),
      orderBy: orderBy?.call(Medicine.t),
      orderByList: orderByList?.call(Medicine.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Medicine] by its [id] or null if no such row exists.
  Future<Medicine?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Medicine>(id, transaction: transaction, lockMode: lockMode, lockBehavior: lockBehavior);
  }

  /// Inserts all [Medicine]s in the list and returns the inserted rows.
  ///
  /// The returned [Medicine]s will have their `id` fields set.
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
  Future<List<Medicine>> insert(
    _isd.DatabaseSession session,
    List<Medicine> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Medicine>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Medicine] and returns the inserted row.
  ///
  /// The returned [Medicine] will have its `id` field set.
  Future<Medicine> insertRow(_isd.DatabaseSession session, Medicine row, {_isd.Transaction? transaction}) async {
    return session.db.insertRow<Medicine>(row, transaction: transaction);
  }

  /// Upserts all [Medicine]s in the list and returns the resulting rows.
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
  /// The returned [Medicine]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Medicine>> upsert(
    _isd.DatabaseSession session,
    List<Medicine> rows, {
    required _isd.ColumnSelections<MedicineTable> conflictColumns,
    _isd.ColumnSelections<MedicineTable>? updateColumns,
    _isd.WhereExpressionBuilder<MedicineTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Medicine>(
      rows,
      conflictColumns: conflictColumns(Medicine.t),
      updateColumns: updateColumns?.call(Medicine.t),
      updateWhere: updateWhere?.call(Medicine.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Medicine] and returns the resulting row.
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
  /// The returned [Medicine] will have its `id` field set.
  Future<Medicine?> upsertRow(
    _isd.DatabaseSession session,
    Medicine row, {
    required _isd.ColumnSelections<MedicineTable> conflictColumns,
    _isd.ColumnSelections<MedicineTable>? updateColumns,
    _isd.WhereExpressionBuilder<MedicineTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Medicine>(
      row,
      conflictColumns: conflictColumns(Medicine.t),
      updateColumns: updateColumns?.call(Medicine.t),
      updateWhere: updateWhere?.call(Medicine.t),
      transaction: transaction,
    );
  }

  /// Updates all [Medicine]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Medicine>> update(
    _isd.DatabaseSession session,
    List<Medicine> rows, {
    _isd.ColumnSelections<MedicineTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Medicine>(
      rows,
      columns: columns?.call(Medicine.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Medicine]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Medicine> updateRow(
    _isd.DatabaseSession session,
    Medicine row, {
    _isd.ColumnSelections<MedicineTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<Medicine>(row, columns: columns?.call(Medicine.t), transaction: transaction);
  }

  /// Updates a single [Medicine] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Medicine?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<MedicineUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<Medicine>(
      id,
      columnValues: columnValues(Medicine.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Medicine]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Medicine>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<MedicineUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<MedicineTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<MedicineTable>? orderBy,
    _isd.OrderByListBuilder<MedicineTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Medicine>(
      columnValues: columnValues(Medicine.t.updateTable),
      where: where(Medicine.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Medicine.t),
      orderByList: orderByList?.call(Medicine.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Medicine]s in the list and returns the deleted rows.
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
  Future<List<Medicine>> delete(
    _isd.DatabaseSession session,
    List<Medicine> rows, {
    _isd.OrderByBuilder<MedicineTable>? orderBy,
    _isd.OrderByListBuilder<MedicineTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Medicine>(
      rows,
      orderBy: orderBy?.call(Medicine.t),
      orderByList: orderByList?.call(Medicine.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Medicine].
  Future<Medicine> deleteRow(_isd.DatabaseSession session, Medicine row, {_isd.Transaction? transaction}) async {
    return session.db.deleteRow<Medicine>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Medicine>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<MedicineTable> where,
    _isd.OrderByBuilder<MedicineTable>? orderBy,
    _isd.OrderByListBuilder<MedicineTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Medicine>(
      where: where(Medicine.t),
      orderBy: orderBy?.call(Medicine.t),
      orderByList: orderByList?.call(Medicine.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<MedicineTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<Medicine>(where: where?.call(Medicine.t), limit: limit, transaction: transaction);
  }

  /// Acquires row-level locks on [Medicine] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<MedicineTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Medicine>(
      where: where(Medicine.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
