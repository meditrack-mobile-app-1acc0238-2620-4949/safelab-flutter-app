/// Appearance and language chosen on this device.
///
/// They belong to the device, not to an account: signing out keeps them.
class AppPreferences {
  const AppPreferences({this.darkMode = false, this.spanish = false});

  final bool darkMode;
  final bool spanish;

  AppPreferences copyWith({bool? darkMode, bool? spanish}) => AppPreferences(
    darkMode: darkMode ?? this.darkMode,
    spanish: spanish ?? this.spanish,
  );
}

/// Port to the storage of [AppPreferences].
abstract interface class PreferencesStore {
  Future<AppPreferences> load();

  Future<void> save(AppPreferences preferences);
}

/// Loads the preferences, falling back to the light theme in English so that a
/// storage failure never prevents the app from starting.
Future<AppPreferences> loadPreferencesOrDefault(PreferencesStore store) async {
  try {
    return await store.load();
  } catch (_) {
    return const AppPreferences();
  }
}

/// Saves the preferences. A storage failure is reported to [onError] instead of
/// being thrown: the choice still holds until the app closes.
Future<void> savePreferencesSafely(
  PreferencesStore store,
  AppPreferences preferences, {
  required void Function(Object error) onError,
}) async {
  try {
    await store.save(preferences);
  } catch (error) {
    onError(error);
  }
}
