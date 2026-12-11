import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../models/package_license.dart";

/// Placeholder rows shimmered while the licenses load.
final licensesFixture = [
  for (final name in ["flutter", "riverpod", "serverpod", "freezed", "go_router", "slang", "talker", "dio"])
    PackageLicense(name: name, texts: const IListConst(["license"])),
].lock;
