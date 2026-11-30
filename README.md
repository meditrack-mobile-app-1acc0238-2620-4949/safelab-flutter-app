# SafeLab · Flutter Cross-Platform Prototype

**AV2 v0.3.2 — Interface and navigation prototype (estimated 30% scope).**

SafeLab is a laboratory cold-chain monitoring interface. This repository contains a **Flutter/Dart reimplementation of selected Android UI flows**, based on the original SafeLab Mobile `av2-v2.5.2` reference. It is separate from the Kotlin/Jetpack Compose application.

## Implemented UI

- Bilingual (English/Spanish), light/dark sign-in experience with selectable fictional users.
- Role-aware overview for platform administrator or organization members.
- Organization list and detail, organization users and user detail.
- Sensors, alerts and equipment navigation with item details.
- Users & permissions tabs, profile viewing and local profile editing.
- Bottom navigation, quick-access links, activity records and sample subscriptions.
- Phone-width layout on desktop-browser previews; native Android layouts remain unchanged.

## Architecture

```
lib/
  app/                # Shell, application state and visual theme
  core/               # Sanitized local fixture repository
  features/           # Authentication, home, organizations, users, profile, operations
  shared/widgets/     # Reusable SafeLab visual components
assets/               # Original SafeLab logo and sanitized mock data
android/              # Android Flutter embedding / Gradle platform files
web/                  # Web entrypoint for optional previews
```

## Languages

English (`en_US`) is the default and Latin American Spanish (`es_419`) can be selected in the app.

- Texts of the app are written next to the widget that shows them, as `state.t('English', 'Español')`.
- Texts and date formats of Flutter's own widgets come from the official `flutter_localizations` delegates of the Flutter SDK (see `lib/app/app_localizations.dart`).

## State management

The app uses only `StatelessWidget`, `StatefulWidget` and `setState`.

- `SafeLabApp` (`lib/app/app.dart`) owns the shared state: one `SafeLabState` (`lib/app/app_state.dart`) with the signed-in user, the theme and the language.
- `SafeLabState` is plain Dart and never changes. Each operation returns the next state, which `SafeLabApp` applies with `setState`.
- Screens receive the state through their constructors and ask for changes through callbacks such as `onSignIn` or `onToggleTheme`.
- State used by a single screen stays in that screen: the open page, the sign-in form, the selected tab or the text fields of a dialog.

## Scope and limitations

This is an **offline frontend prototype** with mock data bundled in `assets/data/demo.json`. **No Spring Boot / Neon integration, network login, session tokens or backend CRUD** are connected to the screens yet. The sign-in screen selects a known mock identity when a nonempty password is entered; this is **not an authentication mechanism**.

The **theme and language are stored on the device** (SQLite) and kept after restarting the app and after signing out. Profile edits are temporary in-memory changes, lost when signing out or restarting the app.

The provided fixture was derived from the Android repository but **removes all password fields**. Only fictional demonstration records are included. The Android application remains the primary fully integrated product.

## Reference

Original project: `meditrack-mobile-app-1acc0238-2620-4949/safelab-mobile-app` · tag `av2-v2.5.2`.

## Licensing

Coursework prototype derived from the SafeLab interface assets. See `LICENSE`.
