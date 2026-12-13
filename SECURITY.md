# Atelier 4 : Sécurité mobile — chasse aux failles

## 1. Failles trouvées et corrigées

| # | Faille (code vulnérable) | Attaque démontrée | Correctif |
|---|---|---|---|
| 1 | Mot de passe écrit en dur dans le code (`'1234'`) | N'importe qui qui décompile l'app le lit | On ne garde que l'empreinte SHA-256 (hash) |
| 2 | Tokens stockés en clair (`shared_preferences`) | Lus dans Chrome DevTools > Application > Local storage, décodés sur jwt.io | `flutter_secure_storage` (valeurs chiffrées) |
| 3 | Token affiché dans les logs (`print`) | Visible dans la console Run | Suppression du `print` |
| 4 | Tokens conservés après déconnexion | Encore présents dans le storage après logout | `clear()` à la déconnexion |
| 5 | Token valable sans limite | Un token volé reste utilisable | Access token court (30 s en démo) + refresh token |

## 2. Gestion des tokens (JWT)

- Un JWT = `header.payload.signature`. Le payload est seulement encodé (Base64), **pas chiffré** : on n'y met jamais de secret.
- **Access token** : durée de vie courte (champ `exp`).
- **Refresh token** : sert à obtenir un nouvel access token sans redemander le mot de passe.
- L'app vérifie `exp` (`JwtUtils.isExpired`) puis appelle `refresh` si nécessaire.

## 3. Durcissement (hardening)

| Mesure | Principe | Remarque |
|---|---|---|
| Stockage sécurisé | Keychain (iOS) / Keystore (Android) | Sur le web, chiffrement côté navigateur seulement : protection limitée |
| Détection root / jailbreak | Refuser ou limiter l'app sur un appareil modifié | Mobile uniquement |
| Obfuscation | `flutter build apk --obfuscate --split-debug-info=build/symbols` | Rend la décompilation plus difficile |
| SSL pinning | L'app n'accepte que le certificat du serveur attendu | Protège contre l'attaque man-in-the-middle, mobile uniquement |
| Secrets | Jamais de mot de passe ni de clé dans le code | Le serveur vérifie le mot de passe, pas l'app |

## 4. Limites de la démo

- Test réalisé sur Chrome (web) : Keychain/Keystore, root detection, obfuscation et SSL pinning s'appliquent sur Android/iOS et sont expliqués ici, non exécutés.
- Le serveur d'authentification est simulé (`FakeAuthApi`) : en production, la vérification du mot de passe et la signature du JWT se font côté serveur.