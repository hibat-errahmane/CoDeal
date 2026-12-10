# CoDeal

CoDeal is a Flutter marketplace for **group buying in Algeria**: buyers discover
promotions, join or create a buying group to unlock a better price tier, and
sellers manage their promotions, groups and orders. Admins moderate accounts and
promotions.

This repository is the **Sprint 1** deliverable for the Mobile Development
module (ENSIA, 2026/2027).

## Sprint 1 checklist

| Requirement | Where it lives |
| --- | --- |
| **Cubit / Bloc** | `lib/features/*/logic` — auth, profile, promotions, seller promotions, buying groups, saved promotions |
| **Local database** | `lib/core/database/database_helper.dart` (sqflite) + `lib/features/saved_promotions` |
| **Localisation (minimal)** | `lib/l10n` — merged from the localisation branch at the end of the sprint |
| **Backend (partial)** | Firebase Auth + Cloud Firestore repositories in `lib/features/*/data/repositories` |
| **Minimal external services** | Firebase Auth, Firestore and Firebase Cloud Messaging |
| **FCM (minimal)** | `lib/core/services/notification_service.dart` — permission, token stored on the user document, foreground snackbar, background/opened handlers |

## Architecture

```
UI (screens/widgets)
        │  events / method calls
        ▼
Cubit / Bloc  (lib/features/*/logic)
        │  reads and writes
        ▼
Repositories  (lib/features/*/data/repositories)
        │
        ├── Cloud Firestore  (auth, promotions, groups, requests)
        └── SQLite           (saved promotions, offline)
```

State always flows back to the UI with `BlocBuilder` / `BlocConsumer`.

## Project structure

```
lib/
├── main.dart
├── core/
│   ├── config/          Firebase options
│   ├── constants/       Algeria wilayas/communes
│   ├── database/        sqflite helper
│   ├── models/          ReturnResult
│   ├── services/        FCM notification service
│   ├── theme/           AppColors
│   └── widgets/         MyProgressButton, MyConfirmationDialog, MySnackBar, LocationSelector
├── features/
│   ├── admin/           data · presentation
│   ├── auth/            data (models, repositories) · logic · presentation
│   ├── buyer/           buyer requests + buyer shell
│   ├── buying_groups/   data · logic · presentation
│   ├── profile/         data · logic · presentation
│   ├── promotions/      data (models, repositories) · logic · presentation
│   ├── saved_promotions/ local SQLite feature
│   └── seller/          seller workspace
└── l10n/                ARB files (localisation branch)
```

## Getting started

Prerequisites: Flutter 3.35+ (Dart 3.9+), an Android device/emulator, and a
Firebase project.

```bash
flutter pub get
flutter run
```

`android/app/google-services.json` and `lib/core/config/firebase_options.dart`
are already configured for the course Firebase project. To use your own
project, run `flutterfire configure` and replace both files.

### Try the Sprint 1 features

1. **Sign up / sign in** (buyer or seller) — Firebase Auth.
2. **Explore promotions**, open a deal, pick a price tier and start/join a
   buying group — Firestore + Cubit.
3. **Save a promotion**, then open *Saved* — it is stored in SQLite and works
   offline. Deleting it now asks for confirmation and shows a snackbar.
4. **Seller workspace** — create a promotion, review it and manage groups.
5. **Push notifications** — sign in on an Android device, accept the
   notification permission, then send a test message from
   *Firebase Console → Messaging* to the token printed in the logs
   (`[FCM] token saved for ...`). A foreground push appears as a snackbar.

## Tests

```bash
flutter analyze
flutter test
```

`flutter analyze` currently reports no errors. Some widget tests that build
Firestore repositories without a Firebase app still fail locally; they are
being migrated to injected fake repositories.

## Team

Mobile Development — ENSIA, 2026/2027.
