import "package:serverpod/serverpod.dart";

/// Enable Banking (open banking, read-only account information) for the households on a test list. Configured in
/// `config/passwords.yaml`; without the keys or with an empty list the feature is off and the app hides it.
///
/// In Enable Banking's free "restricted production" mode the application only reads accounts its owner linked in
/// the Enable Banking control panel, which is why the feature is limited to [spaceIds].
class BankConfig {
  const BankConfig({
    required this.applicationId,
    required this.privateKeyPem,
    required this.redirectUrl,
    required this.spaceIds,
  });

  /// The application id from the Enable Banking control panel (the JWT's `kid`).
  final String applicationId;

  /// The application's RSA private key (PEM). Signs the API tokens; never leaves the server, never logged.
  final String privateKeyPem;

  /// Where the bank sends the person back: `https://<server>/bank/callback`, registered with the application.
  final Uri redirectUrl;

  /// Households (offline-sync space ids) that may use bank sync.
  final Set<String> spaceIds;

  bool isAllowed(UuidValue space) => spaceIds.contains(space.uuid.toLowerCase());

  /// Null when bank sync is not configured.
  static BankConfig? fromPasswords(Serverpod pod) => parse(
    applicationId: pod.getPassword("enableBankingAppId"),
    privateKeyPem: pod.getPassword("enableBankingPrivateKey"),
    redirectUrl: pod.getPassword("enableBankingRedirectUrl"),
    spaceIds: pod.getPassword("bankSyncSpaceIds"),
  );

  static BankConfig? parse({
    required String? applicationId,
    required String? privateKeyPem,
    required String? redirectUrl,
    required String? spaceIds,
  }) {
    final id = applicationId?.trim() ?? "";
    final key = privateKeyPem?.trim() ?? "";
    final redirect = Uri.tryParse(redirectUrl?.trim() ?? "");
    if (id.isEmpty || !key.contains("PRIVATE KEY") || redirect == null || !redirect.hasScheme) return null;
    final spaces = {
      for (final part in (spaceIds ?? "").split(RegExp(r"[\s,]+")))
        if (part.trim().isNotEmpty) part.trim().toLowerCase(),
    };
    if (spaces.isEmpty) return null;
    return BankConfig(applicationId: id, privateKeyPem: key, redirectUrl: redirect, spaceIds: spaces);
  }
}
