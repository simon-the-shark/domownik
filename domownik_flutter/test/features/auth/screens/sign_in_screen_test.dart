import "package:domownik/features/auth/auth.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/widgets/app_text_field.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("asks for the server address and offers only Google", (tester) async {
    await pumpApp(tester, const SignInScreen(), overrides: widgetTestOverrides(signedIn: false));

    spot<AppTextField>().spotText(t.auth.serverLabel).existsOnce();
    spotText(t.auth.google).existsOnce();
  });
}
