import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/token_storage.dart';

class AuthNotifier extends Notifier<bool> {
  final _storage = TokenStorage();

  @override
  bool build() => false;

  void login() {
    state = true;
  }

  // CORRECTIF 4 : on efface les tokens à la déconnexion
  Future<void> logout() async {
    await _storage.clear();
    state = false;
  }
}

final authProvider = NotifierProvider<AuthNotifier, bool>(AuthNotifier.new);