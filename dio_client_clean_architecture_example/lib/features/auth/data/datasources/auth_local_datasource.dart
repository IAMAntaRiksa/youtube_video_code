import 'package:injectable/injectable.dart';

/// Example of a local datasource for auth tokens
/// This should use secure storage in production
@injectable
class AuthLocalDataSource {
  // In production, use flutter_secure_storage or similar
  String? _token;

  /// Get auth token
  Future<String?> getToken() async {
    // Simulate async operation
    await Future.delayed(const Duration(milliseconds: 10));
    return _token;
  }

  /// Save auth token
  Future<void> saveToken(String token) async {
    // Simulate async operation
    await Future.delayed(const Duration(milliseconds: 10));
    _token = token;
  }

  /// Remove auth token
  Future<void> removeToken() async {
    // Simulate async operation
    await Future.delayed(const Duration(milliseconds: 10));
    _token = null;
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
