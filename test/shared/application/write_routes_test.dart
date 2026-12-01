import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/alerts_incidents/domain/alert_actions.dart';
import 'package:safelab_flutter_app/alerts_incidents/domain/new_incident.dart';
import 'package:safelab_flutter_app/equipment_maintenance/domain/maintenance_input.dart';
import 'package:safelab_flutter_app/facility_assets/domain/asset_input.dart';
import 'package:safelab_flutter_app/identity_access/domain/registration.dart';
import 'package:safelab_flutter_app/remote_actuation/domain/remote_command.dart';
import 'package:safelab_flutter_app/sensor_monitoring/domain/sensor_input.dart';
import 'package:safelab_flutter_app/user_profiles/domain/profile_changes.dart';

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

  test('equipment', () async {
    final assets = fakeServices(api: api).assets;
    AssetChanges changes({Assignment? assignment, String inspection = ''}) =>
        AssetChanges(
          name: 'Freezer',
          category: 'Cold Storage',
          storageUnit: 'Local',
          location: 'Room 1',
          facilityId: 'fac-1',
          status: 'warning',
          lastInspection: inspection,
          assignment: assignment,
        );

    await assets.create(
      const NewAsset(
        name: 'Freezer',
        facilityId: 'fac-1',
        location: 'Room 1',
        responsible: 'Ana',
        responsibleUserId: 'user-1',
      ),
    );
    await assets.create(const NewAsset(name: 'Rack', facilityId: 'fac-1'));
    await assets.update('a1', changes());
    await assets.update(
      'a1',
      changes(assignment: (userId: null), inspection: '2026-11-30'),
    );
    await assets.delete('a1');

    const base = '/facilityassets/assets';
    const fields =
        '"name":"Freezer","category":"Cold Storage","storageUnit":"Local",'
        '"location":"Room 1","facilityId":"fac-1","status":"warning"';
    expect(api.requests, [
      'POST $base {"name":"Freezer","category":"Cold Storage",'
          '"facilityId":"fac-1","storageUnit":"Local","location":"Room 1",'
          '"status":"compliant","responsible":"Ana",'
          '"responsibleUserId":"user-1"}',
      'POST $base {"name":"Rack","category":"Cold Storage",'
          '"facilityId":"fac-1","storageUnit":"Local","location":"",'
          '"status":"compliant","responsible":""}',
      'PATCH $base/a1 {$fields}',
      'PATCH $base/a1 {$fields,"lastInspection":"2026-11-30",'
          '"responsibleUserId":null}',
      'DELETE $base/a1',
    ]);
  });

  test('sensors', () async {
    final sensors = fakeServices(api: api).sensors;

    await sensors.create(
      const NewSensor(
        name: 'Probe',
        code: 'SEN-1',
        facilityId: 'fac-1',
        assetId: 'a1',
      ),
    );
    await sensors.configure(
      's1',
      const SensorChanges(
        name: 'Probe',
        code: 'SEN-1',
        unit: '°C',
        min: 2.5,
        max: 8.5,
      ),
    );
    await sensors.recordReading('s1', 9.5);
    await sensors.delete('s1');

    const base = '/sensormonitoring/sensors';
    expect(api.requests, [
      'POST $base {"name":"Probe","code":"SEN-1","type":"temperature",'
          '"unit":"°C","value":4,"min":2,"max":8,"connection":"online",'
          '"status":"normal","facilityId":"fac-1","assetId":"a1"}',
      'PATCH $base/s1 {"name":"Probe","code":"SEN-1","unit":"°C",'
          '"min":2.5,"max":8.5}',
      'PATCH $base/s1/reading {"value":9.5}',
      'DELETE $base/s1',
    ]);
  });

  test('maintenance, incidents and reports', () async {
    final services = fakeServices(api: api);

    await services.maintenance.create(
      const NewMaintenance(
        type: 'Calibration',
        notes: 'Yearly',
        date: '2026-12-01',
        equipmentId: 'a1',
        responsible: 'Ana',
        facilityId: 'fac-1',
      ),
    );
    await services.maintenance.update(
      'm1',
      const MaintenanceChanges(
        status: 'completed',
        notes: 'Done',
        responsible: 'Ana',
      ),
    );
    await services.alerts.createIncident(
      const NewIncident(
        title: 'Spill',
        description: 'Reagent spill',
        facilityId: 'fac-1',
      ),
    );
    await services.reports.create(title: 'Weekly', facilityId: 'fac-1');

    const records = '/equipmentmaintenance/records';
    expect(api.requests, [
      'POST $records {"type":"Calibration","notes":"Yearly",'
          '"date":"2026-12-01","equipmentId":"a1","status":"Scheduled",'
          '"responsible":"Ana","facilityId":"fac-1"}',
      'PATCH $records/m1 {"status":"completed","notes":"Done",'
          '"responsible":"Ana"}',
      'POST /alertsincidents/incidents {"title":"Spill",'
          '"description":"Reagent spill","facilityId":"fac-1",'
          '"severity":"warning","status":"open","code":"INC-NEW"}',
      'POST /reportinganalytics/reports {"title":"Weekly",'
          '"type":"Operational","format":"CSV","status":"ready",'
          '"facilityId":"fac-1"}',
    ]);
  });

  test('registrations are sent without a session', () async {
    final registration = fakeServices(api: api).registration;
    api.answer = const {'userId': 'user-9'};

    final company = await registration.registerCompany(
      const CompanyRegistration(
        companyName: 'Test Laboratory',
        ruc: '20123456789',
        segment: 'laboratory',
        corporateEmail: 'office@example.test',
        firstName: 'Ana',
        lastName: 'Rojas',
        phone: '999888777',
        email: 'ana@example.test',
        password: 'Invented123@',
      ),
    );
    api.answer = const {};
    final invited = await registration.registerInvited(
      const InvitationRegistration(
        code: 'CODE1',
        firstName: 'Ana',
        lastName: 'Rojas',
        phone: '999888777',
        password: 'Invented123@',
      ),
    );

    expect(company, 'user-9');
    expect(invited, 'Pending');
    expect(api.authorizations, [false, false]);
    const person =
        '"firstName":"Ana","lastName":"Rojas","phone":"999888777",'
        '"password":"Invented123@"';
    expect(api.requests, [
      'POST /auth/register/company {$person,'
          '"companyName":"Test Laboratory","ruc":"20123456789",'
          '"segment":"laboratory","corporateEmail":"office@example.test",'
          '"email":"ana@example.test"}',
      'POST /auth/register/invitation {$person,"code":"CODE1"}',
    ]);
  });

  test('profile and company administration', () async {
    final services = fakeServices(api: api);

    await services.profile.update(
      const ProfileChanges(
        firstName: 'Ana',
        lastName: 'Rojas',
        phone: '999888777',
      ),
    );
    await services.profile.update(
      const ProfileChanges(
        firstName: 'Ana',
        lastName: 'Rojas',
        phone: '999888777',
        age: '30',
        city: 'Lima',
        jobTitle: 'Analyst',
      ),
    );
    api.answer = const {'code': 'NEWCODE'};
    final code = await services.administration.invite(
      'org-1',
      email: 'new@example.test',
      role: 'labTechnician',
      facilityIds: ['fac-1'],
    );
    await services.administration.cancelInvitation('org-1', 'inv-1');
    await services.administration.setPermissions('org-1', 'u1', [
      'assets.view',
    ]);
    await services.administration.setAssignments(
      'org-1',
      'u1',
      facilityIds: ['fac-1'],
      resourceIds: ['a1'],
    );

    expect(code, 'NEWCODE');
    expect(api.authorizations, everyElement(isTrue));
    const organization = '/identityaccess/organizations/org-1';
    expect(api.requests, [
      'PATCH /userprofiles/me {"firstName":"Ana","lastName":"Rojas",'
          '"phone":"999888777","city":"","jobTitle":""}',
      'PATCH /userprofiles/me {"firstName":"Ana","lastName":"Rojas",'
          '"phone":"999888777","city":"Lima","jobTitle":"Analyst","age":30}',
      'POST $organization/invitations {"email":"new@example.test",'
          '"role":"labTechnician","facilityIds":["fac-1"],"resourceIds":[]}',
      'POST $organization/invitations/inv-1/cancel {}',
      'PUT $organization/users/u1/permissions {"permissions":["assets.view"]}',
      'PATCH $organization/users/u1/assignments {"facilityIds":["fac-1"],'
          '"resourceIds":["a1"]}',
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
