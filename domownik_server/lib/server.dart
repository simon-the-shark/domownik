import "dart:async";
import "dart:io";

import "package:serverpod_auth_idp_server/core.dart";
import "package:serverpod_auth_idp_server/providers/google.dart";

import "src/ai/assistant_endpoint.dart";
import "src/ai/gemini.dart";
import "src/apartment/apartment_poller.dart";
import "src/attachments/attachment_storage.dart";
import "src/cache_busting.dart";
import "src/core/poller.dart";
import "src/generated/serverpod.dart";
import "src/household/departed_members.dart";
import "src/household/founding_policy.dart";
import "src/household/household_endpoint.dart";
import "src/inbox/inbox_poller.dart";
import "src/inbox/mail_config.dart";
import "src/medicine/medicine_registry.dart";

/// Starts the server.
Future<void> run(List<String> args) async {
  final pod = Serverpod(args);
  _initializeAuth(pod);
  _addWebRoutes(pod);

  // Attachments go to S3 when a bucket is configured (see addAttachmentStorage).
  await addAttachmentStorage(pod);

  // Gemini reads photos for the app's forms and checks the household e-mail. Off without `geminiApiKey` in
  // passwords.yaml (or SERVERPOD_PASSWORD_geminiApiKey). Set before the server takes calls, so none finds it missing.
  AssistantEndpoint.model = Gemini.fromPasswords(pod.getPassword);

  // Without `householdFounders` only the first household is founded freely; everyone else needs an invitation.
  HouseholdEndpoint.founding = FoundingPolicy.parse(pod.getPassword("householdFounders"));

  await pod.start();

  // The register of medicinal products (barcode lookups): downloaded now, so the first scan does not wait for it.
  MedicineRegistry.instance
    ..onFailure = ((error, stackTrace) =>
        unawaited(logFailure(pod, "The register of medicinal products: download", error, stackTrace)))
    ..preload();

  // Only the monolith (or a single maintenance-free instance) works in the background, so nothing is done twice.
  if (pod.config.role.name == "monolith") _startBackgroundWork(pod);
}

/// Google is the only way to sign in. Without `googleClientSecret` in passwords.yaml (or the
/// SERVERPOD_PASSWORD_googleClientSecret variable) the server starts, but nobody can sign in. See
/// config/passwords.example.yaml.
void _initializeAuth(Serverpod pod) => pod.initializeAuthServices(
  tokenManagerBuilders: [JwtConfigFromPasswords()],
  identityProviderBuilders: [if (pod.getPassword("googleClientSecret") != null) GoogleIdpConfigFromPasswords()],
);

/// The files of web/static under /web, and the Flutter web app under / (or a page that says how to build it).
void _addWebRoutes(Serverpod pod) {
  pod.webServer.addRoute(StaticRoute.withCacheBusting(cacheBustingConfig), cacheBustingConfig.mountPrefix);
  final app = Directory(Uri(path: "web/app").toFilePath());
  if (app.existsSync()) {
    // Built without WASM, so without its headers.
    pod.webServer.addRoute(FlutterRoute(app, enableWasmHeaders: false));
    return;
  }
  final buildPage = StaticRoute.file(File(Uri(path: "web/pages/build_flutter_app.html").toFilePath()));
  pod.webServer
    ..addMiddleware(FallbackMiddleware(fallback: buildPage, on: (response) => response.statusCode == 404).call, "/")
    ..addRoute(buildPage, "/**");
}

void _startBackgroundWork(Serverpod pod) {
  // People who left a household before the app kept track of it: marked now that the migrations are in.
  unawaited(runLogged(pod, "Household: looking for departed members", markAllDeparted));

  // Household e-mail: polls the IMAP mailbox when `inboxImapHost` and its login are in passwords.yaml.
  final mailConfig = MailConfig.fromPasswords(pod);
  if (mailConfig != null) InboxPoller(pod, mailConfig, ai: AssistantEndpoint.model).start();

  // ToMojDom (the property manager's residents' portal): keeps the households' tokens alive and syncs their data.
  ApartmentPoller(pod).start();
}
