/// Riverpod providers for gold price feature.
///
/// Providers expose gold price state to the UI.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../currency/providers/currency_provider.dart';
import '../domain/gold_price_entity.dart';
import 'gold_price_service_provider.dart';

/// Display state: value to show + whether we're in initial load vs refreshing.
typedef GoldPriceDisplay = ({
  GoldPriceEntity? value,
  bool isInitialLoading,
  bool isRefreshing,
  Object? error,
  StackTrace? stackTrace,
});

/// Caches last value so we can show it while refreshing (no full-screen spinner).
final _lastGoldPriceProvider =
    StateProvider<GoldPriceEntity?>((ref) => null);

/// Provider that exposes gold price for display.
/// Keeps showing last value when refreshing - only numbers update, no full-screen loading.
final goldPriceDisplayProvider = Provider<GoldPriceDisplay>((ref) {
  ref.listen(goldPriceProvider, (prev, next) {
    if (next.hasValue) {
      ref.read(_lastGoldPriceProvider.notifier).state = next.value!;
    }
  });
  final async = ref.watch(goldPriceProvider);
  final lastValue = ref.watch(_lastGoldPriceProvider);

  if (async.hasValue) {
    return (
      value: async.value!,
      isInitialLoading: false,
      isRefreshing: false,
      error: null,
      stackTrace: null,
    );
  }
  if (async.isLoading) {
    return (
      value: lastValue,
      isInitialLoading: lastValue == null,
      isRefreshing: lastValue != null,
      error: null,
      stackTrace: null,
    );
  }
  // Error - keep last value if we have it
  return (
    value: lastValue,
    isInitialLoading: false,
    isRefreshing: false,
    error: async.error,
    stackTrace: async.stackTrace,
  );
});

/// Provider that exposes gold price as [AsyncValue] of [GoldPriceEntity].
///
/// Uses [liveGoldPriceUsdProvider] for gold price and [usdToThbProvider]
/// for THB conversion. When exchange rate fails, propagates error to UI.
/// Uses [defaultUsdToThbRate] only when rate is still loading.
///
/// Use ref.watch(goldPriceProvider). To refresh: ref.invalidate(liveGoldPriceUsdProvider)
/// and ref.invalidate(usdToThbProvider).
final goldPriceProvider =
    Provider<AsyncValue<GoldPriceEntity>>((ref) {
  final goldAsync = ref.watch(liveGoldPriceUsdProvider);
  final rateAsync = ref.watch(usdToThbProvider);

  // Propagate exchange rate error so user sees it
  if (rateAsync.hasError) {
    return AsyncError(rateAsync.error as Object, rateAsync.stackTrace ?? StackTrace.current);
  }

  return goldAsync.when(
        data: (result) {
          final rateEntity = rateAsync.valueOrNull;
          final usdToThbRate = rateEntity?.usdToThb ?? defaultUsdToThbRate;
          final isUsdToThbFromLiveApi = rateEntity != null;
          final priceThbPerOz = result.price * usdToThbRate;
          final priceThbPerBahtGold =
              (result.price * usdToThbRate /
                      GoldConstants.gramsPerTroyOz) *
                  GoldConstants.gramsPerBahtGold *
                  GoldConstants.purityThaiGold;

          return AsyncData(GoldPriceEntity(
            priceUsdPerOz: result.price,
            usdToThbRate: usdToThbRate,
            priceThbPerOz: priceThbPerOz,
            priceThbPerBahtGold: priceThbPerBahtGold,
            isFromLiveApi: result.isFromLiveApi,
            isUsdToThbFromLiveApi: isUsdToThbFromLiveApi,
          ));
        },
        loading: () => const AsyncLoading(),
        error: (e, st) => AsyncError(e, st),
      );
});
