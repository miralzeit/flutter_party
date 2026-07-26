/// Currency conversion for display.
///
/// Every price the platform stores — vendor base prices, service and package
/// prices, the marketplace catalog — is denominated in Israeli Shekels. That
/// is the base currency; picking a different one in Settings changes how those
/// stored numbers are *shown*, never what is stored.
///
/// [shekelsPerUnit] says how many shekels one unit of each currency buys, so
/// leaving the base is a division and returning to it is a multiplication.
/// Rates are approximate and hand-maintained; swapping this map for a live FX
/// feed is the only change needed to make them live.
library;

const String baseCurrencyCode = 'ILS';

const Map<String, double> shekelsPerUnit = {
  'ILS': 1.00,
  'USD': 3.05,
  'JOD': 4.31,
  'EUR': 3.47,
};

/// Shekels per unit of [currencyCode], or 1.0 for a currency we have no rate
/// for — an unknown currency shows the base amount unconverted rather than
/// silently scaling it by a wrong factor.
double shekelRateFor(String currencyCode) =>
    shekelsPerUnit[currencyCode.trim().toUpperCase()] ?? 1.0;

/// Base-currency [shekels] expressed in [currencyCode], for display.
double fromShekels(num shekels, String currencyCode) =>
    shekels / shekelRateFor(currencyCode);

/// An [amount] a vendor typed in [currencyCode], converted back to the base
/// currency for storage.
double toShekels(num amount, String currencyCode) =>
    amount * shekelRateFor(currencyCode);

/// Renders a stored base-currency amount as the plain number to seed a price
/// input with — converted, trimmed to at most two decimals, and with a bare
/// ".0" dropped so a round price stays round in the field.
String priceFieldText(double? shekels, String currencyCode) {
  if (shekels == null) return '';
  final converted = (fromShekels(shekels, currencyCode) * 100).round() / 100;
  return converted == converted.roundToDouble()
      ? converted.toStringAsFixed(0)
      : converted.toString();
}
