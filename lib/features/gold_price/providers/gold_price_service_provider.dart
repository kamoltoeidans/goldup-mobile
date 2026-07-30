/// Riverpod providers for [GoldPriceService].
///
/// Provides the service instance and a live price provider with
/// loading/error/data states via [AsyncValue].
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auto_refresh_tick_provider.dart';
import '../../../core/services/gold_price_api.dart';
import '../../../data/services/gold_price_service.dart';

/// Provider for [GoldPriceApi] - inject [GoldPriceService] or a mock for testing.
///
/// To switch API: override with a different implementation.
final goldPriceApiProvider = Provider<GoldPriceApi>((ref) {
  return GoldPriceService();
});

/// Result of gold price fetch - price from live API.
typedef LiveGoldPriceResult = ({double price, bool isFromLiveApi});

/// Cache duration. Set to 30s so auto-refresh (every 30s) always fetches fresh data.
const _cacheDuration = Duration(seconds: 30);

/// Holds cache for gold price. When invalidated (e.g. on refresh), cache is cleared
/// so the next fetch will hit the API again.
/// Invalidate this together with [liveGoldPriceUsdProvider] to force a fresh fetch.
final goldPriceCacheProvider =
    StateProvider<({LiveGoldPriceResult result, DateTime fetchedAt})?>((ref) => null);

/// Fetches live gold price (XAU/USD per oz). Cached for 5 minutes.
///
/// No fallback/mock - shows error state when API fails.
/// To force refresh: invalidate [goldPriceCacheProvider] then [liveGoldPriceUsdProvider].
/// Auto-refreshes every 30s when [autoRefreshTickProvider] emits.
final liveGoldPriceUsdProvider =
    FutureProvider<LiveGoldPriceResult>((ref) async {
  ref.watch(autoRefreshTickProvider); // Refetch when tick emits (every 30s)
  final cached = ref.watch(goldPriceCacheProvider);
  final now = DateTime.now();
  if (cached != null &&
      now.difference(cached.fetchedAt) < _cacheDuration) {
    return cached.result;
  }
  final api = ref.watch(goldPriceApiProvider);
  final price = await api.getGoldPriceUsdPerOz();
  final result = (price: price, isFromLiveApi: true);
  ref.read(goldPriceCacheProvider.notifier).state =
      (result: result, fetchedAt: DateTime.now());
  return result;
});

