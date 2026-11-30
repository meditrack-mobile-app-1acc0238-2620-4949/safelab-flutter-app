import 'package:flutter/material.dart';

import 'app/app.dart';
import 'identity_access/application/session_service.dart';
import 'identity_access/infrastructure/identity_api.dart';
import 'shared/application/preferences_store.dart';
import 'shared/infrastructure/database/sqflite_preferences_store.dart';
import 'shared/infrastructure/http/safelab_api_client.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferencesStore = SqflitePreferencesStore();
  // Loaded before the first frame to avoid a flash of the default theme.
  final preferences = await loadPreferencesOrDefault(preferencesStore);
  runApp(
    SafeLabApp(
      createSession: _createSession,
      preferencesStore: preferencesStore,
      preferences: preferences,
    ),
  );
}

/// Builds the session over the SafeLab API. The client reads the token from the
/// session on each request, so it is kept in one place, in memory.
SessionService _createSession(String Function() languageTag) {
  late final SessionService session;
  final client = SafeLabApiClient(
    accessToken: () => session.accessToken,
    languageTag: languageTag,
  );
  return session = SessionService(IdentityApi(client));
}
