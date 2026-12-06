/// Foreign-currency expenses (converted to złoty at the NBP mid rate of the day).
abstract class CurrencyConfig {
  static const home = "PLN";

  /// Offered in the currency sheet, most used first. All are in NBP table A.
  static const foreign = ["EUR", "USD", "GBP", "CHF", "CZK", "NOK", "SEK", "DKK", "HUF", "JPY"];

  /// Decimal places shown for a rate ("4,2512").
  static const rateDigits = 4;
}
