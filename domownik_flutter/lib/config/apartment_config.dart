/// The apartment module: data of the housing community from ToMojDom (see `domownik_server/lib/src/apartment/`).
abstract class ApartmentConfig {
  /// Where resolutions are voted on and notices read in full.
  static const portalUrl = "https://tomojdom.pl/app/";

  /// Shared preferences key: notices that came before this moment (ms since epoch, UTC) were already announced on
  /// this phone.
  static const noticesSeenKey = "apartment.noticesSeenAt";

  /// Highest ToMojDom user number (the portal keeps it in a 32-bit int).
  static const maxUserNumber = 2147483647;

  /// Notices this many days old still count as news on the Today card.
  static const newsDays = 14;

  /// More new notices than this at once come as one summary instead of one notification each.
  static const maxSingleAlerts = 3;
}
