/// Abstract interface for fetching gold price.
///
/// Implement this interface to switch APIs easily - just create a new
/// implementation and swap the provider. No changes needed in UI or business logic.
library;

/// Fetches live gold price (XAU/USD per troy oz).
///
/// Implementations can use any backend: FreeGoldAPI, MetalpriceAPI,
/// custom backend, etc.
abstract class GoldPriceApi {
  /// Returns current gold price in USD per troy ounce.
  ///
  /// Throws [GoldPriceException] on network/parse errors.
  Future<double> getGoldPriceUsdPerOz();
}

/// Thrown when gold price fetch fails.
class GoldPriceException implements Exception {
  GoldPriceException(this.message, [this.cause]);

  final String message;
  final dynamic cause;

  @override
  String toString() => 'GoldPriceException: $message${cause != null ? ' ($cause)' : ''}';
}
