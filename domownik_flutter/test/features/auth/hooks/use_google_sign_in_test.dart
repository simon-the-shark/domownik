import "dart:async";

import "package:domownik/core/browser_sign_in.dart";
import "package:domownik/features/auth/hooks/use_google_sign_in.dart";
import "package:domownik/models/browser_page.dart";
import "package:flutter/foundation.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

class _FakeBrowser extends BrowserSignIn {
  final answer = Completer<BrowserSignInCode?>();

  @override
  Future<BrowserSignInCode?> signIn({required BrowserPage page}) => answer.future;

  @override
  void cancel() {
    if (!answer.isCompleted) answer.complete();
  }
}

void main() {
  testWidgets("on a computer the wait for the browser can be given up without an error", (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    late GoogleSignInAction google;
    await pumpApp(
      tester,
      HookConsumer(
        builder: (context, ref, _) {
          google = useGoogleSignIn(ref);
          return const SizedBox();
        },
      ),
      overrides: [...widgetTestOverrides(signedIn: false), browserSignInProvider.overrideWith((ref) => _FakeBrowser())],
    );
    expect(google.cancel, isNull);

    unawaited(google.signIn("http://localhost:8080/"));
    await tester.pump();
    await tester.pump();
    expect(google.busy, isTrue);

    google.cancel!();
    await tester.pump();
    await tester.pump();
    expect((google.busy, google.error, google.cancel), (false, null, null));
    debugDefaultTargetPlatformOverride = null;
  });
}
