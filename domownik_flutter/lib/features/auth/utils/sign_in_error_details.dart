import "package:google_sign_in/google_sign_in.dart";

/// What went wrong with a sign-in, short enough to show under the button: Google's own code and description
/// (e.g. `canceled: [16] Account reauth failed.` when the OAuth client doesn't match the app's signing key),
/// or the error as it reads otherwise. Neither carries the account's e-mail or a token.
String signInErrorDetails(Object error) => switch (error) {
  GoogleSignInException(:final code, :final description) =>
    description == null || description.isEmpty ? code.name : "${code.name}: $description",
  _ => error.toString(),
};
