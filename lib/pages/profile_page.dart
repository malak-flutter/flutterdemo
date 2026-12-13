import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../services/fake_auth_api.dart';
import '../services/jwt_utils.dart';
import '../services/token_storage.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _storage = TokenStorage();
  final _api = FakeAuthApi();
  String _status = 'Appuyez sur « Vérifier la session »';

  Future<void> _checkSession() async {
    final access = await _storage.readAccessToken();
    if (!mounted) return;
    if (access == null) {
      setState(() => _status = 'Aucun token trouvé');
      return;
    }

    final left = JwtUtils.secondsLeft(access);
    if (left > 0) {
      setState(() => _status = 'Token valide : expire dans $left s');
      return;
    }

    // Token expiré : on utilise le refresh token
    final refresh = await _storage.readRefreshToken();
    if (refresh == null) {
      if (!mounted) return;
      setState(() => _status = 'Session expirée : reconnectez-vous');
      return;
    }

    final newTokens = await _api.refresh(refresh);
    if (!mounted) return;
    if (newTokens == null) {
      setState(() => _status = 'Refresh refusé : reconnectez-vous');
      return;
    }

    await _storage.save(newTokens.accessToken, newTokens.refreshToken);
    if (!mounted) return;
    setState(() => _status = 'Token expiré → renouvelé avec le refresh token ✅');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person, size: 80),
              const SizedBox(height: 16),
              Text(_status, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _checkSession,
                child: const Text('Vérifier la session'),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => context.go('/dashboard'),
                child: const Text('Retour au dashboard'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  await ref.read(authProvider.notifier).logout();
                  if (!mounted) return;
                  context.go('/login');
                },
                child: const Text('Déconnexion'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}