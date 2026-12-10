# Merging the localisation branch after the Sprint 1 refactor

The Sprint 1 refactor moved the app from the legacy layout (`lib/screens`,
`lib/models`, `lib/bloc`, ...) to:

```
lib/core/...        shared infrastructure
lib/features/...    feature modules (data / logic / presentation)
```

Any localisation branch created **before** this refactor still edits the old
paths. Git can usually follow the renames, but the safest order is:

## 1. Push the localisation work

```bash
git add .
git commit -m "feat: localisation"
git push origin feature/localization
```

Right now `origin/feature/localization` contains **no** `.arb`, `l10n.yaml` or
`flutter_localizations` changes — make sure the latest local work is pushed
before merging.

## 2. Bring the refactor into the localisation branch

```bash
git switch feature/localization
git merge sprint-1
```

Resolve conflicts **on the localisation branch**, not on `sprint-1`.

- `lib/l10n/*.arb` and `l10n.yaml` are new files → keep them.
- `pubspec.yaml` → keep both sides: `flutter_localizations`, `intl`, and the
  `generate: true` flag, plus all existing dependencies.
- `main.dart` → keep the `NotificationService` init and
  `scaffoldMessengerKey`; add the `localizationsDelegates` and
  `supportedLocales` entries.
- `AppLocalizations.of(context)!.key` edits → apply them to the new paths
  under `lib/features/**/presentation/screens/`.

Verify:

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter run
```

## 3. Merge back into sprint-1

```bash
git switch sprint-1
git merge feature/localization
```

## 4. Check the minimum localisation requirement

The Sprint 1 brief only asks for **minimal** localisation:

- `l10n.yaml`
- `lib/l10n/app_en.arb` + at least one more language (`app_ar.arb`, `app_fr.arb`)
- delegates + `supportedLocales` in `MaterialApp`
- at least one screen using `AppLocalizations.of(context)!.someKey`
- Arabic RTL checked on that screen

If the friend's branch is late, this minimal version is enough to keep the
Sprint 1 points.
