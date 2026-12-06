import "dart:io";

import "package:serverpod_auth_idp_server/core.dart";
import "package:serverpod_auth_idp_server/providers/email.dart";
import "package:serverpod_auth_idp_server/providers/google.dart";

import "src/attachments/attachment_storage.dart";
import "src/cache_busting.dart";
import "src/generated/serverpod.dart";
import "src/inbox/inbox_poller.dart";
import "src/inbox/mail_config.dart";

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
      // Configure the email identity provider for email/password authentication.
      // The default setup works with Serverpod Cloud without configuration. In
      // development the verification codes are logged to the console, and in
      // staging and production they are sent through the Serverpod Cloud email
      // service. If you want to use a custom provider for sending emails, use
      // `EmailIdpConfigFromPasswords`.
      ServerpodCloudEmailIdpConfig(appDisplayName: "Domownik"),
      // Google is optional: without `googleClientSecret` in passwords.yaml the server still starts
      // and the app keeps the e-mail code. See config/passwords.example.yaml.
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

  // Household e-mail: polls the IMAP mailbox when `inboxImapHost` and its login are in passwords.yaml.
  // Only the monolith (or a single maintenance-free instance) reads mail, so a message is delivered once.
  final mailConfig = MailConfig.fromPasswords(pod);
  if (mailConfig != null && pod.config.role.name == "monolith") InboxPoller(pod, mailConfig).start();
}
