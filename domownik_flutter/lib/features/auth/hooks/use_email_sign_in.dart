import "package:flutter_hooks/flutter_hooks.dart";
import "package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart";

/// The passwordless e-mail sign-in flow (code by e-mail) of serverpod_auth_idp, owned by the widget.
/// Its text controllers belong to the controller, so this flow is not a reactive_forms form.
EmailOtpAuthController useEmailSignIn(ServerpodClientShared client) {
  final controller = useMemoized(() => EmailOtpAuthController(client: client));
  useEffect(() => controller.dispose, [controller]);
  useListenable(controller);
  return controller;
}
