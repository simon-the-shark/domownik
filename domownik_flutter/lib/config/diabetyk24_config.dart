/// The Diabetyk24 order import (personal use, allowed by the shop). The shop has no API: the app signs in once in a
/// WebView and reads the account pages.
abstract class Diabetyk24Config {
  static const baseUrl = "https://diabetyk24.pl";

  /// The order history, newest first, [ordersPerPage] per page. The WebView opens it too: signed out, the shop shows
  /// the sign-in form and comes back here afterwards.
  static const ordersPath = "/account/orders-history";
  static const ordersPerPage = 10;

  /// How far back the orders are read for the supplies the household uses. The first check goes back page by page (at
  /// most [maxPages]); later ones stop at an order they already know, usually on the first page.
  static const historyDays = 365;
  static const maxPages = 12;

  /// The shop agreed to an automatic check about once a day.
  static const refreshInterval = Duration(days: 1);

  /// Orders older than this are not offered as purchases (the history goes back years).
  static const proposalWindowDays = 45;

  /// Prefix of `MedicinePurchase.externalRef` for imported orders: `diabetyk24:<order number>:<product>`.
  static const refPrefix = "diabetyk24";

  /// Secure storage key of the session cookies.
  static const cookiesKey = "diabetyk24.cookies";

  /// Secure storage key of the user who connected the shop: someone else signing in on this phone starts without it.
  static const ownerKey = "diabetyk24.owner";

  /// SharedPreferences keys: the last orders read, when they were read, and the order lines the person skipped.
  static const ordersKey = "diabetyk24.orders";
  static const checkedAtKey = "diabetyk24.checkedAt";
  static const dismissedKey = "diabetyk24.dismissed";

  /// SharedPreferences keys: whether the whole [historyDays] were read once, and the supplies added from the orders
  /// (one the person removed does not come back).
  static const historyReadKey = "diabetyk24.historyRead";
  static const addedKey = "diabetyk24.added";

  static const requestTimeout = Duration(seconds: 20);

  /// How often the sign-in WebView looks for the "Wyloguj się" link. The shop navigates with Turbo (no page load
  /// after signing in), so page-load events alone can miss it.
  static const signInCheckInterval = Duration(seconds: 2);

  /// Longest page text (the shop's messages, the sign-in form report) the sign-in WebView writes to the logs.
  static const logTextLength = 300;

  /// Height of the loading bar above the sign-in WebView.
  static const loadingBarHeight = 3.0;
}
