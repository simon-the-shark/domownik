import "dart:io";

import "package:clock/clock.dart";
import "package:domownik/core/local_database.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("nothing of a deleted account stays on the phone, and the next one can start", () async {
    final dir = await Directory.systemTemp.createTemp("domownik_test_");
    addTearDown(() => dir.delete(recursive: true));
    final path = "${dir.path}/test.db";
    final client = Client("http://localhost:0/");
    addTearDown(client.close);
    Note note(String title) =>
        Note(title: title, body: "", updatedAt: clock.now().toUtc(), createdAt: clock.now().toUtc());
    bool inFiles(String text) =>
        dir.listSync().whereType<File>().any((file) => String.fromCharCodes(file.readAsBytesSync()).contains(text));

    final mine = await client.createSyncSession(path, persistentUserId: const Uuid().v7obj());
    await Note.db.insertRow(mine, note("PIN-do-sejfu"));
    // The app's session may still be closing.
    final raw = await client.createSession(path);
    await eraseTables(raw);
    await raw.close();
    await mine.close();
    expect(inFiles("PIN-do-sejfu"), isFalse);

    final next = await client.createSyncSession(path, isDebugMode: true, persistentUserId: const Uuid().v7obj());
    addTearDown(next.close);
    expect(await Note.db.count(next), 0);
    await Note.db.insertRow(next, note("Nowa"));
    expect((await Note.db.find(next)).single.title, "Nowa");
  });
}
