import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/identity_access/infrastructure/bootstrap_reader.dart';
import 'package:safelab_flutter_app/shared/domain/workspace.dart';

Map<String, dynamic> _bootstrap(String role) => {
  'currentUser': {'id': 'u1', 'role': role, 'organizationId': 'org-1'},
  'sensors': [
    {'id': 's1', 'organizationId': 'org-1', 'value': 3.5, 'name': 'First'},
    {'id': 's2', 'organizationId': 'org-2'},
    'not a record',
    {'id': 's3', 'organizationId': 'org-1', 'value': 'Closed'},
  ],
  'alerts': null,
};

void main() {
  test('keeps the records of the organization, in order', () {
    final workspace = readWorkspace(_bootstrap('labTechnician'));
    final sensors = workspace.of(RecordCollection.sensors);

    expect(sensors.map((s) => s.id), ['s1', 's3']);
    expect(sensors.first.fields.keys, [
      'id',
      'organizationId',
      'value',
      'name',
    ]);
    expect(sensors.first.text('value'), '3.5');
    expect(sensors.last.text('value'), 'Closed');
    expect(sensors.last.text('name'), isEmpty);
  });

  test('gives empty lists for what the server does not send', () {
    final workspace = readWorkspace(_bootstrap('labTechnician'));

    expect(workspace.of(RecordCollection.alerts), isEmpty);
    expect(workspace.of(RecordCollection.reports), isEmpty);
  });

  test('does not limit a platform administrator to one organization', () {
    final workspace = readWorkspace(_bootstrap('platformAdmin'));

    expect(workspace.of(RecordCollection.sensors), hasLength(3));
  });
}
