import "dart:async";
import "dart:io";

import "package:serverpod_auth_idp_server/core.dart";
import "package:serverpod_auth_idp_server/providers/google.dart";

import "src/apartment/apartment_poller.dart";
import "src/attachments/attachment_storage.dart";
import "src/bank/bank_callback_route.dart";
import "src/bank/bank_config.dart";
import "src/bank/bank_poller.dart";
import "src/bank/bank_service.dart";
import "src/cache_busting.dart";
import "src/generated/serverpod.dart";
import "src/inbox/inbox_poller.dart";
import "src/inbox/mail_config.dart";
import "src/medicine/medicine_registry.dart";

/// The starting point of the Serverpod server.
Future<void> run(List<String> args) async {
  // Initialize Serverpod. The generated Serverpod class is already connected
  // with your project's generated code.
  final pod = Serverpod(args);

  // Initialize authentication services for the server.
  // Token managers will be used to validate and issue authentication keys,
  // and the identity providers will be the authentication options available for users.
  pod.initializeAuthServices(
    tokenManagerBuilders: [
      // Use JWT for authentication keys towards the server.
      JwtConfigFromPasswords(),
    ],
    identityProviderBuilders: [
      // Google is the only way to sign in. Without `googleClientSecret` in passwords.yaml (or the
      // SERVERPOD_PASSWORD_googleClientSecret variable) the server starts, but nobody can sign in.
      // See config/passwords.example.yaml.
      if (pod.getPassword("googleClientSecret") != null) GoogleIdpConfigFromPasswords(),
    ],
  );

  // Bank sync (Enable Banking): the bank sends the person back here after the consent. Only when configured in
  // passwords.yaml; see config/passwords.example.yaml.
  final bankConfig = BankConfig.fromPasswords(pod);
  if (bankConfig != null) pod.webServer.addRoute(bankCallbackRoute(bankConfig), bankConfig.redirectUrl.path);

  // Serve all files in the web/static relative directory under /web.
  // These are used by the default web page.
  pod.webServer.addRoute(StaticRoute.withCacheBusting(cacheBustingConfig), cacheBustingConfig.mountPrefix);

  // Checks if the flutter web app has been built and serves it if it has.
  final appDir = Directory(Uri(path: "web/app").toFilePath());
  if (appDir.existsSync()) {
    // Serve the flutter web app under /.
    pod.webServer.addRoute(
      FlutterRoute(
        appDir,
        // If building the Flutter app with WASM, set the below parameter to
        // true and add the --wasm flag to the flutter build command.
        enableWasmHeaders: false,
      ),
    );
  } else {
    // If the flutter web app has not been built, serve the build app page.
    final defaultRoute = StaticRoute.file(File(Uri(path: "web/pages/build_flutter_app.html").toFilePath()));

    pod.webServer.addMiddleware(
      FallbackMiddleware(fallback: defaultRoute, on: (response) => response.statusCode == 404).call,
      "/",
    );

    pod.webServer.addRoute(defaultRoute, "/**");
  }

  // Cloud storage: attachments go to S3 when a bucket is configured (see addAttachmentStorage).
  await addAttachmentStorage(pod);

  // Start the server.
  await pod.start();

  // Household e-mail: polls the IMAP mailbox when `inboxImapHost` and its login are in passwords.yaml.
  // Only the monolith (or a single maintenance-free instance) reads mail, so a message is delivered once.
  final mailConfig = MailConfig.fromPasswords(pod);
  if (mailConfig != null && pod.config.role.name == "monolith") InboxPoller(pod, mailConfig).start();

  // ToMojDom (the property manager's residents' portal): keeps the households' tokens alive and syncs their data.
  if (pod.config.role.name == "monolith") ApartmentPoller(pod).start();

  // Bank sync: reads the test households' accounts every few hours and delivers payments to "Do przejrzenia".
  if (bankConfig != null && pod.config.role.name == "monolith") BankPoller(pod, BankService(bankConfig)).start();

  // The register of medicinal products (barcode lookups): downloaded now, so the first scan does not wait for it.
  unawaited(MedicineRegistry.instance.packs().then((_) {}, onError: (_) {}));
}
