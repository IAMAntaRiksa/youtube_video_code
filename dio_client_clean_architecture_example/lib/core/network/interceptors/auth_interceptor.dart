import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// Callback type for handling unauthorized access
typedef OnUnauthorizedCallback = Future<void> Function();

/// Auth interceptor that adds Bearer token to requests
/// and handles 401 responses
@injectable
class AuthInterceptor extends Interceptor {
  final Future<String?> Function() _getToken;
  final OnUnauthorizedCallback? _onUnauthorized;

  AuthInterceptor({
    required Future<String?> Function() getToken,
    OnUnauthorizedCallback? onUnauthorized,
  })  : _getToken = getToken,
        _onUnauthorized = onUnauthorized;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Get token from secure storage
    final token = await _getToken();
    
    // Add Bearer token if available
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  void onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    // Handle 401 Unauthorized
    if (response.statusCode == 401 && 
        !response.requestOptions.path.contains('login')) {
      await _handleUnauthorized();
    }

    handler.next(response);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Handle 401 Unauthorized error
    if (err.response?.statusCode == 401 && 
        !err.requestOptions.path.contains('login')) {
      await _handleUnauthorized();
    }

    handler.next(err);
  }

  Future<void> _handleUnauthorized() async {
    // Call the callback if provided
    if (_onUnauthorized != null) {
      await _onUnauthorized!();
    }
  }
}
