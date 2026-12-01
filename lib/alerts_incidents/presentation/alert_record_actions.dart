import '../../shared/domain/data_record.dart';
import '../../shared/domain/session_user.dart';
import '../../shared/presentation/record_action.dart';
import '../application/alerts_gateway.dart';
import '../domain/alert_actions.dart';

List<RecordAction> alertRecordActions(
  DataRecord alert,
  SessionUser user,
  AlertsGateway gateway,
) => [
  for (final action in alertActions(alert, user))
    RecordAction(
      labelEn: switch (action) {
        AlertAction.acknowledge => 'Acknowledge',
        AlertAction.resolve => 'Resolve alert',
        AlertAction.escalate => 'Escalate',
      },
      labelEs: switch (action) {
        AlertAction.acknowledge => 'Reconocer',
        AlertAction.resolve => 'Resolver alerta',
        AlertAction.escalate => 'Escalar',
      },
      send: () => gateway.changeAlert(alert.id, action),
    ),
];

List<RecordAction> incidentRecordActions(
  DataRecord incident,
  SessionUser user,
  AlertsGateway gateway,
) => [
  for (final action in incidentActions(incident, user))
    RecordAction(
      labelEn: switch (action) {
        IncidentAction.investigate => 'Investigate',
        IncidentAction.resolve => 'Resolve incident',
        IncidentAction.close => 'Close incident',
      },
      labelEs: switch (action) {
        IncidentAction.investigate => 'Investigar',
        IncidentAction.resolve => 'Resolver incidente',
        IncidentAction.close => 'Cerrar incidente',
      },
      send: () => gateway.changeIncident(incident.id, action),
    ),
];
