/// Base exception class for all application errors.
abstract class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException({required this.message, this.statusCode});

  @override
  String toString() => 'AppException: $message (code: $statusCode)';
}

/// Thrown when an error occurs while communicating with TMDB API.
class ServerException extends AppException {
  const ServerException({required super.message, super.statusCode});
}

/// Thrown when local database operations (SQLite) fail.
class LocalDatabaseException extends AppException {
  const LocalDatabaseException({required super.message});
}

/// Thrown when network connection is unreachable or timed out.
class NetworkException extends AppException {
  const NetworkException({
    super.message =
        'No internet connection. Please check your network and try again.',
  });
}
