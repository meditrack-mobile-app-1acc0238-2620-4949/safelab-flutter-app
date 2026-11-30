import 'package:flutter/foundation.dart';

import '../core/demo_store.dart';
import '../shared/application/preferences_store.dart';

class SafeLabState extends ChangeNotifier {
  SafeLabState(
    this.store, {
    required this._preferencesStore,
    this._preferences = const AppPreferences(),
  });

  final DemoStore store;
  final PreferencesStore _preferencesStore;
  AppPreferences _preferences;
  Map<String, dynamic>? _currentUser;

  bool get darkMode => _preferences.darkMode;
  bool get spanish => _preferences.spanish;
  Map<String, dynamic>? get user => _currentUser;
  bool get signedIn => _currentUser != null;
  bool get isPlatform => _currentUser?['role'] == 'platformAdmin';
  String? get organizationId => _currentUser?['organizationId'] as String?;
  String get organizationName =>
      field(_currentUser ?? {}, 'organization', 'SafeLab');

  String t(String en, String es) => spanish ? es : en;

  /// This is intentionally NOT authentication. The offline prototype simply
  /// selects one fictional record; any nonempty password is accepted.
  bool signIn(String identifier, String password) {
    if (password.isEmpty) return false;
    final account = store.findAccount(identifier);
    if (account == null) return false;
    _currentUser = Map<String, dynamic>.from(account);
    notifyListeners();
    return true;
  }

  void signOut() {
    _currentUser = null;
    notifyListeners();
  }

  Future<void> toggleTheme() =>
      _changePreferences(_preferences.copyWith(darkMode: !darkMode));

  Future<void> toggleLanguage() =>
      _changePreferences(_preferences.copyWith(spanish: !spanish));

  /// Applies the change at once and then stores it. If storing fails, the
  /// change still holds until the app closes.
  Future<void> _changePreferences(AppPreferences preferences) async {
    _preferences = preferences;
    notifyListeners();
    try {
      await _preferencesStore.save(preferences);
    } catch (error) {
      debugPrint('Preferences were not saved: $error');
    }
  }

  void updateProfile({
    required String firstName,
    required String lastName,
    required String phone,
  }) {
    if (_currentUser == null) return;
    _currentUser = {
      ..._currentUser!,
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      'fullName': '${firstName.trim()} ${lastName.trim()}'.trim(),
      'phone': phone.trim(),
      'initials':
          '${firstName.trim().isNotEmpty ? firstName.trim()[0] : ''}${lastName.trim().isNotEmpty ? lastName.trim()[0] : ''}'
              .toUpperCase(),
    };
    notifyListeners();
  }
}
