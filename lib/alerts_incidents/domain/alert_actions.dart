import '../../shared/domain/data_record.dart';
import '../../shared/domain/session_user.dart';
import 'alert_rules.dart';

enum AlertAction { acknowledge, resolve, escalate }

enum IncidentAction { investigate, resolve, close }

/// What [user] may do with an alert in its current status.
List<AlertAction> alertActions(DataRecord alert, SessionUser user) => [
  if (alert.status == 'active' && user.can(Permissions.alertsAcknowledge))
    AlertAction.acknowledge,
  if (!const {'resolved', 'closed'}.contains(alert.status) &&
      user.can(Permissions.incidentsResolve))
    AlertAction.resolve,
  // The server cannot escalate from an account without a company.
  if (requiresAttention(alert) &&
      user.can(Permissions.incidentsCreate) &&
      !user.isPlatformAdmin)
    AlertAction.escalate,
];

/// What [user] may do with an incident in its current status.
List<IncidentAction> incidentActions(DataRecord incident, SessionUser user) => [
  if (user.can(Permissions.incidentsResolve)) ...[
    if (incident.status == 'open') IncidentAction.investigate,
    if (isOpenIncident(incident)) IncidentAction.resolve,
    if (incident.status == 'resolved') IncidentAction.close,
  ],
];
