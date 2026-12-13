import 'dart:convert';

class JwtUtils {
  // Lit le contenu (payload) d'un JWT
  static Map<String, dynamic>? decodePayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final normalized = base64Url.normalize(parts[1]);
      final json = utf8.decode(base64Url.decode(normalized));
      return jsonDecode(json) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  // Combien de secondes avant l'expiration (négatif = expiré)
  static int secondsLeft(String token) {
    final exp = decodePayload(token)?['exp'];
    if (exp is! int) return 0;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return exp - now;
  }

  static bool isExpired(String token) => secondsLeft(token) <= 0;
}