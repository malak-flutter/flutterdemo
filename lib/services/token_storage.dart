import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// CORRECTIF 1 : tokens stockés de façon chiffrée
// (Keychain sur iOS, Keystore sur Android)
class TokenStorage {
  final _storage = const FlutterSecureStorage();

  Future<void> save(String accessToken, String refreshToken) async {
    await _storage.write(key: 'access_token', value: accessToken);
    await _storage.write(key: 'refresh_token', value: refreshToken);
  }

  Future<String?> readAccessToken() async {
    return _storage.read(key: 'access_token');
  }

  Future<String?> readRefreshToken() async {
    return _storage.read(key: 'refresh_token');
  }

  Future<void> clear() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }
}