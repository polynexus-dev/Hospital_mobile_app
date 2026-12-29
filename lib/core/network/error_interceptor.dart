import 'package:dio/dio.dart';
import 'package:health192_patient/core/error/exceptions.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(
      DioException err,
      ErrorInterceptorHandler handler,
      ) {
    final statusCode = err.response?.statusCode;
    final data = err.response?.data;

    String message =
        'Server error occurred (${statusCode ?? 'unknown'})';

    if (data is Map) {
      if (data.containsKey('message') && data['message'] != null) {
        message = data['message'].toString();
      } else if (data.containsKey('detail') && data['detail'] != null) {
        message = data['detail'].toString();
      } else if (data.containsKey('error') && data['error'] != null) {
        message = data['error'].toString();
      } else if (data.isNotEmpty) {
        final entry = data.entries.first;
        final val = entry.value;

        final valStr = val is List && val.isNotEmpty
            ? val.first.toString()
            : val.toString();

        message = '${entry.key}: $valStr';
      }
    } else if (data is String && data.trim().isNotEmpty) {
      message = data;
    } else if (err.message != null && err.message!.isNotEmpty) {
      message = err.message!;
    }

    Exception customException;

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        customException = NetworkException(
          'REAL NETWORK ERROR: '
              '${err.error ?? err.message ?? 'Unknown timeout'}',
        );
        break;

      case DioExceptionType.connectionError:
        customException = NetworkException(
          'REAL NETWORK ERROR: '
              '${err.error ?? err.message ?? 'Unknown connection error'}',
        );
        break;

      case DioExceptionType.badResponse:
        if (statusCode == 401) {
          customException = UnauthorizedException(message);
        } else {
          customException = ServerException(
            message,
            statusCode: statusCode,
          );
        }
        break;

      default:
        customException = ServerException(
          message,
          statusCode: statusCode,
        );
    }

    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: err.error,
        message:
        'REAL NETWORK ERROR: '
            '${err.error ?? err.message ?? 'Unknown error'}',
      ),
    );
  }
}