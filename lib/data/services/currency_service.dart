/// Service for fetching USD to THB exchange rate.
///
/// Uses ExchangeRate-API Open Access (open.er-api.com, free, no key).
/// Implements 10-second timeout and proper error handling.
library;

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../../features/currency/domain/exchange_rate_entity.dart';

/// Thrown when currency fetch fails.
class CurrencyServiceException implements Exception {
  CurrencyServiceException(this.message);

  final String message;

  @override
  String toString() => 'CurrencyServiceException: $message';
}

/// Fetches USD to THB exchange rate from ExchangeRate-API Open Access.
///
/// Response format:
/// ```json
/// {
///   "result": "success",
///   "rates": { "THB": 31.03, ... }
/// }
/// ```
class CurrencyService {
  /// Fetches current USD to THB exchange rate.
  ///
  /// Uses 10-second timeout. Throws [CurrencyServiceException] on:
  /// - Non-200 response
  /// - JSON parse errors
  /// - Missing or invalid rate in response
  Future<ExchangeRateEntity> fetchUsdToThb() async {
    final uri = Uri.parse(CurrencyApiUrls.usdToThb);

    final response = await http
        .get(uri)
        .timeout(
          const Duration(seconds: 10),
          onTimeout: () => throw CurrencyServiceException('Request timed out'),
        );

    if (response.statusCode != 200) {
      throw CurrencyServiceException(
        'Failed to fetch exchange rate: ${response.statusCode} ${response.reasonPhrase}',
      );
    }

    return _parseResponse(response.body);
  }

  /// Parses JSON response and returns [ExchangeRateEntity].
  ///
  /// Safely extracts rates.THB. Throws on invalid format.
  ExchangeRateEntity _parseResponse(String body) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>?;
      if (json == null) {
        throw CurrencyServiceException('Empty response');
      }

      // API returns { "result": "error", ... } or { "success": false, "error": {...} }
      if (json['result'] == 'error' || json['success'] == false) {
        final error = json['error'];
        final message = error is Map<String, dynamic>
            ? (error['info'] ?? error['message'] ?? error.toString())
            : json.toString();
        throw CurrencyServiceException('API error: $message');
      }

      final rates = json['rates'];
      if (rates == null || rates is! Map<String, dynamic>) {
        throw CurrencyServiceException(
          'Invalid response: missing or invalid "rates" field',
        );
      }

      final thb = rates['THB'];
      if (thb == null) {
        throw CurrencyServiceException(
          'Invalid response: missing "THB" in rates. Keys: ${rates.keys.toList()}',
        );
      }

      final usdToThb = _toDouble(thb);
      if (!usdToThb.isFinite || usdToThb <= 0) {
        throw CurrencyServiceException('Invalid THB rate: $thb');
      }

      return ExchangeRateEntity(
        usdToThb: usdToThb,
        timestamp: DateTime.now(),
      );
    } on FormatException catch (e) {
      throw CurrencyServiceException('Invalid JSON: $e');
    }
  }

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ??
          (throw CurrencyServiceException('Invalid rate string: "$value"'));
    }
    throw CurrencyServiceException('Invalid rate type: ${value.runtimeType}');
  }
}
