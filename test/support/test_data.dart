import 'package:safelab_flutter_app/shared/domain/data_record.dart';
import 'package:safelab_flutter_app/shared/domain/session_user.dart';
import 'package:safelab_flutter_app/shared/domain/workspace.dart';

import 'test_users.dart';

DataRecord record(String id, [Map<String, Object?> fields = const {}]) =>
    DataRecord({'id': id, ...fields});

DataRecord sensor(
  String id,
  String name, {
  String status = 'normal',
  String connection = 'online',
  Object value = 4,
}) => record(id, {
  'code': 'SEN-$id',
  'name': name,
  'unit': '°C',
  'value': value,
  'status': status,
  'connection': connection,
});

DataRecord alert(String id, String status) => record(id, {
  'title': 'Alert $id',
  'message': 'Invented message $id',
  'status': status,
});

/// Invented records. Dashboard: 3 sensors, 2 online, 2 pieces of equipment,
/// 3 alerts requiring attention and 2 open incidents.
Map<RecordCollection, List<DataRecord>> testRecords() => {
  RecordCollection.sensors: [
    sensor('1', 'Freezer probe', value: 3.8),
    sensor('2', 'Room humidity', status: 'out-of-range', value: 91),
    sensor(
      '3',
      'Storage door',
      status: 'disconnected',
      connection: 'offline',
      value: 'Closed',
    ),
  ],
  RecordCollection.assets: [
    record('a1', {
      'name': 'Reagent Freezer',
      'category': 'Cold Storage',
      'location': 'Room 1',
      'status': 'compliant',
    }),
    record('a2', {
      'name': 'Sample Rack',
      'category': 'Storage',
      'location': 'Room 2',
      'status': 'critical',
    }),
  ],
  RecordCollection.alerts: [
    alert('A', 'active'),
    alert('B', 'acknowledged'),
    alert('C', 'resolved'),
    alert('D', 'active'),
    alert('E', 'resolved'),
  ],
  RecordCollection.incidents: [
    record('i1', {'title': 'Door left open', 'status': 'open'}),
    record('i2', {'title': 'Power cut', 'status': 'investigating'}),
    record('i3', {'title': 'Old case', 'status': 'closed'}),
  ],
  RecordCollection.maintenanceRecords: [
    record('m1', {
      'type': 'Calibration',
      'date': '2026-11-20',
      'status': 'Completed',
    }),
  ],
};

Workspace testWorkspace({
  SessionUser? user,
  Map<RecordCollection, List<DataRecord>>? records,
}) => Workspace(user: user ?? testUser(), records: records ?? testRecords());
