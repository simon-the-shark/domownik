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

import '../medicine/medicine_kind.dart' as _is80df4p;

/// A medicine or a diabetes supply (insulin, sensors, strips…). Dosage is never suggested.
abstract class Medicine implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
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
    _is.UuidValue? id,
    int? spaceId,
    required String name,
    required _is80df4p.MedicineKind kind,
    String? substance,
    String? strength,
    DateTime? expiresOn,
    String? quantity,
    String? location,
    _is.UuidValue? memberId,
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
      id: jsonSerialization['id'] == null ? null : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      kind: _is80df4p.MedicineKind.fromJson((jsonSerialization['kind'] as String)),
      substance: jsonSerialization['substance'] as String?,
      strength: jsonSerialization['strength'] as String?,
      expiresOn: jsonSerialization['expiresOn'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['expiresOn']),
      quantity: jsonSerialization['quantity'] as String?,
      location: jsonSerialization['location'] as String?,
      memberId: jsonSerialization['memberId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['memberId']),
      notes: jsonSerialization['notes'] as String?,
      prescriptionExpiresOn: jsonSerialization['prescriptionExpiresOn'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['prescriptionExpiresOn']),
      nextPurchaseOn: jsonSerialization['nextPurchaseOn'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['nextPurchaseOn']),
      earliestPurchaseOn: jsonSerialization['earliestPurchaseOn'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['earliestPurchaseOn']),
      stock: jsonSerialization['stock'] as int?,
      wearDays: jsonSerialization['wearDays'] as int?,
      inUseSince: jsonSerialization['inUseSince'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['inUseSince']),
      createdAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = MedicineTable();

  static const db = MedicineRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  _is80df4p.MedicineKind kind;

  String? substance;

  String? strength;

  DateTime? expiresOn;

  String? quantity;

  String? location;

  _is.UuidValue? memberId;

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
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [Medicine]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Medicine copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    _is80df4p.MedicineKind? kind,
    String? substance,
    String? strength,
    DateTime? expiresOn = const _is.$UndefinedDateTime(),
    String? quantity,
    String? location,
    _is.UuidValue? memberId = const _is.$UndefinedUuidValue(),
    String? notes,
    DateTime? prescriptionExpiresOn = const _is.$UndefinedDateTime(),
    DateTime? nextPurchaseOn = const _is.$UndefinedDateTime(),
    DateTime? earliestPurchaseOn = const _is.$UndefinedDateTime(),
    int? stock,
    int? wearDays,
    DateTime? inUseSince = const _is.$UndefinedDateTime(),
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
    _is.WhereExpressionBuilder<MedicineTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MedicineTable>? orderBy,
    _is.OrderByListBuilder<MedicineTable>? orderByList,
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
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MedicineImpl extends Medicine {
  _MedicineImpl({
    _is.UuidValue? id,
    int? spaceId,
    required String name,
    required _is80df4p.MedicineKind kind,
    String? substance,
    String? strength,
    DateTime? expiresOn,
    String? quantity,
    String? location,
    _is.UuidValue? memberId,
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
  @_is.useResult
  @override
  Medicine copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    _is80df4p.MedicineKind? kind,
    Object? substance = _Undefined,
    Object? strength = _Undefined,
    DateTime? expiresOn = const _is.$UndefinedDateTime(),
    Object? quantity = _Undefined,
    Object? location = _Undefined,
    _is.UuidValue? memberId = const _is.$UndefinedUuidValue(),
    Object? notes = _Undefined,
    DateTime? prescriptionExpiresOn = const _is.$UndefinedDateTime(),
    DateTime? nextPurchaseOn = const _is.$UndefinedDateTime(),
    DateTime? earliestPurchaseOn = const _is.$UndefinedDateTime(),
    Object? stock = _Undefined,
    Object? wearDays = _Undefined,
    DateTime? inUseSince = const _is.$UndefinedDateTime(),
    DateTime? createdAt,
  }) {
    return Medicine(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      substance: substance is String? ? substance : this.substance,
      strength: strength is String? ? strength : this.strength,
      expiresOn: expiresOn is _is.UndefinedSentinel ? this.expiresOn : expiresOn,
      quantity: quantity is String? ? quantity : this.quantity,
      location: location is String? ? location : this.location,
      memberId: memberId is _is.UndefinedSentinel ? this.memberId : memberId,
      notes: notes is String? ? notes : this.notes,
      prescriptionExpiresOn: prescriptionExpiresOn is _is.UndefinedSentinel
          ? this.prescriptionExpiresOn
          : prescriptionExpiresOn,
      nextPurchaseOn: nextPurchaseOn is _is.UndefinedSentinel ? this.nextPurchaseOn : nextPurchaseOn,
      earliestPurchaseOn: earliestPurchaseOn is _is.UndefinedSentinel ? this.earliestPurchaseOn : earliestPurchaseOn,
      stock: stock is int? ? stock : this.stock,
      wearDays: wearDays is int? ? wearDays : this.wearDays,
      inUseSince: inUseSince is _is.UndefinedSentinel ? this.inUseSince : inUseSince,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class MedicineUpdateTable extends _is.UpdateTable<MedicineTable> {
  MedicineUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(table.spaceId, value);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(table.name, value);

  _is.ColumnValue<_is80df4p.MedicineKind, _is80df4p.MedicineKind> kind(_is80df4p.MedicineKind value) =>
      _is.ColumnValue(table.kind, value);

  _is.ColumnValue<String, String> substance(String? value) => _is.ColumnValue(table.substance, value);

  _is.ColumnValue<String, String> strength(String? value) => _is.ColumnValue(table.strength, value);

  _is.ColumnValue<DateTime, DateTime> expiresOn(DateTime? value) => _is.ColumnValue(table.expiresOn, value);

  _is.ColumnValue<String, String> quantity(String? value) => _is.ColumnValue(table.quantity, value);

  _is.ColumnValue<String, String> location(String? value) => _is.ColumnValue(table.location, value);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> memberId(_is.UuidValue? value) =>
      _is.ColumnValue(table.memberId, value);

  _is.ColumnValue<String, String> notes(String? value) => _is.ColumnValue(table.notes, value);

  _is.ColumnValue<DateTime, DateTime> prescriptionExpiresOn(DateTime? value) =>
      _is.ColumnValue(table.prescriptionExpiresOn, value);

  _is.ColumnValue<DateTime, DateTime> nextPurchaseOn(DateTime? value) => _is.ColumnValue(table.nextPurchaseOn, value);

  _is.ColumnValue<DateTime, DateTime> earliestPurchaseOn(DateTime? value) =>
      _is.ColumnValue(table.earliestPurchaseOn, value);

  _is.ColumnValue<int, int> stock(int? value) => _is.ColumnValue(table.stock, value);

  _is.ColumnValue<int, int> wearDays(int? value) => _is.ColumnValue(table.wearDays, value);

  _is.ColumnValue<DateTime, DateTime> inUseSince(DateTime? value) => _is.ColumnValue(table.inUseSince, value);

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) => _is.ColumnValue(table.createdAt, value);
}

class MedicineTable extends _is.Table<_is.UuidValue?> {
  MedicineTable({super.tableRelation}) : super(tableName: 'medicine') {
    updateTable = MedicineUpdateTable(this);
    spaceId = _is.ColumnInt('spaceId', this);
    name = _is.ColumnString('name', this);
    kind = _is.ColumnEnum('kind', this, _is.EnumSerialization.byName);
    substance = _is.ColumnString('substance', this);
    strength = _is.ColumnString('strength', this);
    expiresOn = _is.ColumnDateTime('expiresOn', this);
    quantity = _is.ColumnString('quantity', this);
    location = _is.ColumnString('location', this);
    memberId = _is.ColumnUuid('memberId', this);
    notes = _is.ColumnString('notes', this);
    prescriptionExpiresOn = _is.ColumnDateTime('prescriptionExpiresOn', this);
    nextPurchaseOn = _is.ColumnDateTime('nextPurchaseOn', this);
    earliestPurchaseOn = _is.ColumnDateTime('earliestPurchaseOn', this);
    stock = _is.ColumnInt('stock', this);
    wearDays = _is.ColumnInt('wearDays', this);
    inUseSince = _is.ColumnDateTime('inUseSince', this);
    createdAt = _is.ColumnDateTime('createdAt', this);
  }

  late final MedicineUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  late final _is.ColumnString name;

  late final _is.ColumnEnum<_is80df4p.MedicineKind> kind;

  late final _is.ColumnString substance;

  late final _is.ColumnString strength;

  late final _is.ColumnDateTime expiresOn;

  late final _is.ColumnString quantity;

  late final _is.ColumnString location;

  late final _is.ColumnUuid memberId;

  late final _is.ColumnString notes;

  /// Diabetes supplies: end of the prescription / order.
  late final _is.ColumnDateTime prescriptionExpiresOn;

  /// Diabetes supplies: when the current purchase runs out (last purchase + coverage).
  late final _is.ColumnDateTime nextPurchaseOn;

  /// Diabetes supplies: the order allows the next purchase only from this day.
  late final _is.ColumnDateTime earliestPurchaseOn;

  /// Diabetes supplies: units in stock (sensors, pens, boxes), lowered by "zużyte".
  late final _is.ColumnInt stock;

  /// Diabetes supplies: how many days one unit lasts (a sensor: 14).
  late final _is.ColumnInt wearDays;

  /// Diabetes supplies: when the unit in use was put on.
  late final _is.ColumnDateTime inUseSince;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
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

class MedicineInclude extends _is.IncludeObject {
  MedicineInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => Medicine.t;
}

class MedicineIncludeList extends _is.IncludeList {
  MedicineIncludeList._({
    _is.WhereExpressionBuilder<MedicineTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Medicine.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => Medicine.t;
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
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MedicineTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MedicineTable>? orderBy,
    _is.OrderByListBuilder<MedicineTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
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
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MedicineTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MedicineTable>? orderBy,
    _is.OrderByListBuilder<MedicineTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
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
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MedicineTable>? where,
    int? offset,
    _is.OrderByBuilder<MedicineTable>? orderBy,
    _is.OrderByListBuilder<MedicineTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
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
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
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
    _is.DatabaseSession session,
    List<Medicine> rows, {
    _is.Transaction? transaction,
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
  Future<Medicine> insertRow(_is.DatabaseSession session, Medicine row, {_is.Transaction? transaction}) async {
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
    _is.DatabaseSession session,
    List<Medicine> rows, {
    required _is.ColumnSelections<MedicineTable> conflictColumns,
    _is.ColumnSelections<MedicineTable>? updateColumns,
    _is.WhereExpressionBuilder<MedicineTable>? updateWhere,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    Medicine row, {
    required _is.ColumnSelections<MedicineTable> conflictColumns,
    _is.ColumnSelections<MedicineTable>? updateColumns,
    _is.WhereExpressionBuilder<MedicineTable>? updateWhere,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    List<Medicine> rows, {
    _is.ColumnSelections<MedicineTable>? columns,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    Medicine row, {
    _is.ColumnSelections<MedicineTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Medicine>(row, columns: columns?.call(Medicine.t), transaction: transaction);
  }

  /// Updates a single [Medicine] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Medicine?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<MedicineUpdateTable> columnValues,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<MedicineUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<MedicineTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MedicineTable>? orderBy,
    _is.OrderByListBuilder<MedicineTable>? orderByList,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    List<Medicine> rows, {
    _is.OrderByBuilder<MedicineTable>? orderBy,
    _is.OrderByListBuilder<MedicineTable>? orderByList,
    _is.Transaction? transaction,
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
  Future<Medicine> deleteRow(_is.DatabaseSession session, Medicine row, {_is.Transaction? transaction}) async {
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
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MedicineTable> where,
    _is.OrderByBuilder<MedicineTable>? orderBy,
    _is.OrderByListBuilder<MedicineTable>? orderByList,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MedicineTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Medicine>(where: where?.call(Medicine.t), limit: limit, transaction: transaction);
  }

  /// Acquires row-level locks on [Medicine] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MedicineTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Medicine>(
      where: where(Medicine.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
