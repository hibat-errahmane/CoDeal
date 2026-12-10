# Sprint 1 — Demo script (7–8 minutes)

Deadline: **12 December 2026** · Demonstration week: **12–18 December 2026**

## Before the demo

- [ ] `flutter pub get` on the demo machine
- [ ] Android device/emulator signed into the course Firebase project
- [ ] Seller account + buyer account ready
- [ ] At least 2 promotions and 1 buying group in Firestore
- [ ] Firebase Console open on *Messaging* (for the FCM test)
- [ ] A saved promotion already in the SQLite database

## Flow

### 1. Architecture — 1 min

Show the folder tree and one vertical slice:

```
UI → Cubit → Repository → Firestore/SQLite
```

Point at `lib/features/promotions` (data / logic / presentation) and
`lib/features/saved_promotions` (SQLite). Explain that `core/` only contains
shared infrastructure.

### 2. Auth + roles — 1 min

Sign in as a **buyer**. Show that the same account model drives buyer, seller
and admin shells.

### 3. Browse + group buying — 2 min

- Explore a promotion, open details.
- Select a price tier and **join a buying group**.
- Show the group filling up / target reached state.

### 4. Saved promotions — local database — 1.5 min

- Save a promotion from the details screen.
- Enable **airplane mode** and open *Saved*: the list still loads from SQLite.
- Tap delete → **confirmation dialog** → spinner → success snackbar.
  This is the custom-widget story: `MyConfirmationDialog`, `MyProgressButton`,
  `MySnackBar`, `ReturnResult`.

### 5. Seller workspace — 1.5 min

- Switch to the seller account.
- Create a promotion, review it, publish it.
- Show the seller's groups / orders screens.

### 6. FCM — 1 min

1. In the app logs, copy the token printed by
   `[FCM] token saved for <uid>: <token>`.
2. Firebase Console → Messaging → **Send test message** → paste the token.
3. Background the app → notification appears in the tray → tap it → app opens.
4. Bring the app to the foreground → send again → **snackbar** appears.

### 7. Wrap-up — 30 s

- Cubit ✅ · local DB ✅ · backend ✅ · FCM ✅ · custom widgets ✅
- Localisation is merged from the dedicated branch.
- Next sprint: background jobs, deeper seller/admin workflows, more tests.

## Challenge 2 — Cubit / Bloc (be ready)

**Q: What is the difference?**
A `Cubit` exposes methods that call `emit(state)`. A `Bloc` receives events
(`add(Event())`), maps them in `on<Event>` handlers and emits states. Bloc adds
an event log and is better when actions need to be traced, debounced or
transformed.

**Q: Convert a Cubit to a Bloc on the spot.**
Take `SavedPromotionsCubit`:

```dart
sealed class SavedPromotionsEvent {}
class LoadSavedPromotions extends SavedPromotionsEvent { final String userId; }
class RemoveSavedPromotion extends SavedPromotionsEvent { final String id; final String userId; }

class SavedPromotionsBloc
    extends Bloc<SavedPromotionsEvent, SavedPromotionsState> {
  final SavedPromotionRepository repository;
  SavedPromotionsBloc(this.repository) : super(SavedPromotionsInitial()) {
    on<LoadSavedPromotions>((event, emit) async { /* load + emit */ });
    on<RemoveSavedPromotion>((event, emit) async { /* remove + reload */ });
  }
}
```

UI change: `context.read<SavedPromotionsCubit>().load(id)` becomes
`context.read<SavedPromotionsBloc>().add(LoadSavedPromotions(id))`.

**Q: Why put SQLite behind a repository?**
The Cubit does not know whether data comes from SQLite, Firestore or a test
fake, so the storage can change without touching the UI or the business logic.

## Known limitations (say them before the teacher asks)

- Localisation is on a separate branch and is merged at the end of the sprint.
- FCM is iOS-ready but only demonstrated on Android (APNs keys not configured).
- Some widget tests still need fake Firestore repositories.
