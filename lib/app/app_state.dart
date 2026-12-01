import '../identity_access/application/session_service.dart';
import '../shared/application/preferences_store.dart';
import '../shared/domain/session_user.dart';
import '../shared/domain/workspace.dart';

/// State shared by the screens: the data of the signed-in user and the
/// preferences.
///
/// It never changes. Each operation returns the next state, which `SafeLabApp`
/// keeps with `setState`. The access token is not part of it.
class SafeLabState {
  const SafeLabState({
    this.preferences = const AppPreferences(),
    this.workspace,
    this.sessionEnd,
  });

  final AppPreferences preferences;

  /// `null` while signed out.
  final Workspace? workspace;

  /// Why the server ended the last session, until another one starts.
  final SessionExpired? sessionEnd;

  SessionUser? get user => workspace?.user;
  bool get darkMode => preferences.darkMode;
  bool get spanish => preferences.spanish;

  /// Language of the messages sent by the server.
  String get languageTag => spanish ? 'es-419' : 'en-US';

  String t(String en, String es) => spanish ? es : en;

  SafeLabState withThemeToggled() =>
      _withPreferences(preferences.copyWith(darkMode: !darkMode));

  SafeLabState withLanguageToggled() =>
      _withPreferences(preferences.copyWith(spanish: !spanish));

  /// Starts a session, or replaces its data with newer data.
  SafeLabState signedInWith(Workspace workspace) =>
      SafeLabState(preferences: preferences, workspace: workspace);

  /// Preferences belong to the device and are kept.
  SafeLabState signedOut({SessionExpired? reason}) =>
      SafeLabState(preferences: preferences, sessionEnd: reason);

  SafeLabState _withPreferences(AppPreferences preferences) => SafeLabState(
    preferences: preferences,
    workspace: workspace,
    sessionEnd: sessionEnd,
  );
}
