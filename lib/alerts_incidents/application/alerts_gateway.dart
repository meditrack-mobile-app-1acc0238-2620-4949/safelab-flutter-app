import '../domain/alert_actions.dart';

/// Port for the changes of alerts and incidents.
abstract interface class AlertsGateway {
  Future<void> changeAlert(String alertId, AlertAction action);

  Future<void> changeIncident(String incidentId, IncidentAction action);
}
