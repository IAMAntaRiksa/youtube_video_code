import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

final getIt = GetIt.instance;

/// Initialize dependency injection
/// Call this in main.dart before runApp()
@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
Future<void> configureDependencies({
  required String baseUrl,
  required Future<String?> Function() getToken,
  Future<void> Function()? onUnauthorized,
}) async {
  // Register named parameters
  getIt.registerSingleton<String>(baseUrl, instanceName: 'baseUrl');
  getIt.registerSingleton<Future<String?> Function()>(
    getToken,
    instanceName: 'getToken',
  );
  
  if (onUnauthorized != null) {
    getIt.registerSingleton<Future<void> Function()?>(
      onUnauthorized,
      instanceName: 'onUnauthorized',
    );
  }

  // Initialize injectable
  getIt.init();
}
