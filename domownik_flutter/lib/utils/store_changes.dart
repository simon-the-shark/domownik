import "dart:convert";

import "package:serverpod_database/serverpod_database.dart";
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show UuidValue;

/// Writes only what changed in a row.
///
/// Sync merges field by field: the later write of each field wins. A plain `updateRow` writes every column, so it
/// stamps the fields nobody touched as new too, and the other person's change to them, made meanwhile on their phone,
/// is lost. Use this for every update of a synced row.
extension StoreChangesX<T extends TableRow<UuidValue?>> on T {
  /// Stores the columns in which this row differs from [since], the row the change was made from. Without [since] it is
  /// compared with the row stored now.
  ///
  /// [together] lists column names that only make sense as a set (an amount and its shares): when one of them changed,
  /// all of them are written, so a merge can't mix two people's versions.
  Future<T> storeChanges(
    DatabaseSession session, {
    required Transaction transaction,
    T? since,
    Set<String> together = const {},
  }) async {
    final original = since ?? await session.db.findById<T>(id!, transaction: transaction);
    final old = original == null ? const <String, String>{} : _encoded(original);
    final now = _encoded(this);
    // The sync engine keeps the id and the space itself.
    const kept = {"id", "spaceId"};
    final columns = table.managedColumns.where((column) => !kept.contains(column.columnName)).toList();
    final changed = {
      for (final Column(:columnName) in columns)
        if (old[columnName] != now[columnName]) columnName,
    };
    if (changed.isEmpty) return this;
    if (changed.any(together.contains)) changed.addAll(together);
    return session.db.updateRow<T>(
      this,
      columns: columns.where((column) => changed.contains(column.columnName)).toList(),
      transaction: transaction,
    );
  }

  /// Whether [other] would store the same values, apart from the columns in [except].
  bool sameValuesAs(T other, {Set<String> except = const {}}) {
    final (mine, theirs) = (_encoded(this), _encoded(other));
    return {
      ...mine.keys,
      ...theirs.keys,
    }.difference({"id", "spaceId", ...except}).every((column) => mine[column] == theirs[column]);
  }

  /// Applies [change] to this row as it is stored now, not as the screen last saw it: for a tick, an undo or another
  /// single step, where this copy may be older than the last tap. Null when the row is gone; [change] returning the row
  /// it got stores nothing.
  Future<T?> changeStored(
    DatabaseSession session,
    T Function(T stored) change, {
    required Transaction transaction,
  }) async {
    final stored = await session.db.findById<T>(id!, transaction: transaction);
    return stored == null ? null : change(stored).storeChanges(session, since: stored, transaction: transaction);
  }
}

/// The row's columns that have a value, encoded so they can be compared.
Map<String, String> _encoded(TableRow<UuidValue?> row) => {
  for (final MapEntry(:key, :value) in (row.toJsonForDatabase() as Map<String, dynamic>).entries)
    if (value != null) key: jsonEncode(value),
};
