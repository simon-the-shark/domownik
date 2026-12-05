import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/household_provider.dart";
import "../utils/deadline_rules.dart";

part "deadlines_repository.g.dart";

/// Writes to the deadline safe. Reading goes through the shared `activeDeadlinesProvider`.
@riverpod
class DeadlinesRepository extends _$DeadlinesRepository {
  @override
  void build() {}

  /// Inserts a new deadline (no id) or updates an existing one.
  Future<void> save(Deadline deadline) => writeInHousehold(
    ref,
    (session, transaction) => deadline.id == null
        ? Deadline.db.insertRow(session, deadline.copyWith(createdAt: clock.now().toUtc()), transaction: transaction)
        : Deadline.db.updateRow(session, deadline, transaction: transaction),
  );

  /// Marks it dealt with; a repeating one gets its next occurrence, which is returned.
  Future<Deadline?> markDone(Deadline deadline) => writeInHousehold(ref, (session, transaction) async {
    final now = clock.now().toUtc();
    await Deadline.db.updateRow(session, deadline.copyWith(doneAt: now), transaction: transaction);
    final next = nextDeadline(deadline.dueOn, deadline.repeat);
    if (next == null) return null;
    return Deadline.db.insertRow(
      session,
      deadline.copyWith(id: null, dueOn: next, doneAt: null, createdAt: now),
      transaction: transaction,
    );
  });

  /// Takes back [markDone]: reopens it and removes the next occurrence it created.
  Future<void> undoDone(Deadline deadline, Deadline? next) => writeInHousehold(ref, (session, transaction) async {
    await Deadline.db.updateRow(session, deadline.copyWith(doneAt: null), transaction: transaction);
    if (next != null) await Deadline.db.deleteRow(session, next, transaction: transaction);
  });

  Future<void> delete(Deadline deadline) => writeInHousehold(
    ref,
    (session, transaction) => Deadline.db.deleteRow(session, deadline, transaction: transaction),
  );

  Future<void> restore(Deadline deadline) => writeInHousehold(
    ref,
    (session, transaction) => Deadline.db.insertRow(session, deadline.copyWith(id: null), transaction: transaction),
  );
}
