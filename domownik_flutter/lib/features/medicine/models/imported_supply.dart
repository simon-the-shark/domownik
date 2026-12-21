/// A purchase read from an order line: `externalRef` keeps it from being imported twice.
typedef ImportedPurchase = ({String externalRef, DateTime purchasedOn, int? units, int coverageDays});

/// A diabetes supply to add from order lines that match none of the existing ones, with what the orders tell about
/// it: wear time, pieces left and when the next purchase is due. `purchases` are the order lines it was bought in.
typedef SupplySetup = ({
  String name,
  int? wearDays,
  int? stock,
  DateTime? nextPurchaseOn,
  List<ImportedPurchase> purchases,
});
