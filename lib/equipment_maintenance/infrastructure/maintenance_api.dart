import '../../shared/application/api_client.dart';
import '../application/maintenance_gateway.dart';
import '../domain/maintenance_input.dart';

/// [MaintenanceGateway] over the SafeLab API, with the data the Android app
/// sends.
class MaintenanceApi implements MaintenanceGateway {
  const MaintenanceApi(this._client);

  static const _path = '/equipmentmaintenance/records';

  final ApiClient _client;

  @override
  Future<void> create(NewMaintenance maintenance) => _client.send(
    ApiMethod.post,
    _path,
    body: {
      'type': maintenance.type,
      'notes': maintenance.notes,
      'date': maintenance.date,
      'equipmentId': maintenance.equipmentId,
      'status': 'Scheduled',
      'responsible': maintenance.responsible,
      'facilityId': maintenance.facilityId,
    },
  );

  @override
  Future<void> update(String recordId, MaintenanceChanges changes) =>
      _client.send(
        ApiMethod.patch,
        '$_path/${Uri.encodeComponent(recordId)}',
        body: {
          'status': changes.status,
          'notes': changes.notes,
          'responsible': changes.responsible,
        },
      );
}
