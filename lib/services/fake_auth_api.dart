import 'dart:convert';
import 'package:crypto/crypto.dart';

class AuthTokens {
  final String accessToken;
  final String refreshToken;
  const AuthTokens(this.accessToken, this.refreshToken);
}

// Simulation d'un serveur d'authentification
class FakeAuthApi {
  // CORRECTIF 3 : seulement l'empreinte SHA-256, pas le mot de passe
  static const _passwordHash =
      '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4';

  // Access token à durée de vie courte (30 s pour la démo)
  static const _accessValidity = Duration(seconds: 30);

  String _hash(String value) =>
      sha256.convert(utf8.encode(value)).toString();

  String _b64(Map<String, dynamic> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');

  String _makeJwt(String email, Duration validity) {
    final header = _b64({'alg': 'HS256', 'typ': 'JWT'});
    final exp =
        DateTime.now().add(validity).millisecondsSinceEpoch ~/ 1000;
    final payload = _b64({'sub': email, 'role': 'user', 'exp': exp});
    return '$header.$payload.fake-signature';
  }

  Future<AuthTokens?> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 2));
    if (email == 'malak@test.com' && _hash(password) == _passwordHash) {
      return AuthTokens(
        _makeJwt(email, _accessValidity),
        'refresh-${DateTime.now().millisecondsSinceEpoch}',
      );
    }
    return null;
  }

  // CORRECTIF 5 : un refresh token valide donne un nouvel access token
  Future<AuthTokens?> refresh(String refreshToken) async {
    await Future.delayed(const Duration(seconds: 1));
    if (!refreshToken.startsWith('refresh-')) return null;
    return AuthTokens(
      _makeJwt('malak@test.com', _accessValidity),
      refreshToken,
    );
  }
}