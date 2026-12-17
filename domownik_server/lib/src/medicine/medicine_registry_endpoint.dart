import "package:serverpod/serverpod.dart";

import "../generated/protocol.dart";
import "medicine_registry.dart";

/// Looks up a medicine by the barcode on its box in the Polish register of medicinal products. Only the code leaves
/// the phone, never who takes the medicine.
class MedicineRegistryEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// The package with this GTIN (EAN-13 or GTIN-14), or null when the register has none. Throws [WebFetchException]
  /// unreachable while the register cannot be downloaded.
  Future<MedicinePack?> lookup(Session session, String gtin) async {
    try {
      return await MedicineRegistry.instance.find(gtin);
    } on WebFetchException {
      session.log("The register of medicinal products is unreachable", level: LogLevel.warning);
      rethrow;
    }
  }
}
