import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

/// Fake content for the loading skeleton.
final medicineScreenFixture = [
  Medicine(
    name: "Sensory do glukometru",
    kind: MedicineKind.diabetes,
    quantity: "2 sztuki",
    location: "szafka",
    expiresOn: DateTime.utc(2027, 3),
    createdAt: DateTime.utc(2026),
  ),
  Medicine(
    name: "Insulina, peny",
    kind: MedicineKind.diabetes,
    quantity: "3 peny",
    location: "lodówka",
    expiresOn: DateTime.utc(2027, 3),
    createdAt: DateTime.utc(2026),
  ),
  Medicine(
    name: "Paracetamol",
    kind: MedicineKind.medicine,
    strength: "500 mg",
    quantity: "1 opakowanie",
    location: "łazienka",
    expiresOn: DateTime.utc(2027, 8),
    createdAt: DateTime.utc(2026),
  ),
].lock;
