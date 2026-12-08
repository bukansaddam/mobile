import 'package:akar/core/security/secure_token_storage.dart';

/// In-memory token storage for the Web Demo environment.
/// Avoids calling FlutterSecureStorage web crypto when running in embedded contexts.
class WebDemoSecureTokenStorage extends SecureTokenStorage {
  final Map<String, String> _tokens = {};

  WebDemoSecureTokenStorage() : super();

  @override
  Future<void> writeAccessToken(String token) async {
    _tokens[SecureTokenStorage.accessTokenKey] = token;
  }

  @override
  Future<String?> readAccessToken() async {
    return _tokens[SecureTokenStorage.accessTokenKey];
  }

  @override
  Future<void> writeRefreshToken(String token) async {
    _tokens[SecureTokenStorage.refreshTokenKey] = token;
  }

  @override
  Future<String?> readRefreshToken() async {
    return _tokens[SecureTokenStorage.refreshTokenKey];
  }

  @override
  Future<void> clearTokens() async {
    _tokens.clear();
  }
}
