import 'package:flutter/material.dart';

import 'alerts_incidents/infrastructure/alerts_api.dart';
import 'app/app.dart';
import 'app/services.dart';
import 'environmental_compliance/infrastructure/compliance_api.dart';
import 'equipment_maintenance/infrastructure/maintenance_api.dart';
import 'facility_assets/infrastructure/assets_api.dart';
import 'identity_access/application/session_service.dart';
import 'identity_access/infrastructure/administration_api.dart';
import 'identity_access/infrastructure/identity_api.dart';
import 'identity_access/infrastructure/registration_api.dart';
import 'remote_actuation/infrastructure/remote_api.dart';
import 'reporting_analytics/infrastructure/reports_api.dart';
import 'sensor_monitoring/infrastructure/sensors_api.dart';
import 'shared/application/preferences_store.dart';
import 'shared/infrastructure/database/sqflite_offline_cache.dart';
import 'shared/infrastructure/database/sqflite_preferences_store.dart';
import 'shared/infrastructure/http/safelab_api_client.dart';
import 'user_profiles/infrastructure/profile_api.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferencesStore = SqflitePreferencesStore();
  // Loaded before the first frame to avoid a flash of the default theme.
  final preferences = await loadPreferencesOrDefault(preferencesStore);
  runApp(
    SafeLabApp(
      createServices: _createServices,
      preferencesStore: preferencesStore,
      preferences: preferences,
    ),
  );
}

/// Builds the services over the SafeLab API. The client reads the token from the
/// session on each request, so it is kept in one place, in memory.
SafeLabServices _createServices(String Function() languageTag) {
  late final SessionService session;
  final client = SafeLabApiClient(
    accessToken: () => session.accessToken,
    languageTag: languageTag,
  );
  session = SessionService(IdentityApi(client));
  return SafeLabServices(
    session: session,
    offlineCache: SqfliteOfflineCache(),
    alerts: AlertsApi(client),
    compliance: ComplianceApi(client),
    remote: RemoteApi(client),
    assets: AssetsApi(client),
    sensors: SensorsApi(client),
    maintenance: MaintenanceApi(client),
    reports: ReportsApi(client),
    registration: RegistrationApi(client),
    administration: AdministrationApi(client),
    profile: ProfileApi(client),
  );
}
