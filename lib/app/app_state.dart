import '../core/demo_store.dart';
import '../shared/application/preferences_store.dart';

/// Values typed in the profile form.
typedef ProfileDraft = ({String firstName, String lastName, String phone});

/// State shared by the screens: the signed-in user and the preferences.
///
/// It never changes. Each operation returns the next state, which `SafeLabApp`
/// keeps with `setState`.
class SafeLabState {
  const SafeLabState({
    required this.store,
    this.preferences = const AppPreferences(),
    this.user,
  });

  final DemoStore store;
  final AppPreferences preferences;

  /// `null` while signed out.
  final Map<String, dynamic>? user;

  bool get darkMode => preferences.darkMode;
  bool get spanish => preferences.spanish;
  bool get signedIn => user != null;
  bool get isPlatform => user?['role'] == 'platformAdmin';
  String? get organizationId => user?['organizationId'] as String?;
  String get organizationName => field(user ?? {}, 'organization', 'SafeLab');

  String t(String en, String es) => spanish ? es : en;

  SafeLabState withThemeToggled() =>
      _withPreferences(preferences.copyWith(darkMode: !darkMode));

  SafeLabState withLanguageToggled() =>
      _withPreferences(preferences.copyWith(spanish: !spanish));

  /// This is intentionally NOT authentication. The offline prototype simply
  /// selects one fictional record; any nonempty password is accepted.
  /// Returns `null` if the sign-in is rejected.
  SafeLabState? signIn(String identifier, String password) {
    if (password.isEmpty) return null;
    final account = store.findAccount(identifier);
    return account == null ? null : _withUser(account);
  }

  SafeLabState signOut() => _withUser(null);

  /// Returns `null` if nobody is signed in or a name is blank.
  SafeLabState? withProfile(ProfileDraft draft) {
    final current = user;
    final firstName = draft.firstName.trim();
    final lastName = draft.lastName.trim();
    if (current == null || firstName.isEmpty || lastName.isEmpty) return null;
    return _withUser({
      ...current,
      'firstName': firstName,
      'lastName': lastName,
      'fullName': '$firstName $lastName',
      'phone': draft.phone.trim(),
      'initials': '${firstName[0]}${lastName[0]}'.toUpperCase(),
    });
  }

  SafeLabState _withPreferences(AppPreferences preferences) =>
      SafeLabState(store: store, preferences: preferences, user: user);

  SafeLabState _withUser(Map<String, dynamic>? user) => SafeLabState(
    store: store,
    preferences: preferences,
    user: user == null ? null : Map.unmodifiable(user),
  );
}
