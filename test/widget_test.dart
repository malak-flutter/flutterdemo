import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutterdemo/pages/login_page.dart';

Widget buildTestApp() {
  return const ProviderScope(
    child: MaterialApp(home: LoginPage()),
  );
}

void main() {
  testWidgets('La page de connexion affiche les champs et le bouton',
          (WidgetTester tester) async {
        await tester.pumpWidget(buildTestApp());

        expect(find.text('Connexion'), findsOneWidget);
        expect(find.byType(TextField), findsNWidgets(2));
        expect(find.text('Se connecter'), findsOneWidget);
      });

  testWidgets('Un mauvais mot de passe affiche un message d\'erreur',
          (WidgetTester tester) async {
        await tester.pumpWidget(buildTestApp());

        await tester.enterText(find.byType(TextField).first, 'malak@test.com');
        await tester.enterText(find.byType(TextField).last, '0000');
        await tester.tap(find.text('Se connecter'));
        await tester.pump();

        // Pendant l'attente du "serveur" : le spinner est visible
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        // On avance le temps de 3 secondes (le faux serveur répond après 2 s)
        await tester.pump(const Duration(seconds: 3));

        expect(find.text('Email ou mot de passe incorrect'), findsOneWidget);
      });
}