import '../domain/maintenance_input.dart';

/// Port for the changes of maintenance records.
abstract interface class MaintenanceGateway {
  Future<void> create(NewMaintenance maintenance);

  Future<void> update(String recordId, MaintenanceChanges changes);
}
