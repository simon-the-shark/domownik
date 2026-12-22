import "dart:convert";

import "package:serverpod/serverpod.dart";

/// Writes only what changed in a row: the server's copy of the app's `utils/store_changes.dart`.
///
/// Sync merges field by field: the later write of each field wins. A plain `updateRow` writes every column, so it
/// stamps the fields the server didn't touch as new too, and what someone changed in them on a phone that hasn't
/// synced yet is lost. Use this for every update of a synced row; server-only tables don't need it.
extension StoreChangesX<T extends TableRow<UuidValue?>> on T {
  /// Stores the columns in which this row differs from [since], the row the change was made from.
  Future<T> storeChanges(Session session, {required T since, required Transaction transaction}) async {
    final changed = changedColumns(since);
    if (changed.isEmpty) return this;
    return session.db.updateRow<T>(
      this,
      columns: table.managedColumns.where((column) => changed.contains(column.columnName)).toList(),
      transaction: transaction,
    );
  }

  /// Names of the columns in which this row differs from [since], without the ones the sync engine keeps itself.
  Set<String> changedColumns(T since) {
    final old = _encoded(since);
    final now = _encoded(this);
    return {
      for (final Column(:columnName) in table.managedColumns)
        if (!_managedBySync.contains(columnName) && old[columnName] != now[columnName]) columnName,
    };
  }
}

const _managedBySync = {"id", "spaceId"};

/// The row's columns that have a value, encoded so they can be compared.
Map<String, String> _encoded(TableRow<UuidValue?> row) => {
  for (final MapEntry(:key, :value) in (row.toJsonForDatabase() as Map<String, dynamic>).entries)
    if (value != null) key: jsonEncode(value),
};
