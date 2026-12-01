import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../application/preferences_store.dart';

/// [PreferencesStore] in its own SQLite database, apart from any cached data, so
/// that clearing a session never removes the preferences.
class SqflitePreferencesStore implements PreferencesStore {
  static const _fileName = 'safelab_preferences.db';
  static const _table = 'preferences';
  static const _themeKey = 'theme';
  static const _languageKey = 'language';

  Future<Database>? _database;

  @override
  Future<AppPreferences> load() async {
    final database = await _open();
    final values = {
      for (final row in await database.query(_table))
        row['key'] as String: row['value'] as String,
    };
    return AppPreferences(
      darkMode: values[_themeKey] == 'dark',
      spanish: values[_languageKey] == 'es',
    );
  }

  @override
  Future<void> save(AppPreferences preferences) async {
    final database = await _open();
    final batch = database.batch();
    final values = {
      _themeKey: preferences.darkMode ? 'dark' : 'light',
      _languageKey: preferences.spanish ? 'es' : 'en',
    };
    for (final MapEntry(:key, :value) in values.entries) {
      batch.insert(_table, {
        'key': key,
        'value': value,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<Database> _open() async {
    try {
      return await (_database ??= _create());
    } catch (_) {
      // Allows a later call to try again.
      _database = null;
      rethrow;
    }
  }

  Future<Database> _create() async => openDatabase(
    join(await getDatabasesPath(), _fileName),
    version: 1,
    onCreate: (database, _) => database.execute(
      'CREATE TABLE $_table (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
    ),
  );
}
