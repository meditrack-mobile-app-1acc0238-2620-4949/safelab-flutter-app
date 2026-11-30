import '../shared/application/preferences_store.dart';
import '../shared/domain/session_user.dart';

/// State shared by the screens: the signed-in user and the preferences.
///
/// It never changes. Each operation returns the next state, which `SafeLabApp`
/// keeps with `setState`. The access token is not part of it.
class SafeLabState {
  const SafeLabState({this.preferences = const AppPreferences(), this.user});

  final AppPreferences preferences;

  /// `null` while signed out.
  final SessionUser? user;

  bool get darkMode => preferences.darkMode;
  bool get spanish => preferences.spanish;

  /// Language of the messages sent by the server.
  String get languageTag => spanish ? 'es-419' : 'en-US';

  String t(String en, String es) => spanish ? es : en;

  SafeLabState withThemeToggled() =>
      _withPreferences(preferences.copyWith(darkMode: !darkMode));

  SafeLabState withLanguageToggled() =>
      _withPreferences(preferences.copyWith(spanish: !spanish));

  SafeLabState signedInAs(SessionUser user) =>
      SafeLabState(preferences: preferences, user: user);

  /// Preferences belong to the device and are kept.
  SafeLabState signedOut() => SafeLabState(preferences: preferences);

  SafeLabState _withPreferences(AppPreferences preferences) =>
      SafeLabState(preferences: preferences, user: user);
}
