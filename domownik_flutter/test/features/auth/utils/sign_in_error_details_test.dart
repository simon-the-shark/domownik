import "package:domownik/features/auth/utils/sign_in_error_details.dart";
import "package:flutter_test/flutter_test.dart";
import "package:google_sign_in/google_sign_in.dart";

void main() {
  test("shows Google's code and description", () {
    const error = GoogleSignInException(
      code: GoogleSignInExceptionCode.canceled,
      description: "[16] Account reauth failed.",
    );
    expect(signInErrorDetails(error), "canceled: [16] Account reauth failed.");
  });

  test("shows only the code without a description", () {
    const error = GoogleSignInException(code: GoogleSignInExceptionCode.clientConfigurationError);
    expect(signInErrorDetails(error), "clientConfigurationError");
  });

  test("falls back to the error's text", () {
    expect(signInErrorDetails(const FormatException("bad")), "FormatException: bad");
  });
}
