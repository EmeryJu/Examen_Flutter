# BadWallet — Application mobile de portefeuille

Application Flutter de gestion de portefeuille mobile consommant l'API BadWallet (Spring Boot).

## Stack technique

| Couche | Technologie |
|---|---|
| Framework | Flutter 3.x (Dart 3.x) |
| State management | Provider 6 |
| HTTP | package `http` |
| Stockage sécurisé | `flutter_secure_storage` |
| Internationalisation | `intl` (format FCFA, dates fr_FR) |
| Typographie | Google Fonts — Poppins |

## Structure des dossiers

```
lib/
├── core/
│   ├── services/api_service.dart      # Client HTTP, gestion des erreurs
│   ├── theme/app_theme.dart           # Thème Material 3 (vert BadWallet)
│   └── utils/formatters.dart         # Formatage montant FCFA et date
├── models/
│   ├── transaction.dart
│   ├── wallet.dart
│   └── bill.dart
├── features/
│   ├── splash/                        # Écran de démarrage
│   ├── auth/                          # Saisie numéro de téléphone
│   ├── dashboard/                     # Solde + 5 dernières transactions
│   ├── transfers/                     # Transfert avec pavé numérique
│   ├── bills/                         # Paiement factures (multi-sélection)
│   └── history/                       # Historique complet
└── main.dart
```

## Lancer le projet

```bash
# Installer les dépendances
flutter pub get

# Lancer sur émulateur Android (le backend doit tourner sur le port 8080)
flutter run

# Build APK de debug
flutter build apk --debug
```

> **Note** : Sur émulateur Android, l'API est joignable via `10.0.2.2:8080` (remplace automatiquement `localhost`). Sur device physique, utiliser l'IP LAN de la machine qui héberge le backend.

## Endpoints consommés

| Méthode | Endpoint | Description |
|---|---|---|
| `GET` | `/api/wallets/{phone}/balance` | Solde du portefeuille |
| `GET` | `/api/wallets/{phone}/transactions` | Historique des transactions |
| `POST` | `/api/wallets/transfer` | Effectuer un transfert |
| `GET` | `/api/external/factures/{provider}/{ref}` | Factures d'un fournisseur |
| `POST` | `/api/wallets/pay-factures` | Payer une sélection de factures |

### Exemple payload transfer

```json
{
  "fromPhone": "0700000000",
  "toPhone": "0700000001",
  "amount": 5000
}
```

### Exemple payload pay-factures

```json
{
  "fromPhone": "0700000000",
  "provider": "SENELEC",
  "factures": [
    { "id": "1", "reference": "12345", "amount": 8500 }
  ]
}
```

## Fournisseurs supportés

`SENELEC` · `WOYAFAL` · `RAPIDO` · `ISM`

## Configuration Android

- `applicationId` : `sn.badwallet.app`
- `minSdk` : 21 (Android 5.0+)
- `usesCleartextTraffic` : activé (backend HTTP local)
- Permission `INTERNET` déclarée
