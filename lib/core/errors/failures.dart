/// Failure types for error handling in the app.
///
/// Using sealed-style classes for type-safe error handling.
/// Each failure type can carry optional message for debugging.
library;

/// Base failure class - all app failures extend this
abstract class Failure {
  const Failure([this.message]);

  /// Optional human-readable error message
  final String? message;
}

/// When API/network request fails
class ServerFailure extends Failure {
  const ServerFailure([super.message]);
}

/// When device has no internet connection
class NetworkFailure extends Failure {
  const NetworkFailure([super.message]);
}

/// When cached data fails to load
class CacheFailure extends Failure {
  const CacheFailure([super.message]);
}
