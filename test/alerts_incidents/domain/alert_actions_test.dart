import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/alerts_incidents/domain/alert_actions.dart';

import '../../support/test_data.dart';
import '../../support/test_users.dart';

void main() {
  final coordinator = testUser(role: 'bioclinicalCoordinator');
  final technician = testUser(role: 'labTechnician');

  test('alert actions follow the status and the permissions', () {
    List<AlertAction> of(String status) =>
        alertActions(alert('A', status), coordinator);

    expect(of('active'), [
      AlertAction.acknowledge,
      AlertAction.resolve,
      AlertAction.escalate,
    ]);
    expect(of('acknowledged'), [AlertAction.resolve, AlertAction.escalate]);
    expect(of('escalated'), [AlertAction.resolve]);
    expect(of('resolved'), isEmpty);
    expect(of('closed'), isEmpty);
    expect(alertActions(alert('A', 'active'), technician), [
      AlertAction.escalate,
    ]);
    expect(
      alertActions(alert('A', 'active'), testUser(permissions: const {})),
      isEmpty,
    );
  });

  test('incident actions follow the status and the permission', () {
    List<IncidentAction> of(String status) =>
        incidentActions(record('i', {'status': status}), coordinator);

    expect(of('open'), [IncidentAction.investigate, IncidentAction.resolve]);
    expect(of('investigating'), [IncidentAction.resolve]);
    expect(of('in_progress'), [IncidentAction.resolve]);
    expect(of('resolved'), [IncidentAction.close]);
    expect(of('closed'), isEmpty);
    expect(
      incidentActions(record('i', {'status': 'open'}), technician),
      isEmpty,
    );
  });
}
