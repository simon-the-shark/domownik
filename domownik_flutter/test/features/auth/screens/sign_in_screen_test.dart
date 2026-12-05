import "package:domownik/features/auth/auth.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/widgets/app_text_field.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("asks for the e-mail first", (tester) async {
    await pumpApp(tester, const SignInScreen(), overrides: widgetTestOverrides(signedIn: false));

    spot<AppTextField>().spotText(t.auth.emailLabel).existsOnce();
    spotText(t.auth.sendCode).existsOnce();
  });
}
