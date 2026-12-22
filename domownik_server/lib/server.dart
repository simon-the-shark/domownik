import "dart:async";
import "dart:io";

import "package:serverpod_auth_idp_server/core.dart";
import "package:serverpod_auth_idp_server/providers/google.dart";

import "src/ai/assistant_endpoint.dart";
import "src/ai/gemini.dart";
import "src/apartment/apartment_poller.dart";
import "src/attachments/attachment_storage.dart";
import "src/cache_busting.dart";
import "src/generated/serverpod.dart";
import "src/household/departed_members.dart";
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

  // People who left a household before the app kept track of it: marked now that the migrations are in.
  if (pod.config.role.name == "monolith") unawaited(_markDeparted(pod));

  // Gemini reads photos for the app's forms and checks the household e-mail. Off without `geminiApiKey` in
  // passwords.yaml (or SERVERPOD_PASSWORD_geminiApiKey).
  AssistantEndpoint.model = Gemini.fromPasswords(pod.getPassword);

  // Household e-mail: polls the IMAP mailbox when `inboxImapHost` and its login are in passwords.yaml. With
  // `geminiApiKey` there too, Gemini checks what the rules read from each message.
  // Only the monolith (or a single maintenance-free instance) reads mail, so a message is delivered once.
  final mailConfig = MailConfig.fromPasswords(pod);
  if (mailConfig != null && pod.config.role.name == "monolith") {
    InboxPoller(pod, mailConfig, ai: AssistantEndpoint.model).start();
  }

  // ToMojDom (the property manager's residents' portal): keeps the households' tokens alive and syncs their data.
  if (pod.config.role.name == "monolith") ApartmentPoller(pod).start();

  // The register of medicinal products (barcode lookups): downloaded now, so the first scan does not wait for it.
  unawaited(MedicineRegistry.instance.packs().then((_) {}, onError: (_) {}));
}

Future<void> _markDeparted(Serverpod pod) async {
  Session? session;
  try {
    session = await pod.createSession(enableLogging: false);
    await markAllDeparted(session);
  } on Exception catch (error, stackTrace) {
    session?.log(
      "Household: looking for departed members failed",
      level: LogLevel.warning,
      exception: error,
      stackTrace: stackTrace,
    );
  } finally {
    await session?.close();
  }
}
