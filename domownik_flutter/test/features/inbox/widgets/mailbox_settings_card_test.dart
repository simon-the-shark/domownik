import "package:domownik/config/inbox_config.dart";
import "package:domownik/features/inbox/inbox.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/inbox_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  Future<void> pump(WidgetTester tester, {required List<String> trusted}) async {
    await pumpApp(
      tester,
      const SingleChildScrollView(child: MailboxSettingsCard()),
      overrides: [
        ...widgetTestOverrides(),
        mailboxProvider.overrideWith(
          (ref) => Future.syncValue(
            MailboxInfo(address: "dom+ab12@example.com", ownAddresses: ["ania@example.com"], trustedSenders: trusted),
          ),
        ),
      ],
    );
    await tester.pump();
  }

  testWidgets("shows which addresses get in without being added", (tester) async {
    await pump(tester, trusted: []);
    spotText(t.inbox.own.hint).existsOnce();
    spotText("ania@example.com").existsOnce();
    spotText(t.inbox.trusted.add).existsOnce();
  });

  testWidgets("with a full list says so instead of taking one more", (tester) async {
    await pump(tester, trusted: [for (var i = 0; i < InboxConfig.maxTrustedSenders; i++) "@firma$i.pl"]);
    spotText(t.inbox.trusted.full(n: InboxConfig.maxTrustedSenders)).existsOnce();
    spotText(t.inbox.trusted.add).doesNotExist();
  });
}
