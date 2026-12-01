import '../alerts_incidents/presentation/incident_entry.dart';
import '../equipment_maintenance/presentation/maintenance_entry.dart';
import '../facility_assets/presentation/asset_entry.dart';
import '../reporting_analytics/presentation/report_entry.dart';
import '../sensor_monitoring/presentation/sensor_entry.dart';
import '../shared/domain/workspace.dart';
import '../shared/presentation/entry_option.dart';
import 'destinations.dart';
import 'services.dart';

/// The form of a screen, or `null` if the user may not add its records.
EntryOption? entryOption(
  EntryKind? kind,
  Workspace workspace,
  SafeLabServices services,
) => switch (kind) {
  EntryKind.sensor => sensorEntry(workspace, services.sensors),
  EntryKind.maintenance => maintenanceEntry(workspace, services.maintenance),
  EntryKind.incident => incidentEntry(workspace, services.alerts),
  EntryKind.asset => assetEntry(workspace, services.assets),
  EntryKind.report => reportEntry(workspace, services.reports),
  null => null,
};
