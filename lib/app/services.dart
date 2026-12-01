import '../alerts_incidents/application/alerts_gateway.dart';
import '../environmental_compliance/application/compliance_gateway.dart';
import '../identity_access/application/session_service.dart';
import '../remote_actuation/application/remote_gateway.dart';
import '../shared/application/offline_cache.dart';

/// What the app needs from the outside world.
class SafeLabServices {
  const SafeLabServices({
    required this.session,
    required this.offlineCache,
    required this.alerts,
    required this.compliance,
    required this.remote,
  });

  final SessionService session;
  final OfflineCache offlineCache;
  final AlertsGateway alerts;
  final ComplianceGateway compliance;
  final RemoteGateway remote;
}
