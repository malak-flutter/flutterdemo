import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutterdemo/models/user_model.dart';
import 'package:flutterdemo/services/fake_auth_api.dart';
import 'package:flutterdemo/services/jwt_utils.dart';

// Fabrique un faux JWT avec une date d'expiration donnée
String makeToken(int exp) {
  String b64(Map<String, dynamic> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${b64({'alg': 'HS256'})}.${b64({'exp': exp})}.sig';
}

int nowSeconds() => DateTime.now().millisecondsSinceEpoch ~/ 1000;

void main() {
  group('UserModel', () {
    test('fromJson lit le nom, email et la ville', () {
      final user = UserModel.fromJson({
        'id': 1,
        'name': 'Leanne Graham',
        'email': 'Sincere@april.biz',
        'address': {'city': 'Gwenborough'},
      });

      expect(user.id, 1);
      expect(user.name, 'Leanne Graham');
      expect(user.email, 'Sincere@april.biz');
      expect(user.city, 'Gwenborough');
    });
  });

  group('JwtUtils', () {
    test('un token expiré est détecté', () {
      final token = makeToken(nowSeconds() - 10);
      expect(JwtUtils.isExpired(token), true);
    });

    test('un token valide n\'est pas expiré', () {
      final token = makeToken(nowSeconds() + 60);
      expect(JwtUtils.isExpired(token), false);
      expect(JwtUtils.secondsLeft(token), greaterThan(0));
    });

    test('un token invalide donne null', () {
      expect(JwtUtils.decodePayload('pas-un-jwt'), isNull);
    });
  });

  group('FakeAuthApi', () {
    final api = FakeAuthApi();

    test('bon mot de passe : tokens renvoyés', () async {
      final tokens = await api.login('malak@test.com', '1234');
      expect(tokens, isNotNull);
      expect(JwtUtils.isExpired(tokens!.accessToken), false);
    });

    test('mauvais mot de passe : null', () async {
      final tokens = await api.login('malak@test.com', '0000');
      expect(tokens, isNull);
    });

    test('refresh token valide : nouvel access token', () async {
      final tokens = await api.login('malak@test.com', '1234');
      final renewed = await api.refresh(tokens!.refreshToken);
      expect(renewed, isNotNull);
    });
  });
}