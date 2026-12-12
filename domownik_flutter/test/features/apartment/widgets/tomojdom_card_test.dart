import "package:domownik/features/apartment/api/tomojdom_connection.dart";
import "package:domownik/features/apartment/widgets/tomojdom_card.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:spot/spot.dart";

import "../../../testing/pump_app.dart";

class _FakeConnection extends TomojdomConnection {
  _FakeConnection(this.status, this.connected);

  final ApartmentStatus status;
  final List<(int, String)> connected;

  @override
  Future<ApartmentStatus?> build() async => status;

  @override
  Future<void> connect(int userNumber, String password) async {
    connected.add((userNumber, password));
    state = AsyncData(_status());
  }
}

ApartmentStatus _status({ApartmentError? error}) => ApartmentStatus(
  connected: true,
  userNumber: 360069267,
  community: ApartmentCommunity(id: 7, name: "Bieńkowskiego 11-15"),
  communities: [ApartmentCommunity(id: 7, name: "Bieńkowskiego 11-15")],
  error: error,
);

void main() {
  testWidgets("an expired session asks for the password again, with the user number filled in", (tester) async {
    final connected = <(int, String)>[];
    final t = AppLocale.pl.translations.apartment.connection;
    await pumpApp(
      tester,
      const SingleChildScrollView(child: TomojdomCard()),
      overrides: [
        tomojdomConnectionProvider.overrideWith(
          () => _FakeConnection(_status(error: ApartmentError.sessionExpired), connected),
        ),
      ],
    );
    await tester.pumpAndSettle();
    spotText(t.syncNow).doesNotExist();
    spotText(t.errors.sessionExpired).existsOnce();
    spotText("360069267").existsOnce();

    await tester.enterText(find.byType(EditableText).last, "haslo");
    await act.tap(spotText(t.reconnect));
    await tester.pumpAndSettle();
    expect(connected, [(360069267, "haslo")]);
    spotText(t.syncNow).existsOnce();
  });

  testWidgets("a working connection shows the account and no form", (tester) async {
    final t = AppLocale.pl.translations.apartment.connection;
    await pumpApp(
      tester,
      const SingleChildScrollView(child: TomojdomCard()),
      overrides: [tomojdomConnectionProvider.overrideWith(() => _FakeConnection(_status(), []))],
    );
    await tester.pumpAndSettle();
    spotText(t.syncNow).existsOnce();
    spotText(t.reconnect).doesNotExist();
  });
}
