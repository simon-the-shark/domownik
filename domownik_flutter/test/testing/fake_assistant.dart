import "dart:async";
import "dart:typed_data";

import "package:domownik/core/assistant.dart";
import "package:domownik/core/photo_taker.dart";
import "package:domownik/models/pending_attachment.dart";
import "package:domownik_client/domownik_client.dart";

/// The assistant without a server: `answer` gives the reading of a photo (or the packing rules), throws, or returns
/// a future to hold the answer back.
class FakeAssistant implements Assistant {
  FakeAssistant(this.answer);

  FutureOr<Object?> Function() answer;

  /// Photos sent, in order.
  final photos = <PendingAttachment>[];

  /// The packing rules and the requests sent.
  final rules = <List<ListedRule>>[];
  final requests = <String>[];

  /// The requests sent before each of [requests].
  final earlier = <List<String>>[];

  /// The names sent with each document.
  final people = <List<String>>[];

  Future<T> _read<T>(PendingAttachment photo) async {
    photos.add(photo);
    return await answer() as T;
  }

  @override
  Future<PhotoKind?> photoKind(PendingAttachment photo) => _read(photo);

  @override
  Future<ReceiptReading> receipt(PendingAttachment photo) => _read(photo);

  @override
  Future<MedicineBoxReading> medicineBox(PendingAttachment photo) => _read(photo);

  @override
  Future<DocumentReading> document(PendingAttachment photo, {required List<String> people}) {
    this.people.add(people);
    return _read(photo);
  }

  @override
  Future<RecipeReading> recipe(PendingAttachment photo) => _read(photo);

  @override
  Future<RulesAnswer> packingRules({
    required String request,
    required List<ListedRule> rules,
    required List<String> tags,
    required List<RuleProposal> previous,
    required List<String> earlier,
  }) async {
    requests.add(request);
    this.earlier.add(earlier);
    this.rules.add(rules);
    final reply = await answer();
    return reply! as RulesAnswer;
  }
}

/// A camera that always takes the same photo.
class FakePhotoTaker extends PhotoTaker {
  FakePhotoTaker([this.fileName = "photo.jpg"]);

  final String fileName;

  @override
  bool get isSupported => true;

  @override
  Future<PendingAttachment?> take({double maxSide = 0}) async => fakePhoto(fileName);

  @override
  Future<PendingAttachment?> choose({double maxSide = 0}) async => fakePhoto(fileName);
}

PendingAttachment fakePhoto(String fileName) =>
    PendingAttachment(fileName: fileName, mimeType: "image/jpeg", bytes: Uint8List(1));
