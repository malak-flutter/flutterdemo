# Atelier 5 : Tests, build et CI/CD (GitHub Actions)

## 1. Objectif

À chaque `git push` sur `main`, GitHub exécute automatiquement : installation, analyse du code, tests, build. Si une étape échoue, on le voit tout de suite (croix rouge) au lieu de le découvrir plus tard.

## 2. Les tests

| Type | Fichier | Ce qui est vérifié |
|---|---|---|
| Unitaire | `test/unit_test.dart` | `UserModel.fromJson`, lecture/expiration du JWT (`JwtUtils`), login et refresh (`FakeAuthApi`) |
| Widget | `test/widget_test.dart` | La page de connexion affiche les champs ; un mauvais mot de passe affiche l'erreur |
| Intégration | `integration_test/` (théorie) | Parcours complet sur appareil réel : login → dashboard → profil |

Lancer les tests en local :

```
flutter test
```

Résultat obtenu : `All tests passed!` (9 tests).

## 3. Le build

| Plateforme | Commande | Résultat |
|---|---|---|
| Web | `flutter build web --release` | dossier `build/web` |
| Android (Play Store) | `flutter build appbundle --release` | fichier `.aab` |
| Android (installation directe) | `flutter build apk --release` | fichier `.apk` |
| iOS | `flutter build ipa --release` | fichier `.ipa` (Mac + compte Apple Developer) |

Signature Android : créer un keystore (`keytool`), le déclarer dans `android/key.properties`. Sans signature, l'app ne peut pas être publiée sur le Play Store.

## 4. Le pipeline GitHub Actions — pas à pas

1. Créer le dossier `.github/workflows/` à la racine du projet.
2. Créer le fichier `ci.yml` dedans.
3. Y décrire le déclencheur :
   ```yaml
   on:
     push:
       branches: [ main ]
     pull_request:
       branches: [ main ]
   ```
4. Décrire le job sur une machine Ubuntu (`runs-on: ubuntu-latest`) avec les étapes :

| Étape | Rôle |
|---|---|
| `actions/checkout` | Récupère le code |
| `subosito/flutter-action` | Installe Flutter |
| `flutter pub get` | Télécharge les dépendances |
| `flutter analyze` | Analyse statique (seules les erreurs bloquent) |
| `flutter test` | Lance les 9 tests |
| `flutter build web --release` | Construit la version release |
| `actions/upload-artifact` | Conserve `build/web` téléchargeable |

5. `git add .`, `git commit`, `git push`.
6. Sur GitHub : onglet **Actions** → ouvrir le dernier run → voir les étapes passer au vert.
7. En bas de la page du run, le dossier `web-build` est téléchargeable (section **Artifacts**).

## 5. Résultat

Dernier run : **succès** (analyse, tests et build web validés sur GitHub en environ 2 min 39 s).

## 6. Pour aller plus loin

- Ajouter un job de build Android (`flutter build apk`) avec signature via les *secrets* GitHub.
- Déployer automatiquement `build/web` sur GitHub Pages ou Firebase Hosting (livraison continue).
- Ajouter un badge de statut CI dans le `README.md`.