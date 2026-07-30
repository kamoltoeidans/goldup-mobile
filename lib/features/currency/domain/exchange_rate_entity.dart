/// Domain entity representing USD to THB exchange rate.
///
/// Used for converting gold prices from USD to Thai Baht.
library;

/// Exchange rate from USD to THB.
///
/// Contains the rate and when it was fetched.
class ExchangeRateEntity {
  /// Creates an [ExchangeRateEntity].
  ///
  /// [usdToThb] is the exchange rate (1 USD = [usdToThb] THB).
  /// [timestamp] indicates when the rate was fetched.
  const ExchangeRateEntity({
    required this.usdToThb,
    required this.timestamp,
  });

  /// Exchange rate: 1 USD = [usdToThb] THB
  final double usdToThb;

  /// When this rate was fetched
  final DateTime timestamp;
}
