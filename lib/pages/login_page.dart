import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../services/fake_auth_api.dart';
import '../services/token_storage.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _api = FakeAuthApi();
  final _storage = TokenStorage();
  bool _loading = false;
  String? _error;

  Future<void> _onLogin() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final tokens = await _api.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;

    if (tokens != null) {
      await _storage.save(tokens.accessToken, tokens.refreshToken);
      // CORRECTIF 2 : ne jamais afficher un token dans les logs
      ref.read(authProvider.notifier).login();
    } else {
      setState(() {
        _loading = false;
        _error = 'Email ou mot de passe incorrect';
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connexion')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Mot de passe'),
              ),
              const SizedBox(height: 16),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 16),
              _loading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                onPressed: _onLogin,
                child: const Text('Se connecter'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}