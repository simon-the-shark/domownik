import "package:domownik_client/domownik_client.dart";
import "package:serverpod_database/serverpod_database.dart";

/// The household this phone works with: the oldest one it has, or null before onboarding.
///
/// Read directly from the database: a stream provider without listeners is paused in Riverpod 3.
Future<Household?> currentHousehold(DatabaseSession session, {Transaction? transaction}) =>
    Household.db.findFirstRow(session, orderBy: (t) => t.createdAt, transaction: transaction);
