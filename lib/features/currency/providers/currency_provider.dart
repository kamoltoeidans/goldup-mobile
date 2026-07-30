/// Riverpod providers for USD to THB exchange rate.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auto_refresh_tick_provider.dart';
import '../../../data/services/currency_service.dart';
import '../domain/exchange_rate_entity.dart';

/// Provides [CurrencyService] instance.
///
/// Can be overridden for testing.
final currencyServiceProvider = Provider<CurrencyService>((ref) {
  return CurrencyService();
});

/// Fetches USD to THB exchange rate from ExchangeRate.host API.
///
/// Use ref.watch(usdToThbProvider) in widgets.
/// Use ref.refresh(usdToThbProvider) to refetch.
/// Auto-refreshes every 30s when [autoRefreshTickProvider] emits.
final usdToThbProvider = FutureProvider<ExchangeRateEntity>((ref) async {
  ref.watch(autoRefreshTickProvider); // Refetch when tick emits (every 30s)
  final service = ref.watch(currencyServiceProvider);
  return service.fetchUsdToThb();
});
