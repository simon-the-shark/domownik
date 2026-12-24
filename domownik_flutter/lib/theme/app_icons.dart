import "package:flutter/widgets.dart";

/// Phosphor icons used by the app. Glyphs come from the `phosphor_flutter` fonts; its Dart classes extend
/// `IconData`, which is final since Flutter 3.50, so we declare the code points here instead of importing them.
/// Regular weight everywhere, fill only for the active tab (docs/design/design-system.md → Ikony).
abstract class AppIcons {
  static const chartBar = IconData(0xe150, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const bellRinging = IconData(0xe5e8, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const paperclip = IconData(0xe39a, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const house = IconData(0xe2c2, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const basket = IconData(0xe964, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const calendarBlank = IconData(0xe10a, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const receipt = IconData(0xe3ec, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const dotsThree = IconData(0xe1fe, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const dotsThreeCircle = IconData(
    0xe200,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const shieldCheck = IconData(0xe40c, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const firstAidKit = IconData(0xe570, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const drop = IconData(0xe210, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const target = IconData(0xe47c, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const cookingPot = IconData(0xe764, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const camera = IconData(0xe10e, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const storefront = IconData(0xe470, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const cloudCheck = IconData(0xe1b0, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const cloudSlash = IconData(0xe1b6, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const check = IconData(0xe182, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const caretRight = IconData(0xe13a, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const caretLeft = IconData(0xe138, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const caretDown = IconData(0xe136, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const caretUp = IconData(0xe13c, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const plus = IconData(0xe3d4, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const minus = IconData(0xe32a, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const x = IconData(0xe4f6, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const trash = IconData(0xe4a6, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const clock = IconData(0xe19a, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const pill = IconData(0xe700, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const warning = IconData(0xe4e0, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const magnifyingGlass = IconData(
    0xe30c,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const gear = IconData(0xe270, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const users = IconData(0xe4d6, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const user = IconData(0xe4c2, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const userMinus = IconData(0xe4ce, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const bell = IconData(0xe0ce, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const pencilSimple = IconData(0xe3b4, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const dotsSixVertical = IconData(
    0xeae2,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const star = IconData(0xe46a, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const timer = IconData(0xe492, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const chefHat = IconData(0xed8e, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const listChecks = IconData(0xeadc, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const arrowRight = IconData(0xe06c, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const arrowLeft = IconData(0xe058, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const envelope = IconData(0xe214, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const fileText = IconData(0xe23a, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const car = IconData(0xe112, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const lightning = IconData(0xe2de, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const wallet = IconData(0xe68a, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const bank = IconData(0xe0b4, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const coins = IconData(0xe78e, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const calculator = IconData(0xe538, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const carrot = IconData(0xed38, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const tag = IconData(0xe478, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const notepad = IconData(0xe63e, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const pushPin = IconData(0xe3e2, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const link = IconData(0xe2e2, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const export = IconData(0xeaf0, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const downloadSimple = IconData(0xe20c, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const signOut = IconData(0xe42a, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const sun = IconData(0xe472, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const moon = IconData(0xe330, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const globe = IconData(0xe288, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const arrowCounterClockwise = IconData(
    0xe038,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const checkCircle = IconData(0xe184, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const circle = IconData(0xe18a, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const play = IconData(0xe3d0, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const pause = IconData(0xe39e, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const info = IconData(0xe2ce, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const sparkle = IconData(0xe6a2, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const calendarCheck = IconData(0xe712, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const calendarPlus = IconData(0xe714, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const mapPin = IconData(0xe316, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const heart = IconData(0xe2a8, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const umbrella = IconData(0xe684, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const wrench = IconData(0xe5d4, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const creditCard = IconData(0xe1d2, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const percent = IconData(0xe3b6, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const scales = IconData(0xe750, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const googleLogo = IconData(0xe292, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const qrCode = IconData(0xe3e6, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const barcode = IconData(0xe0b8, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const copy = IconData(0xe1ca, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const buildingApartment = IconData(
    0xe0fe,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const megaphone = IconData(0xe324, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const gavel = IconData(0xea32, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const shareNetwork = IconData(0xe408, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const list = IconData(0xe2f0, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const repeat = IconData(0xe3f6, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const paperPlaneTilt = IconData(0xe398, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const image = IconData(0xe2ca, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const cloudArrowUp = IconData(0xe1ae, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const handCoins = IconData(0xea8c, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const arrowsClockwise = IconData(
    0xe094,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const tray = IconData(0xe4aa, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const archive = IconData(0xe00c, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const arrowsOut = IconData(0xe0a2, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const at = IconData(0xe0ac, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const deviceTablet = IconData(0xe1e6, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const translate = IconData(0xe4a2, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const plugsConnected = IconData(0xeb5a, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const sliders = IconData(0xe432, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);

  static const suitcaseRolling = IconData(
    0xe9b0,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const cloudRain = IconData(0xe1b4, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const cloudSun = IconData(0xe540, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const snowflake = IconData(0xe5aa, fontFamily: _regular, fontPackage: _package, matchTextDirection: true);
  static const thermometerSimple = IconData(
    0xe5cc,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const houseFill = IconData(0xe2c2, fontFamily: _fill, fontPackage: _package, matchTextDirection: true);
  static const basketFill = IconData(0xe964, fontFamily: _fill, fontPackage: _package, matchTextDirection: true);
  static const calendarBlankFill = IconData(0xe10a, fontFamily: _fill, fontPackage: _package, matchTextDirection: true);
  static const receiptFill = IconData(0xe3ec, fontFamily: _fill, fontPackage: _package, matchTextDirection: true);
  static const dotsThreeCircleFill = IconData(
    0xe200,
    fontFamily: _fill,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const starFill = IconData(0xe46a, fontFamily: _fill, fontPackage: _package, matchTextDirection: true);
  static const pushPinFill = IconData(0xe3e2, fontFamily: _fill, fontPackage: _package, matchTextDirection: true);
  static const heartFill = IconData(0xe2a8, fontFamily: _fill, fontPackage: _package, matchTextDirection: true);
  static const checkCircleFill = IconData(0xe184, fontFamily: _fill, fontPackage: _package, matchTextDirection: true);

  static const _package = "phosphor_flutter";
  static const _regular = "PhosphorRegular";
  static const _fill = "PhosphorFill";
}
