# SafeLab · Flutter

SafeLab is a laboratory cold-chain monitoring app. This repository is its Flutter version, built from the native Android app `safelab-mobile-app` (tag `av2-v2.5.3`) and connected to the SafeLab REST API. The migration is in progress.

## Implemented

- Sign-in with email or username against the SafeLab API, with messages for wrong credentials, inactive accounts and network failures.
- Bottom navigation and More menu according to the effective permissions of the user.
- Read-only profile.
- Sign out.
- Light and dark themes, in English and Spanish.

The dashboard, sensors, alerts, equipment and the sections of More say that they are not available yet: they show no sample data. Registration, profile editing and the platform administrator console are also pending.

## Running

```
flutter pub get
flutter run
```

The app uses the production API, `https://safelab-platform-api.onrender.com/api/v1`, and needs an existing active account. The first request may take longer while the server wakes up. Android is the supported platform.

`flutter test` uses simulated data and never calls that API.

## Session

- The access token is kept only in memory. It is never stored or logged, so closing the app requires signing in again.
- A session starts once the sign-in and the user data (`/integration/bootstrap`) have both succeeded. Answers that belong to an earlier session are ignored.
- Signing out leaves the app at once and asks the server to revoke the token.
- What each person sees comes from the permissions sent by the server, which checks them again on every request.

## Architecture

```
lib/
  app/                # Composition, shared state, navigation and visual theme
  identity_access/    # Session, REST adapter and sign-in screen
  user_profiles/      # Profile screen
  shared/             # Domain types, ports, HTTP and SQLite adapters, widgets
assets/               # SafeLab logo
android/              # Android project
web/                  # Web entrypoint of the earlier prototype (not supported)
```

## Languages

English (`en_US`) is the default and Latin American Spanish (`es_419`) can be selected in the app.

- Texts of the app are written next to the widget that shows them, as `state.t('English', 'Español')`.
- Texts and date formats of Flutter's own widgets come from the official `flutter_localizations` delegates of the Flutter SDK (see `lib/app/app_localizations.dart`).

The theme and the language are stored on the device (SQLite) and kept after restarting the app and after signing out.

## State management

The app uses only `StatelessWidget`, `StatefulWidget` and `setState`.

- `SafeLabApp` (`lib/app/app.dart`) owns the shared state: one `SafeLabState` (`lib/app/app_state.dart`) with the signed-in user, the theme and the language.
- `SafeLabState` is plain Dart and never changes. Each operation returns the next state, which `SafeLabApp` applies with `setState`.
- Screens receive the state through their constructors and ask for changes through callbacks such as `onSignIn` or `onSignOut`.
- State used by a single screen stays in that screen: the sign-in form, or the selected tab and open screens of `SafeLabShell`.
- Session rules are plain Dart in `SessionService`, which holds the token and does not depend on Flutter.

## Reference

Original project: `meditrack-mobile-app-1acc0238-2620-4949/safelab-mobile-app` · tag `av2-v2.5.3`.

## Licensing

Coursework prototype derived from the SafeLab interface assets. See `LICENSE`.
