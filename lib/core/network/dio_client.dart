/// Dio HTTP client configuration for Gold Tracker.
///
/// This centralized client ensures consistent:
/// - Timeouts
/// - Interceptors (logging, auth - for future use)
/// - Base URL configuration
library;

import 'package:dio/dio.dart';

import '../constants/app_constants.dart';

/// Singleton Dio client for making API requests.
/// Use [DioClient.instance] to get the configured client.
class DioClient {
  DioClient._();

  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      headers: {
        'User-Agent':
            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  )..interceptors.addAll([
      // Logging interceptor - useful for debugging API calls
      LogInterceptor(
        requestBody: true,
        responseBody: true,
      ),
      // Add auth interceptor here when backend requires authentication
      // InterceptorsWrapper(
      //   onRequest: (options, handler) async {
      //     final token = await getAuthToken();
      //     if (token != null) {
      //       options.headers['Authorization'] = 'Bearer $token';
      //     }
      //     return handler.next(options);
      //   },
      // ),
    ]);

  /// Single instance of Dio - prevents multiple client instantiations
  static Dio get instance => _dio;
}
