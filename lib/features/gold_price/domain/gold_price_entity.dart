/// Domain entity representing gold price data.
///
/// Entities are pure Dart classes with no framework dependencies.
/// They represent the business concept, not how it's stored or displayed.
library;

/// Gold price in multiple units
class GoldPriceEntity {
  const GoldPriceEntity({
    required this.priceUsdPerOz,
    required this.usdToThbRate,
    required this.priceThbPerOz,
    required this.priceThbPerBahtGold,
    this.isFromLiveApi = true,
    this.isUsdToThbFromLiveApi = false,
  });

  /// XAU/USD price per troy ounce
  final double priceUsdPerOz;

  /// Current USD to THB exchange rate
  final double usdToThbRate;

  /// Price in THB per troy ounce (priceUsdPerOz * usdToThbRate)
  final double priceThbPerOz;

  /// Price in THB per 1 Baht Gold (15.244 grams)
  /// Calculated: (priceThbPerOz / 31.1035) * 15.244
  final double priceThbPerBahtGold;

  /// True if gold price is from live API, false if from mock/fallback
  final bool isFromLiveApi;

  /// True if USD/THB rate is from live API, false if default/fallback
  final bool isUsdToThbFromLiveApi;
}
