/// The Google flow ended without signing in and without an error anyone reported: the Serverpod controller
/// treats some of Google's failures as if the person closed the dialog. Shown instead of nothing.
class SignInNotFinishedException implements Exception {
  const SignInNotFinishedException();

  @override
  String toString() => "Google sign-in ended without signing in";
}
