import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/demo_store.dart';
import 'shared/application/preferences_store.dart';
import 'shared/infrastructure/database/sqflite_preferences_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferencesStore = SqflitePreferencesStore();
  // Loaded before the first frame to avoid a flash of the default theme.
  final preferences = await loadPreferencesOrDefault(preferencesStore);
  final store = await DemoStore.load();
  runApp(
    SafeLabApp(
      store: store,
      preferencesStore: preferencesStore,
      preferences: preferences,
    ),
  );
}
