import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/alerts_incidents/domain/alert_actions.dart';
import 'package:safelab_flutter_app/remote_actuation/domain/remote_command.dart';

import '../../support/fake_api_client.dart';
import '../../support/fake_services.dart';

/// Routes and bodies of the changes, as the Android app sends them.
void main() {
  late FakeApiClient api;

  setUp(() => api = FakeApiClient());

  test('alerts and incidents', () async {
    final alerts = fakeServices(api: api).alerts;

    for (final action in AlertAction.values) {
      await alerts.changeAlert('alert-1', action);
    }
    for (final action in IncidentAction.values) {
      await alerts.changeIncident('inc-1', action);
    }

    const base = 'POST /alertsincidents';
    expect(api.requests, [
      '$base/alerts/alert-1/acknowledge {"notes":"Acknowledged from SafeLab Mobile"}',
      '$base/alerts/alert-1/resolve {"notes":"Resolved from SafeLab Mobile"}',
      '$base/alerts/alert-1/escalate {"notes":"Escalated from SafeLab Mobile"}',
      '$base/incidents/inc-1/investigate {"notes":"Changed from SafeLab Mobile: investigate"}',
      '$base/incidents/inc-1/resolve {"notes":"Changed from SafeLab Mobile: resolve"}',
      '$base/incidents/inc-1/close {"notes":"Changed from SafeLab Mobile: close"}',
    ]);
  });

  test('rules and remote commands', () async {
    final services = fakeServices(api: api);

    await services.compliance.setRuleStatus('rule-1', 'paused');
    for (final command in RemoteCommand.values) {
      await services.remote.send('act-1', command);
    }

    const actuator = 'POST /remoteactuation/actuators/act-1/commands';
    expect(api.requests, [
      'PATCH /environmentalcompliance/rules/rule-1 {"status":"paused"}',
      '$actuator {"command":"Start"}',
      '$actuator {"command":"Stop"}',
      '$actuator {"command":"Reset"}',
    ]);
  });

  test('an identifier cannot change the route', () async {
    await fakeServices(
      api: api,
    ).alerts.changeAlert('a/b?c', AlertAction.resolve);

    expect(
      api.requests.single,
      startsWith('POST /alertsincidents/alerts/a%2Fb%3Fc/resolve '),
    );
  });
}
