import 'package:safelab_flutter_app/shared/application/preferences_store.dart';

/// In-memory [PreferencesStore]; SQLite is not available in widget tests.
class FakePreferencesStore implements PreferencesStore {
  FakePreferencesStore({
    this.saved = const AppPreferences(),
    this.failing = false,
  });

  AppPreferences saved;
  final bool failing;

  @override
  Future<AppPreferences> load() async {
    if (failing) throw StateError('Storage unavailable');
    return saved;
  }

  @override
  Future<void> save(AppPreferences preferences) async {
    if (failing) throw StateError('Storage unavailable');
    saved = preferences;
  }
}
