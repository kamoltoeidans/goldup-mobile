/// App-wide constants used throughout the Gold Tracker application.
///
/// Centralizing constants here makes it easy to update values
/// (e.g., API URLs, conversion rates) in one place.
library;

/// Gold conversion constants
class GoldConstants {
  /// Grams per troy ounce (standard for gold trading)
  /// 1 troy oz = 31.1035 grams
  static const double gramsPerTroyOz = 31.1035;

  /// Thai Baht Gold unit in grams
  /// 1 Baht Gold = 15.244 grams (Thai standard)
  static const double gramsPerBahtGold = 15.244;
  static const double purityThaiGold = 0.965;
}

/// Default USD/THB rate when exchange rate API is not yet integrated
const double defaultUsdToThbRate = 35.75;



/// API endpoints - replace with real endpoints when backend is ready
class ApiEndpoints {
  /// Base URL for gold price API
  /// TODO: Replace with production URL when backend is integrated
  static const String baseUrl = 'https://api.example.com';

  /// Gold price endpoint (XAU/USD per troy oz)
  static const String goldPrice = '/v1/gold/price';

  /// Exchange rate endpoint (USD/THB)
  static const String usdToThb = '/v1/exchange/usd-thb';
}

/// Currency/exchange rate API URLs
class CurrencyApiUrls {
  /// ExchangeRate-API Open Access - free, no key
  /// Response: { "result": "success", "rates": { "THB": number } }
  static const String usdToThb =
      'https://open.er-api.com/v6/latest/USD';
}

/// Gold price API URLs - switch here to change provider
///
/// Current: Gold API (api.gold-api.com) - spot XAU/USD per troy oz only
class GoldApiUrls {
  /// Gold API - returns latest spot XAU/USD per troy ounce
  /// No API key, no rate limits, JSON object with "price" field
  static const String spotGoldUsd =
      'https://api.gold-api.com/price/XAU';
}
