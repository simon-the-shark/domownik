import "package:domownik/providers/member_photo_provider.dart";
import "package:domownik/widgets/member_avatar.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../testing/fake_household.dart";
import "../testing/png_photo.dart";
import "../testing/pump_app.dart";

void main() {
  testWidgets("shows the photo of the one who has it and the initial of the other", (tester) async {
    final household = fixtureHouseholdState();
    final [me, partner] = household.members.toList();
    final photo = (await tester.runAsync(() => pngPhoto(60, 40)))!;
    await pumpApp(
      tester,
      Row(
        children: [
          MemberAvatar(member: me),
          MemberAvatar(member: partner),
        ],
      ),
      overrides: [
        ...widgetTestOverrides(),
        memberPhotoProvider(me.id!).overrideWith((ref) => Future.syncValue(photo.bytes)),
        memberPhotoProvider(partner.id!).overrideWith((ref) => Future.syncValue(null)),
      ],
    );
    await tester.runAsync(
      () => precacheImage(tester.widget<Image>(find.byType(Image)).image, tester.element(find.byType(Image))),
    );
    await tester.pumpAndSettle();

    spot<Image>().existsOnce();
    spotText("S").doesNotExist();
    spotText("O").existsOnce();
  });
}
