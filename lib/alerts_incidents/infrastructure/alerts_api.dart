import '../../shared/application/api_client.dart';
import '../application/alerts_gateway.dart';
import '../domain/alert_actions.dart';
import '../domain/new_incident.dart';

/// [AlertsGateway] over the SafeLab API, with the notes the Android app sends.
class AlertsApi implements AlertsGateway {
  const AlertsApi(this._client);

  final ApiClient _client;

  @override
  Future<void> changeAlert(String alertId, AlertAction action) => _post(
    'alerts/${Uri.encodeComponent(alertId)}/${action.name}',
    switch (action) {
      AlertAction.acknowledge => 'Acknowledged from SafeLab Mobile',
      AlertAction.resolve => 'Resolved from SafeLab Mobile',
      AlertAction.escalate => 'Escalated from SafeLab Mobile',
    },
  );

  @override
  Future<void> changeIncident(String incidentId, IncidentAction action) =>
      _post(
        'incidents/${Uri.encodeComponent(incidentId)}/${action.name}',
        'Changed from SafeLab Mobile: ${action.name}',
      );

  @override
  Future<void> createIncident(NewIncident incident) => _client.send(
    ApiMethod.post,
    '/alertsincidents/incidents',
    body: {
      'title': incident.title,
      'description': incident.description,
      'facilityId': incident.facilityId,
      'severity': 'warning',
      'status': 'open',
      'code': 'INC-NEW',
    },
  );

  Future<void> _post(String path, String notes) => _client.send(
    ApiMethod.post,
    '/alertsincidents/$path',
    body: {'notes': notes},
  );
}
