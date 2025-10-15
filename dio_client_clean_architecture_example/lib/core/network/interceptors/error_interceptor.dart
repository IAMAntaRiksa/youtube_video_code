import 'dart:io';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../exceptions/network_exception.dart';

/// Error interceptor to convert Dio exceptions to domain exceptions
@injectable
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final exception = _handleError(err);
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: exception,
      ),
    );
  }

  NetworkException _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException.requestTimeout();
        
      case DioExceptionType.badResponse:
        return _handleResponseError(error.response);
        
      case DioExceptionType.cancel:
        return NetworkException.requestCancelled();
        
      case DioExceptionType.connectionError:
        if (error.error is SocketException) {
          return NetworkException.noInternetConnection();
        }
        return NetworkException.unknownError(
          'Connection error: ${error.message}',
        );
        
      case DioExceptionType.badCertificate:
        return NetworkException.unknownError('Bad certificate');
        
      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return NetworkException.noInternetConnection();
        }
        return NetworkException.unknownError(error.message ?? 'Unknown error');
    }
  }

  NetworkException _handleResponseError(Response? response) {
    if (response == null) {
      return NetworkException.unknownError('No response from server');
    }

    final statusCode = response.statusCode ?? 0;
    final message = _extractErrorMessage(response);

    switch (statusCode) {
      case 400:
        return NetworkException.badRequest(message);
      case 401:
        return NetworkException.unauthorized(message);
      case 403:
        return NetworkException.forbidden(message);
      case 404:
        return NetworkException.notFound(message);
      case 409:
        return NetworkException.conflict(message);
      case 422:
        return NetworkException.unprocessableEntity(message);
      case 500:
      case 502:
      case 503:
        return NetworkException.internalServerError(message);
      default:
        return NetworkException.unknownError(
          'Error $statusCode: $message',
        );
    }
  }

  String _extractErrorMessage(Response response) {
    try {
      if (response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        return data['message'] ?? 
               data['error'] ?? 
               data['errors']?.toString() ?? 
               'Unknown error occurred';
      }
      return response.data?.toString() ?? 'Unknown error occurred';
    } catch (e) {
      return 'Unknown error occurred';
    }
  }
}
