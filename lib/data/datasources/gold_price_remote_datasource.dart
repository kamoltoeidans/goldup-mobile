/// Remote data source for fetching gold prices.
///
/// Handles API calls. Currently returns mock data.
/// Replace mock implementation with real API calls when backend is ready.
library;

import 'package:dio/dio.dart';

import '../../core/network/dio_client.dart';

/// Response model for gold price API (matches expected API structure)
class GoldPriceResponse {
  const GoldPriceResponse({
    required this.priceUsdPerOz,
    required this.usdToThbRate,
  });

  final double priceUsdPerOz;
  final double usdToThbRate;
}

/// Fetches gold price data from remote API
class GoldPriceRemoteDataSource {
  GoldPriceRemoteDataSource({Dio? dio}) : _dio = dio ?? DioClient.instance;

  /// Dio instance for API calls - used when real backend is integrated
  // ignore: unused_field - reserved for API integration
  final Dio _dio;

  /// Fetches current gold price (XAU/USD per troy oz) and USD/THB rate.
  ///
  /// Currently returns mock data. When backend is ready:
  /// - Call _dio.get(ApiEndpoints.goldPrice)
  /// - Call _dio.get(ApiEndpoints.usdToThb)
  /// - Parse and return real data
  Future<GoldPriceResponse> getGoldPrice() async {
    try {
      // TODO: Replace with real API calls when backend is integrated
      // final goldResponse = await _dio.get(ApiEndpoints.goldPrice);
      // final rateResponse = await _dio.get(ApiEndpoints.usdToThb);

      // Mock data - calibrated to ~70,000 THB per 1 Baht Gold (15.244g)
      // Real values: use live API when backend is integrated
      await Future<void>.delayed(const Duration(milliseconds: 500));
      return const GoldPriceResponse(
        priceUsdPerOz: 4000.00,
        usdToThbRate: 35.75,
      );
    } on DioException catch (e) {
      // Re-throw with meaningful message for repository layer
      throw Exception('Failed to fetch gold price: ${e.message}');
    }
  }
}
