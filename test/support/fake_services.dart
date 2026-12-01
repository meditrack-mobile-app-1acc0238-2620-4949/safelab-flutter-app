import 'package:safelab_flutter_app/alerts_incidents/infrastructure/alerts_api.dart';
import 'package:safelab_flutter_app/app/services.dart';
import 'package:safelab_flutter_app/environmental_compliance/infrastructure/compliance_api.dart';
import 'package:safelab_flutter_app/equipment_maintenance/infrastructure/maintenance_api.dart';
import 'package:safelab_flutter_app/facility_assets/infrastructure/assets_api.dart';
import 'package:safelab_flutter_app/identity_access/application/session_service.dart';
import 'package:safelab_flutter_app/identity_access/infrastructure/administration_api.dart';
import 'package:safelab_flutter_app/identity_access/infrastructure/registration_api.dart';
import 'package:safelab_flutter_app/remote_actuation/infrastructure/remote_api.dart';
import 'package:safelab_flutter_app/reporting_analytics/infrastructure/reports_api.dart';
import 'package:safelab_flutter_app/sensor_monitoring/infrastructure/sensors_api.dart';
import 'package:safelab_flutter_app/user_profiles/infrastructure/profile_api.dart';

import 'fake_api_client.dart';
import 'fake_identity_gateway.dart';
import 'fake_offline_cache.dart';

/// The services of the app over simulated data. Writes go through the real
/// adapters, so that [api] records their routes and bodies.
SafeLabServices fakeServices({
  FakeIdentityGateway? gateway,
  FakeApiClient? api,
  FakeOfflineCache? cache,
}) {
  final client = api ?? FakeApiClient();
  return SafeLabServices(
    session: SessionService(gateway ?? FakeIdentityGateway()),
    offlineCache: cache ?? FakeOfflineCache(),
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
