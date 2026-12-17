/// The sign-in step after which the flow ended signed out without an error of its own.
enum SignInStep {
  /// Google returned the account without an ID token.
  idToken,

  /// Every step passed but no session was saved.
  session,
}

/// Google sign-in ended without signing in and without an error anyone reported. Shown instead of nothing.
class SignInNotFinishedException implements Exception {
  const SignInNotFinishedException(this.step);

  final SignInStep step;

  @override
  String toString() => "Google sign-in ended without signing in (${step.name})";
}
