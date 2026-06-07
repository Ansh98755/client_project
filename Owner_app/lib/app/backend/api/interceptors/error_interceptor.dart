import 'package:dio/dio.dart';
import 'package:owner/app/backend/api/exceptions.dart';

/// Converts raw [DioException]s into typed [ApiException]s so the rest of
/// the app never has to inspect Dio internals directly.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: mapDioException(err),
      ),
    );
  }

  static ApiException mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          message: 'Request timed out. Please try again.',
          type: ApiErrorType.timeout,
        );

      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'No internet connection.',
          type: ApiErrorType.noConnection,
        );

      case DioExceptionType.badResponse:
        return _mapStatusCode(e);

      default:
        return ApiException(
          message: e.message ?? 'Something went wrong.',
          type: ApiErrorType.unknown,
        );
    }
  }

  static ApiException _mapStatusCode(DioException e) {
    final code = e.response?.statusCode;
    switch (code) {
      case 401:
        return const ApiException(
          message: 'Session expired. Please log in again.',
          type: ApiErrorType.unauthorized,
          statusCode: 401,
        );
      case 403:
        return const ApiException(
          message: 'You do not have permission to perform this action.',
          type: ApiErrorType.forbidden,
          statusCode: 403,
        );
      case 404:
        return const ApiException(
          message: 'The requested resource was not found.',
          type: ApiErrorType.notFound,
          statusCode: 404,
        );
      case 500:
      case 502:
      case 503:
        return ApiException(
          message: 'Server error. Please try again later.',
          type: ApiErrorType.serverError,
          statusCode: code,
        );
      default:
        final message = e.response?.data?['message'];
        return ApiException(
          message: message?.toString() ?? e.message ?? 'An unexpected error occurred.',
          type: ApiErrorType.unknown,
          statusCode: code,
        );
    }
  }
}
