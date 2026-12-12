import 'package:flutter/material.dart';
import '../widgets/stat_card.dart';
import 'package:go_router/go_router.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.people),
            onPressed: () => context.go('/users'),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final cardWidth = width > 700 ? (width - 64) / 3 : width - 32;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                StatCard(width: cardWidth, titre: 'Utilisateurs', valeur: '1 250', icone: Icons.people),
                StatCard(width: cardWidth, titre: 'Ventes', valeur: '320', icone: Icons.shopping_cart),
                StatCard(width: cardWidth, titre: 'Revenus', valeur: '4 800 DT', icone: Icons.attach_money),
              ],
            ),
          );
        },
      ),
    );
  }
}