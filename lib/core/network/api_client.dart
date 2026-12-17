import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../error/exceptions.dart';

/// Centralized API client configured with Dio for TMDB requests.
class ApiClient {
  final Dio dio;
  final bool _usingCustomDio;

  ApiClient({Dio? customDio})
    : _usingCustomDio = customDio != null,
      dio =
          customDio ??
          Dio(
            BaseOptions(
              baseUrl: ApiConstants.baseUrl,
              connectTimeout: const Duration(seconds: 12),
              receiveTimeout: const Duration(seconds: 12),
              sendTimeout: const Duration(seconds: 12),
              headers: {
                if (ApiConstants.bearerToken.trim().isNotEmpty)
                  'Authorization': 'Bearer ${ApiConstants.bearerToken.trim()}',
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
            ),
          );

  /// Performs a GET request and maps DioExceptions into typed domain exceptions.
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      if (!_usingCustomDio && !ApiConstants.hasAuthCredentials) {
        throw const ServerException(
          message:
              'TMDB credentials are missing. Run with '
              '--dart-define-from-file=.env or pass '
              '--dart-define=TMDB_API_KEY=... / TMDB_ACCESS_TOKEN=...',
        );
      }

      final mergedQueryParams = <String, dynamic>{
        if (ApiConstants.bearerToken.trim().isEmpty &&
            ApiConstants.apiKey.trim().isNotEmpty)
          'api_key': ApiConstants.apiKey.trim(),
        ...?queryParameters,
      };

      final response = await dio.get(
        path,
        queryParameters: mergedQueryParams.isEmpty ? null : mergedQueryParams,
      );

      if (response.statusCode == 200 && response.data != null) {
        if (response.data is Map<String, dynamic>) {
          return response.data as Map<String, dynamic>;
        } else {
          throw const ServerException(
            message: 'Invalid response format from server',
          );
        }
      } else {
        throw ServerException(
          message:
              response.statusMessage ??
              'Server returned status ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Unexpected network error: $e');
    }
  }

  AppException _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException(
          message: 'Connection timed out. Please check your network.',
        );
      case DioExceptionType.connectionError:
        return const NetworkException(
          message: 'Could not connect to TMDB server. You might be offline.',
        );
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode;
        final data = error.response?.data;
        String message = 'Server error occurred ($status)';
        if (data is Map<String, dynamic> && data['status_message'] != null) {
          message = data['status_message'] as String;
        }
        return ServerException(message: message, statusCode: status);
      case DioExceptionType.cancel:
        return const ServerException(message: 'Request was cancelled.');
      case DioExceptionType.unknown:
      default:
        return const NetworkException(
          message: 'Network issue encountered. Please verify your connection.',
        );
    }
  }
}
