import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../repositories/users_repository.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final _repo = UsersRepository();
  late Future<UsersResult> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.getUsers();
  }

  void _refresh() {
    setState(() {
      _future = _repo.getUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Utilisateurs'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
        ],
      ),
      body: FutureBuilder<UsersResult>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          final result = snapshot.data!;
          return Column(
            children: [
              if (result.fromCache)
                Container(
                  width: double.infinity,
                  color: Colors.orange,
                  padding: const EdgeInsets.all(8),
                  child: const Text(
                    'Mode hors-ligne : données du cache',
                    textAlign: TextAlign.center,
                  ),
                ),
              Expanded(
                child: ListView.builder(
                  itemCount: result.users.length,
                  itemBuilder: (context, i) {
                    final u = result.users[i];
                    return ListTile(
                      leading: CircleAvatar(child: Text('${u.id}')),
                      title: Text(u.name),
                      subtitle: Text('${u.email} · ${u.city}'),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}