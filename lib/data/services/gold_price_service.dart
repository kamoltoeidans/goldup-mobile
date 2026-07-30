/// GoldPriceService - fetches live XAU/USD spot price using Dio.
///
/// Uses [GoldPriceApi] interface for easy API switching.
/// Fetches latest spot value only - no historical dataset.
///
/// UNIT: API returns USD per troy ounce (XAU/USD). Range: 100–6000 USD/oz.
library;

import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/gold_price_api.dart';

/// Dedicated Dio for gold API - no baseUrl.
Dio _createGoldApiDio() => Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
          'Accept': 'application/json',
        },
      ),
    );

/// Valid XAU/USD per troy oz range.
const double _minValidPriceUsdPerOz = 100;
const double _maxValidPriceUsdPerOz = 6000;

/// Dio-based implementation of [GoldPriceApi].
///
/// Uses Gold API (api.gold-api.com) - returns latest spot only.
/// Response: { "price": number, "symbol": "XAU", "name": "Gold", ... }
class GoldPriceService implements GoldPriceApi {
  GoldPriceService({
    Dio? dio,
    String? apiUrl,
  })  : _dio = dio ?? _createGoldApiDio(),
        _apiUrl = apiUrl ?? GoldApiUrls.spotGoldUsd;

  final Dio _dio;
  final String _apiUrl;

  static const String _logTag = 'GoldPriceService';

  @override
  Future<double> getGoldPriceUsdPerOz() async {
    developer.log('CALLING GOLD API', name: 'GoldPriceService');

    try {
      return await _fetchWith429Retry();
    } on DioException catch (e) {
      throw GoldPriceException(
        'Failed to fetch gold price',
        e.response?.statusMessage ?? e.message,
      );
    }
  }

  /// Fetches price. On 429, waits and retries up to 2 times (5s, then 10s).
  Future<double> _fetchWith429Retry({int attempt = 0}) async {
    const maxRetries = 2;
    const delays = [Duration(seconds: 5), Duration(seconds: 10)];
    try {
      final response = await _dio.get<dynamic>(_apiUrl);
      _logRawResponse(response.data);
      final price = _parseResponse(response.data);
      return _validateAndLogResult(price);
    } on DioException catch (e) {
      if (e.response?.statusCode == 429 && attempt < maxRetries) {
        final wait = delays[attempt];
        developer.log(
          '429 Too Many Requests, waiting ${wait.inSeconds}s then retry (${attempt + 1}/$maxRetries)',
          name: _logTag,
        );
        await Future<void>.delayed(wait);
        return _fetchWith429Retry(attempt: attempt + 1);
      }
      if (e.response?.statusCode == 429) {
        throw GoldPriceException(
          'API rate limit (429). Try again in a few minutes.',
          'Too Many Requests',
        );
      }
      rethrow;
    }
  }

  void _logRawResponse(dynamic data) {
    if (data == null) {
      developer.log('Raw API response: <null>', name: _logTag);
      return;
    }
    developer.log(
      'Raw API response: ${data is Map ? 'OBJECT, keys=${data.keys.toList()}' : data.runtimeType} = $data',
      name: _logTag,
    );
  }

  /// Parses spot price from API response.
  ///
  /// Gold API (api.gold-api.com) returns:
  /// { "price": number, "symbol": "XAU", "name": "Gold", "updatedAt": "..." }
  /// - price: XAU/USD spot per troy ounce
  double _parseResponse(dynamic data) {
    if (data == null) {
      throw GoldPriceException('Empty response from API');
    }
    if (data is! Map<String, dynamic>) {
      throw GoldPriceException(
        'Expected JSON object, got ${data.runtimeType}',
      );
    }

    final price = data['price'];
    if (price == null) {
      throw GoldPriceException(
        'No "price" field. Keys: ${data.keys.toList()}',
      );
    }

    return _toDouble(price);
  }

  double _toDouble(dynamic value) {
    double result;
    if (value is num) {
      result = value.toDouble();
    } else if (value is String) {
      result = double.tryParse(value) ??
          (throw GoldPriceException('Invalid price string: "$value"'));
    } else {
      throw GoldPriceException('Invalid price type: ${value.runtimeType}');
    }

    if (!result.isFinite) {
      throw GoldPriceException('Price is not finite: $result');
    }
    return result;
  }

  double _validateAndLogResult(double price) {
    developer.log(
      'Spot XAU/USD: $price (USD per troy oz)',
      name: _logTag,
    );

    if (price < _minValidPriceUsdPerOz) {
      throw GoldPriceException(
        'Price $price below $_minValidPriceUsdPerOz USD/oz. Check API unit.',
      );
    }
    if (price > _maxValidPriceUsdPerOz) {
      throw GoldPriceException(
        'Price $price exceeds $_maxValidPriceUsdPerOz USD/oz. Check API unit.',
      );
    }

    return price;
  }
}
