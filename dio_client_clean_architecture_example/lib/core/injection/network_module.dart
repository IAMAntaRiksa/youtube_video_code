import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

import '../network/dio_client.dart';
import '../network/dio_client_impl.dart';
import '../network/interceptors/auth_interceptor.dart';
import '../network/interceptors/error_interceptor.dart';
import '../network/interceptors/logging_interceptor.dart';

/// Register all network related dependencies
@module
abstract class NetworkModule {
  /// Provide Dio instance with base configuration
  @lazySingleton
  Dio provideDio(@Named('baseUrl') String baseUrl) {
    final dio = Dio();
    dio.options.baseUrl = baseUrl;
    return dio;
  }

  /// Provide Logger instance
  @lazySingleton
  Logger provideLogger() {
    return Logger(
      printer: PrettyPrinter(
        methodCount: 0,
        errorMethodCount: 5,
        lineLength: 50,
        colors: true,
        printEmojis: true,
      ),
    );
  }

  /// Provide AuthInterceptor with dependencies
  /// getToken function should be provided by your auth datasource
  @injectable
  AuthInterceptor provideAuthInterceptor(
    @Named('getToken') Future<String?> Function() getToken,
    @Named('onUnauthorized') Future<void> Function()? onUnauthorized,
  ) {
    return AuthInterceptor(
      getToken: getToken,
      onUnauthorized: onUnauthorized,
    );
  }
}
