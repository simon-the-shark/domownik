import "package:serverpod_auth_idp_server/providers/google.dart";

/// Google sign-in. Active once `googleClientSecret` is set in `config/passwords.yaml`
/// (see `GoogleIdpConfigFromPasswords` in `lib/server.dart`). Without that password the
/// endpoint exists but login fails, and the app hides the button.
class GoogleIdpEndpoint extends GoogleIdpBaseEndpoint {}
