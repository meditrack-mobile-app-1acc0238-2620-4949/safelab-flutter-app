import '../alerts_incidents/application/alerts_gateway.dart';
import '../environmental_compliance/application/compliance_gateway.dart';
import '../equipment_maintenance/application/maintenance_gateway.dart';
import '../facility_assets/application/assets_gateway.dart';
import '../identity_access/application/administration_gateway.dart';
import '../identity_access/application/registration_gateway.dart';
import '../identity_access/application/session_service.dart';
import '../remote_actuation/application/remote_gateway.dart';
import '../reporting_analytics/application/reports_gateway.dart';
import '../sensor_monitoring/application/sensors_gateway.dart';
import '../shared/application/offline_cache.dart';
import '../user_profiles/application/profile_gateway.dart';

/// What the app needs from the outside world.
class SafeLabServices {
  const SafeLabServices({
    required this.session,
    required this.offlineCache,
    required this.alerts,
    required this.compliance,
    required this.remote,
    required this.assets,
    required this.sensors,
    required this.maintenance,
    required this.reports,
    required this.registration,
    required this.administration,
    required this.profile,
  });

  final SessionService session;
  final OfflineCache offlineCache;
  final AlertsGateway alerts;
  final ComplianceGateway compliance;
  final RemoteGateway remote;
  final AssetsGateway assets;
  final SensorsGateway sensors;
  final MaintenanceGateway maintenance;
  final ReportsGateway reports;
  final RegistrationGateway registration;
  final AdministrationGateway administration;
  final ProfileGateway profile;
}
