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

import '../deadlines/deadline_type.dart' as _izrwwps4;
import '../expenses/expense_category.dart' as _i74gqg2v;
import '../inbox/inbox_kind.dart' as _ipd9s9j3;
import '../inbox/inbox_status.dart' as _irlz3n57;

/// A message that came to the household e-mail, waiting in "Do przejrzenia". The proposed fields are read from the
/// message; nothing is saved as an expense or a deadline until someone approves it.
abstract class InboxDocument implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  InboxDocument._({
    this.id,
    this.spaceId,
    required this.kind,
    required this.status,
    required this.sender,
    required this.subject,
    required this.receivedAt,
    this.bodyText,
    this.title,
    this.amount,
    this.currency,
    this.dueOn,
    this.issuedOn,
    this.category,
    this.deadlineType,
    this.savedId,
    required this.messageId,
    required this.createdAt,
  });

  factory InboxDocument({
    _isc.UuidValue? id,
    int? spaceId,
    required _ipd9s9j3.InboxKind kind,
    required _irlz3n57.InboxStatus status,
    required String sender,
    required String subject,
    required DateTime receivedAt,
    String? bodyText,
    String? title,
    int? amount,
    String? currency,
    DateTime? dueOn,
    DateTime? issuedOn,
    _i74gqg2v.ExpenseCategory? category,
    _izrwwps4.DeadlineType? deadlineType,
    _isc.UuidValue? savedId,
    required String messageId,
    required DateTime createdAt,
  }) = _InboxDocumentImpl;

  factory InboxDocument.fromJson(Map<String, dynamic> jsonSerialization) {
    return InboxDocument(
      id: jsonSerialization['id'] == null ? null : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      kind: _ipd9s9j3.InboxKind.fromJson((jsonSerialization['kind'] as String)),
      status: _irlz3n57.InboxStatus.fromJson((jsonSerialization['status'] as String)),
      sender: jsonSerialization['sender'] as String,
      subject: jsonSerialization['subject'] as String,
      receivedAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['receivedAt']),
      bodyText: jsonSerialization['bodyText'] as String?,
      title: jsonSerialization['title'] as String?,
      amount: jsonSerialization['amount'] as int?,
      currency: jsonSerialization['currency'] as String?,
      dueOn: jsonSerialization['dueOn'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['dueOn']),
      issuedOn: jsonSerialization['issuedOn'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['issuedOn']),
      category: jsonSerialization['category'] == null
          ? null
          : _i74gqg2v.ExpenseCategory.fromJson((jsonSerialization['category'] as String)),
      deadlineType: jsonSerialization['deadlineType'] == null
          ? null
          : _izrwwps4.DeadlineType.fromJson((jsonSerialization['deadlineType'] as String)),
      savedId: jsonSerialization['savedId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['savedId']),
      messageId: jsonSerialization['messageId'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = InboxDocumentTable();

  static const db = InboxDocumentRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  _ipd9s9j3.InboxKind kind;

  _irlz3n57.InboxStatus status;

  String sender;

  String subject;

  DateTime receivedAt;

  /// Plain text of the message, shortened.
  String? bodyText;

  /// Proposed title (store, supplier or document name).
  String? title;

  /// Proposed amount in grosze.
  int? amount;

  String? currency;

  /// Payment deadline or end of the policy / contract.
  DateTime? dueOn;

  /// Date of the invoice or receipt.
  DateTime? issuedOn;

  _i74gqg2v.ExpenseCategory? category;

  _izrwwps4.DeadlineType? deadlineType;

  /// The expense or deadline it was saved as.
  _isc.UuidValue? savedId;

  /// Server message id, so a message is delivered once.
  String messageId;

  DateTime createdAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [InboxDocument]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  InboxDocument copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    _ipd9s9j3.InboxKind? kind,
    _irlz3n57.InboxStatus? status,
    String? sender,
    String? subject,
    DateTime? receivedAt,
    String? bodyText,
    String? title,
    int? amount,
    String? currency,
    DateTime? dueOn = const _isc.$UndefinedDateTime(),
    DateTime? issuedOn = const _isc.$UndefinedDateTime(),
    _i74gqg2v.ExpenseCategory? category,
    _izrwwps4.DeadlineType? deadlineType,
    _isc.UuidValue? savedId = const _isc.$UndefinedUuidValue(),
    String? messageId,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InboxDocument',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'kind': kind.toJson(),
      'status': status.toJson(),
      'sender': sender,
      'subject': subject,
      'receivedAt': receivedAt.toJson(),
      if (bodyText != null) 'bodyText': bodyText,
      if (title != null) 'title': title,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (dueOn != null) 'dueOn': dueOn?.toJson(),
      if (issuedOn != null) 'issuedOn': issuedOn?.toJson(),
      if (category != null) 'category': category?.toJson(),
      if (deadlineType != null) 'deadlineType': deadlineType?.toJson(),
      if (savedId != null) 'savedId': savedId?.toJson(),
      'messageId': messageId,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'InboxDocument',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'kind': kind.toJson(),
      'status': status.toJson(),
      'sender': sender,
      'subject': subject,
      'receivedAt': receivedAt.toJson(),
      if (bodyText != null) 'bodyText': bodyText,
      if (title != null) 'title': title,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (dueOn != null) 'dueOn': dueOn?.toJson(),
      if (issuedOn != null) 'issuedOn': issuedOn?.toJson(),
      if (category != null) 'category': category?.toJson(),
      if (deadlineType != null) 'deadlineType': deadlineType?.toJson(),
      if (savedId != null) 'savedId': savedId?.toJson(),
      'messageId': messageId,
      'createdAt': createdAt.toJson(),
    };
  }

  static InboxDocumentInclude include() {
    return InboxDocumentInclude._();
  }

  static InboxDocumentIncludeList includeList({
    _isd.WhereExpressionBuilder<InboxDocumentTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<InboxDocumentTable>? orderBy,
    _isd.OrderByListBuilder<InboxDocumentTable>? orderByList,
    InboxDocumentInclude? include,
  }) {
    return InboxDocumentIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(InboxDocument.t),
      orderByList: orderByList?.call(InboxDocument.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _InboxDocumentImpl extends InboxDocument {
  _InboxDocumentImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required _ipd9s9j3.InboxKind kind,
    required _irlz3n57.InboxStatus status,
    required String sender,
    required String subject,
    required DateTime receivedAt,
    String? bodyText,
    String? title,
    int? amount,
    String? currency,
    DateTime? dueOn,
    DateTime? issuedOn,
    _i74gqg2v.ExpenseCategory? category,
    _izrwwps4.DeadlineType? deadlineType,
    _isc.UuidValue? savedId,
    required String messageId,
    required DateTime createdAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         kind: kind,
         status: status,
         sender: sender,
         subject: subject,
         receivedAt: receivedAt,
         bodyText: bodyText,
         title: title,
         amount: amount,
         currency: currency,
         dueOn: dueOn,
         issuedOn: issuedOn,
         category: category,
         deadlineType: deadlineType,
         savedId: savedId,
         messageId: messageId,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [InboxDocument]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  InboxDocument copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _ipd9s9j3.InboxKind? kind,
    _irlz3n57.InboxStatus? status,
    String? sender,
    String? subject,
    DateTime? receivedAt,
    Object? bodyText = _Undefined,
    Object? title = _Undefined,
    Object? amount = _Undefined,
    Object? currency = _Undefined,
    DateTime? dueOn = const _isc.$UndefinedDateTime(),
    DateTime? issuedOn = const _isc.$UndefinedDateTime(),
    Object? category = _Undefined,
    Object? deadlineType = _Undefined,
    _isc.UuidValue? savedId = const _isc.$UndefinedUuidValue(),
    String? messageId,
    DateTime? createdAt,
  }) {
    return InboxDocument(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      kind: kind ?? this.kind,
      status: status ?? this.status,
      sender: sender ?? this.sender,
      subject: subject ?? this.subject,
      receivedAt: receivedAt ?? this.receivedAt,
      bodyText: bodyText is String? ? bodyText : this.bodyText,
      title: title is String? ? title : this.title,
      amount: amount is int? ? amount : this.amount,
      currency: currency is String? ? currency : this.currency,
      dueOn: dueOn is _isc.UndefinedSentinel ? this.dueOn : dueOn,
      issuedOn: issuedOn is _isc.UndefinedSentinel ? this.issuedOn : issuedOn,
      category: category is _i74gqg2v.ExpenseCategory? ? category : this.category,
      deadlineType: deadlineType is _izrwwps4.DeadlineType? ? deadlineType : this.deadlineType,
      savedId: savedId is _isc.UndefinedSentinel ? this.savedId : savedId,
      messageId: messageId ?? this.messageId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class InboxDocumentUpdateTable extends _isd.UpdateTable<InboxDocumentTable> {
  InboxDocumentUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(table.spaceId, value);

  _isd.ColumnValue<_ipd9s9j3.InboxKind, _ipd9s9j3.InboxKind> kind(_ipd9s9j3.InboxKind value) =>
      _isd.ColumnValue(table.kind, value);

  _isd.ColumnValue<_irlz3n57.InboxStatus, _irlz3n57.InboxStatus> status(_irlz3n57.InboxStatus value) =>
      _isd.ColumnValue(table.status, value);

  _isd.ColumnValue<String, String> sender(String value) => _isd.ColumnValue(table.sender, value);

  _isd.ColumnValue<String, String> subject(String value) => _isd.ColumnValue(table.subject, value);

  _isd.ColumnValue<DateTime, DateTime> receivedAt(DateTime value) => _isd.ColumnValue(table.receivedAt, value);

  _isd.ColumnValue<String, String> bodyText(String? value) => _isd.ColumnValue(table.bodyText, value);

  _isd.ColumnValue<String, String> title(String? value) => _isd.ColumnValue(table.title, value);

  _isd.ColumnValue<int, int> amount(int? value) => _isd.ColumnValue(table.amount, value);

  _isd.ColumnValue<String, String> currency(String? value) => _isd.ColumnValue(table.currency, value);

  _isd.ColumnValue<DateTime, DateTime> dueOn(DateTime? value) => _isd.ColumnValue(table.dueOn, value);

  _isd.ColumnValue<DateTime, DateTime> issuedOn(DateTime? value) => _isd.ColumnValue(table.issuedOn, value);

  _isd.ColumnValue<_i74gqg2v.ExpenseCategory, _i74gqg2v.ExpenseCategory> category(_i74gqg2v.ExpenseCategory? value) =>
      _isd.ColumnValue(table.category, value);

  _isd.ColumnValue<_izrwwps4.DeadlineType, _izrwwps4.DeadlineType> deadlineType(_izrwwps4.DeadlineType? value) =>
      _isd.ColumnValue(table.deadlineType, value);

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> savedId(_isc.UuidValue? value) =>
      _isd.ColumnValue(table.savedId, value);

  _isd.ColumnValue<String, String> messageId(String value) => _isd.ColumnValue(table.messageId, value);

  _isd.ColumnValue<DateTime, DateTime> createdAt(DateTime value) => _isd.ColumnValue(table.createdAt, value);
}

class InboxDocumentTable extends _isd.Table<_isc.UuidValue?> {
  InboxDocumentTable({super.tableRelation}) : super(tableName: 'inbox_document') {
    updateTable = InboxDocumentUpdateTable(this);
    spaceId = _isd.ColumnInt('spaceId', this);
    kind = _isd.ColumnEnum('kind', this, _isd.EnumSerialization.byName);
    status = _isd.ColumnEnum('status', this, _isd.EnumSerialization.byName);
    sender = _isd.ColumnString('sender', this);
    subject = _isd.ColumnString('subject', this);
    receivedAt = _isd.ColumnDateTime('receivedAt', this);
    bodyText = _isd.ColumnString('bodyText', this);
    title = _isd.ColumnString('title', this);
    amount = _isd.ColumnInt('amount', this);
    currency = _isd.ColumnString('currency', this);
    dueOn = _isd.ColumnDateTime('dueOn', this);
    issuedOn = _isd.ColumnDateTime('issuedOn', this);
    category = _isd.ColumnEnum('category', this, _isd.EnumSerialization.byName);
    deadlineType = _isd.ColumnEnum('deadlineType', this, _isd.EnumSerialization.byName);
    savedId = _isd.ColumnUuid('savedId', this);
    messageId = _isd.ColumnString('messageId', this);
    createdAt = _isd.ColumnDateTime('createdAt', this);
  }

  late final InboxDocumentUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnEnum<_ipd9s9j3.InboxKind> kind;

  late final _isd.ColumnEnum<_irlz3n57.InboxStatus> status;

  late final _isd.ColumnString sender;

  late final _isd.ColumnString subject;

  late final _isd.ColumnDateTime receivedAt;

  /// Plain text of the message, shortened.
  late final _isd.ColumnString bodyText;

  /// Proposed title (store, supplier or document name).
  late final _isd.ColumnString title;

  /// Proposed amount in grosze.
  late final _isd.ColumnInt amount;

  late final _isd.ColumnString currency;

  /// Payment deadline or end of the policy / contract.
  late final _isd.ColumnDateTime dueOn;

  /// Date of the invoice or receipt.
  late final _isd.ColumnDateTime issuedOn;

  late final _isd.ColumnEnum<_i74gqg2v.ExpenseCategory> category;

  late final _isd.ColumnEnum<_izrwwps4.DeadlineType> deadlineType;

  /// The expense or deadline it was saved as.
  late final _isd.ColumnUuid savedId;

  /// Server message id, so a message is delivered once.
  late final _isd.ColumnString messageId;

  late final _isd.ColumnDateTime createdAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    kind,
    status,
    sender,
    subject,
    receivedAt,
    bodyText,
    title,
    amount,
    currency,
    dueOn,
    issuedOn,
    category,
    deadlineType,
    savedId,
    messageId,
    createdAt,
  ];
}

class InboxDocumentInclude extends _isd.IncludeObject {
  InboxDocumentInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => InboxDocument.t;
}

class InboxDocumentIncludeList extends _isd.IncludeList {
  InboxDocumentIncludeList._({
    _isd.WhereExpressionBuilder<InboxDocumentTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(InboxDocument.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => InboxDocument.t;
}

class InboxDocumentRepository {
  const InboxDocumentRepository._();

  /// Returns a list of [InboxDocument]s matching the given query parameters.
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
  Future<List<InboxDocument>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<InboxDocumentTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<InboxDocumentTable>? orderBy,
    _isd.OrderByListBuilder<InboxDocumentTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<InboxDocument>(
      where: where?.call(InboxDocument.t),
      orderBy: orderBy?.call(InboxDocument.t),
      orderByList: orderByList?.call(InboxDocument.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [InboxDocument]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `InboxDocument.t`.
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
  _ida.Stream<List<InboxDocument>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<InboxDocumentTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<InboxDocumentTable>? orderBy,
    _isd.OrderByListBuilder<InboxDocumentTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<InboxDocument>(
      where: where?.call(InboxDocument.t),
      orderBy: orderBy?.call(InboxDocument.t),
      orderByList: orderByList?.call(InboxDocument.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [InboxDocument] matching the given query parameters.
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
  Future<InboxDocument?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<InboxDocumentTable>? where,
    int? offset,
    _isd.OrderByBuilder<InboxDocumentTable>? orderBy,
    _isd.OrderByListBuilder<InboxDocumentTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<InboxDocument>(
      where: where?.call(InboxDocument.t),
      orderBy: orderBy?.call(InboxDocument.t),
      orderByList: orderByList?.call(InboxDocument.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [InboxDocument] by its [id] or null if no such row exists.
  Future<InboxDocument?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<InboxDocument>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [InboxDocument]s in the list and returns the inserted rows.
  ///
  /// The returned [InboxDocument]s will have their `id` fields set.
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
  Future<List<InboxDocument>> insert(
    _isd.DatabaseSession session,
    List<InboxDocument> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<InboxDocument>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [InboxDocument] and returns the inserted row.
  ///
  /// The returned [InboxDocument] will have its `id` field set.
  Future<InboxDocument> insertRow(
    _isd.DatabaseSession session,
    InboxDocument row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<InboxDocument>(row, transaction: transaction);
  }

  /// Upserts all [InboxDocument]s in the list and returns the resulting rows.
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
  /// The returned [InboxDocument]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<InboxDocument>> upsert(
    _isd.DatabaseSession session,
    List<InboxDocument> rows, {
    required _isd.ColumnSelections<InboxDocumentTable> conflictColumns,
    _isd.ColumnSelections<InboxDocumentTable>? updateColumns,
    _isd.WhereExpressionBuilder<InboxDocumentTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<InboxDocument>(
      rows,
      conflictColumns: conflictColumns(InboxDocument.t),
      updateColumns: updateColumns?.call(InboxDocument.t),
      updateWhere: updateWhere?.call(InboxDocument.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [InboxDocument] and returns the resulting row.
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
  /// The returned [InboxDocument] will have its `id` field set.
  Future<InboxDocument?> upsertRow(
    _isd.DatabaseSession session,
    InboxDocument row, {
    required _isd.ColumnSelections<InboxDocumentTable> conflictColumns,
    _isd.ColumnSelections<InboxDocumentTable>? updateColumns,
    _isd.WhereExpressionBuilder<InboxDocumentTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<InboxDocument>(
      row,
      conflictColumns: conflictColumns(InboxDocument.t),
      updateColumns: updateColumns?.call(InboxDocument.t),
      updateWhere: updateWhere?.call(InboxDocument.t),
      transaction: transaction,
    );
  }

  /// Updates all [InboxDocument]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<InboxDocument>> update(
    _isd.DatabaseSession session,
    List<InboxDocument> rows, {
    _isd.ColumnSelections<InboxDocumentTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<InboxDocument>(
      rows,
      columns: columns?.call(InboxDocument.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [InboxDocument]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<InboxDocument> updateRow(
    _isd.DatabaseSession session,
    InboxDocument row, {
    _isd.ColumnSelections<InboxDocumentTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<InboxDocument>(row, columns: columns?.call(InboxDocument.t), transaction: transaction);
  }

  /// Updates a single [InboxDocument] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<InboxDocument?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<InboxDocumentUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<InboxDocument>(
      id,
      columnValues: columnValues(InboxDocument.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [InboxDocument]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<InboxDocument>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<InboxDocumentUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<InboxDocumentTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<InboxDocumentTable>? orderBy,
    _isd.OrderByListBuilder<InboxDocumentTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<InboxDocument>(
      columnValues: columnValues(InboxDocument.t.updateTable),
      where: where(InboxDocument.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(InboxDocument.t),
      orderByList: orderByList?.call(InboxDocument.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [InboxDocument]s in the list and returns the deleted rows.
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
  Future<List<InboxDocument>> delete(
    _isd.DatabaseSession session,
    List<InboxDocument> rows, {
    _isd.OrderByBuilder<InboxDocumentTable>? orderBy,
    _isd.OrderByListBuilder<InboxDocumentTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<InboxDocument>(
      rows,
      orderBy: orderBy?.call(InboxDocument.t),
      orderByList: orderByList?.call(InboxDocument.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [InboxDocument].
  Future<InboxDocument> deleteRow(
    _isd.DatabaseSession session,
    InboxDocument row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<InboxDocument>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<InboxDocument>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<InboxDocumentTable> where,
    _isd.OrderByBuilder<InboxDocumentTable>? orderBy,
    _isd.OrderByListBuilder<InboxDocumentTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<InboxDocument>(
      where: where(InboxDocument.t),
      orderBy: orderBy?.call(InboxDocument.t),
      orderByList: orderByList?.call(InboxDocument.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<InboxDocumentTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<InboxDocument>(where: where?.call(InboxDocument.t), limit: limit, transaction: transaction);
  }

  /// Acquires row-level locks on [InboxDocument] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<InboxDocumentTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<InboxDocument>(
      where: where(InboxDocument.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
