import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

/// Logging interceptor for debugging HTTP requests/responses
/// Only active in debug mode
@injectable
class LoggingInterceptor extends Interceptor {
  final Logger _logger;

  LoggingInterceptor(this._logger);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.d('┌─────────────────────────────────────────────────────');
    _logger.d('│ REQUEST ║ ${options.method} ${options.uri}');
    _logger.d('│ Headers: ${options.headers}');
    if (options.data != null) {
      _logger.d('│ Body: ${options.data}');
    }
    _logger.d('└─────────────────────────────────────────────────────');
    
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _logger.i('┌─────────────────────────────────────────────────────');
    _logger.i('│ RESPONSE ║ ${response.statusCode} ${response.requestOptions.uri}');
    _logger.i('│ Data: ${response.data}');
    _logger.i('└─────────────────────────────────────────────────────');
    
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.e('┌─────────────────────────────────────────────────────');
    _logger.e('│ ERROR ║ ${err.requestOptions.method} ${err.requestOptions.uri}');
    _logger.e('│ Message: ${err.message}');
    if (err.response != null) {
      _logger.e('│ Status: ${err.response?.statusCode}');
      _logger.e('│ Data: ${err.response?.data}');
    }
    _logger.e('└─────────────────────────────────────────────────────');
    
    handler.next(err);
  }
}
