import 'package:equatable/equatable.dart';

/// Base class for all network exceptions
class NetworkException extends Equatable implements Exception {
  final String message;
  final int? statusCode;

  const NetworkException({
    required this.message,
    this.statusCode,
  });

  // Factory constructors for common exceptions
  factory NetworkException.requestCancelled() {
    return const NetworkException(
      message: 'Request cancelled',
    );
  }

  factory NetworkException.unauthorizedRequest() {
    return const NetworkException(
      message: 'Unauthorized request',
      statusCode: 401,
    );
  }

  factory NetworkException.badRequest([String? message]) {
    return NetworkException(
      message: message ?? 'Bad request',
      statusCode: 400,
    );
  }

  factory NetworkException.unauthorized([String? message]) {
    return NetworkException(
      message: message ?? 'Unauthorized',
      statusCode: 401,
    );
  }

  factory NetworkException.forbidden([String? message]) {
    return NetworkException(
      message: message ?? 'Forbidden',
      statusCode: 403,
    );
  }

  factory NetworkException.notFound([String? message]) {
    return NetworkException(
      message: message ?? 'Not found',
      statusCode: 404,
    );
  }

  factory NetworkException.conflict([String? message]) {
    return NetworkException(
      message: message ?? 'Conflict',
      statusCode: 409,
    );
  }

  factory NetworkException.unprocessableEntity([String? message]) {
    return NetworkException(
      message: message ?? 'Unprocessable entity',
      statusCode: 422,
    );
  }

  factory NetworkException.internalServerError([String? message]) {
    return NetworkException(
      message: message ?? 'Internal server error',
      statusCode: 500,
    );
  }

  factory NetworkException.noInternetConnection() {
    return const NetworkException(
      message: 'No internet connection',
    );
  }

  factory NetworkException.formatException() {
    return const NetworkException(
      message: 'Format exception',
    );
  }

  factory NetworkException.unableToProcess() {
    return const NetworkException(
      message: 'Unable to process',
    );
  }

  factory NetworkException.requestTimeout() {
    return const NetworkException(
      message: 'Request timeout',
    );
  }

  factory NetworkException.sendTimeout() {
    return const NetworkException(
      message: 'Send timeout',
    );
  }

  factory NetworkException.unknownError([String? message]) {
    return NetworkException(
      message: message ?? 'Unknown error occurred',
    );
  }

  @override
  List<Object?> get props => [message, statusCode];

  @override
  String toString() => message;
}
